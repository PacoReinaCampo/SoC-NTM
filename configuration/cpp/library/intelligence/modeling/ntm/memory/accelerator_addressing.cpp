///////////////////////////////////////////////////////////////////////////////////
//                                            __ _      _     _                  //
//                                           / _(_)    | |   | |                 //
//                __ _ _   _  ___  ___ _ __ | |_ _  ___| | __| |                 //
//               / _` | | | |/ _ \/ _ \ '_ \|  _| |/ _ \ |/ _` |                 //
//              | (_| | |_| |  __/  __/ | | | | | |  __/ | (_| |                 //
//               \__, |\__,_|\___|\___|_| |_|_| |_|\___|_|\__,_|                 //
//                  | |                                                          //
//                  |_|                                                          //
//                                                                               //
//                                                                               //
//              PU-NTM                                                           //
//              Numerical accelerator model                                      //
//                                                                               //
///////////////////////////////////////////////////////////////////////////////////

///////////////////////////////////////////////////////////////////////////////////
//                                                                               //
// Copyright (c) 2020-2024 by the author(s)                                      //
//                                                                               //
// Permission is hereby granted, free of charge, to any person obtaining a copy  //
// of this software and associated documentation files (the "Software"), to deal //
// in the Software without restriction, including without limitation the rights  //
// to use, copy, modify, merge, publish, distribute, sublicense, and/or sell     //
// copies of the Software, and to permit persons to whom the Software is         //
// furnished to do so, subject to the following conditions:                      //
//                                                                               //
// The above copyright notice and this permission notice shall be included in    //
// all copies or substantial portions of the Software.                           //
//                                                                               //
// THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR    //
// IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,      //
// FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE   //
// AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER        //
// LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, //
// OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN     //
// THE SOFTWARE.                                                                 //
//                                                                               //
// ============================================================================= //
// Author(s):                                                                    //
//   Paco Reina Campo <pacoreinacampo@queenfield.tech>                           //
//                                                                               //
///////////////////////////////////////////////////////////////////////////////////

#include "../accelerator_controller.hpp"
#include <cmath>
#include <stdexcept>

// Interpolate, apply the causal shift and normalize each head.
// keys[n], strength, gate, shift[m], gamma, memory[m,n], previous[m] -> result[m].
std::vector<double> ntm_modeling_ntm_memory_addressing(std::size_t n, std::size_t m,
                                                       const std::vector<double> &keys, double strength,
                                                       double gate, const std::vector<double> &shift,
                                                       double gamma, const std::vector<double> &memory,
                                                       const std::vector<double> &previous) {
  if (n == 0 || m == 0 || keys.size() != n || shift.size() != m || memory.size() != m * n ||
      previous.size() != m)
    throw std::invalid_argument("Invalid addressing dimensions");
  std::vector<double> scores(m);
  std::vector<double> lookup(m);
  std::vector<double> result(m);
  double peak;
  double total;
  double dot;
  double aa;
  double bb;
  double shifted;
  peak = 0.0;
  total = 0.0;
  for (size_t i = 0; i < m; ++i) {
    dot = 0.0;
    aa = 0.0;
    bb = 0.0;
    for (size_t j = 0; j < n; ++j) {
      dot = dot + (keys[j] * memory[(i)*n + j]);
      aa = aa + (keys[j] * keys[j]);
      bb = bb + (memory[(i)*n + j] * memory[(i)*n + j]);
    }
    scores[i] = 0.0;
    if ((aa > 0.0 && bb > 0.0)) {
      scores[i] = strength * (dot / (std::sqrt(aa) * std::sqrt(bb)));
    }
  }
  for (size_t i = 0; i < m; ++i) {
    if (total == 0.0) {
      peak = scores[i];
    }
    if (scores[i] > peak) {
      total = total * std::exp((peak - scores[i]));
      peak = scores[i];
    }
    scores[i] = std::exp((scores[i] - peak));
    total = total + scores[i];
    lookup[i] = ((gate * scores[i]) / total) + ((1.0 - gate) * previous[i]);
  }
  if (!(gamma >= 0.0))
    throw std::invalid_argument("addressing");
  total = 0.0;
  for (size_t i = 0; i < m; ++i) {
    shifted = 0.0;
    for (size_t j = 0; j < (i + 1); ++j) {
      shifted = shifted + (lookup[j] * shift[(i - j)]);
    }
    if (gamma == 0.0) {
      result[i] = 1.0;
    } else {
      if (!(shifted >= 0.0))
        throw std::invalid_argument("addressing");
      if (shifted > 0.0) {
        result[i] = std::exp((gamma * std::log(shifted)));
      }
    }
    total = total + result[i];
  }
  if (total > 0.0) {
    for (size_t i = 0; i < m; ++i) {
      result[i] = result[i] / total;
    }
  }
  return result;
}

// PU-NTM frame. Use flat row-major arrays and extents from 1 to 4.
// Pass N, W, R sizes. Each head has its own shift and previous weights.
// Use nonnegative gates, weights, shifts and exponents. Gamma zero resets a head.
// keys[heads * width], strength[heads], gate[heads], shift[heads * slots], gamma[heads],
// memory[slots * width], previous[heads * slots] -> result[heads * slots].
std::vector<double> accelerator_addressing_frame(std::size_t slots, std::size_t width,
    std::size_t heads, const std::vector<double>& keys, const std::vector<double>& strength,
    const std::vector<double>& gate, const std::vector<double>& shift,
    const std::vector<double>& gamma, const std::vector<double>& memory,
    const std::vector<double>& previous) {
  if (slots > 4 || slots == 0 || width > 4 || width == 0 || heads > 4 || heads == 0 ||
      keys.size() != heads * width || strength.size() != heads || gate.size() != heads ||
      shift.size() != heads * slots || gamma.size() != heads || memory.size() != slots * width ||
      previous.size() != heads * slots)
    throw std::invalid_argument("Invalid frame dimensions");
  std::vector<double> scores(slots);
  std::vector<double> mixed(slots);
  std::vector<double> result(heads * slots);
  // Carry the prefix denominator across heads as in function_matrix_softmax.
  double peak = 0.0;
  double total = 0.0;
  for (std::size_t i = 0; i < heads; ++i) {
    for (std::size_t j = 0; j < slots; ++j) {
      double dot = 0.0;
      double keyNorm = 0.0;
      double rowNorm = 0.0;
      for (std::size_t k = 0; k < width; ++k) {
        double keyValue = keys[i * width + k];
        double cellValue = memory[j * width + k];
        dot = dot + keyValue * cellValue;
        keyNorm = keyNorm + keyValue * keyValue;
        rowNorm = rowNorm + cellValue * cellValue;
      }
      scores[j] = 0.0;
      if (keyNorm > 0.0 && rowNorm > 0.0) {
        scores[j] = strength[i] * (dot / (std::sqrt(keyNorm) * std::sqrt(rowNorm)));
      }
    }
    for (std::size_t j = 0; j < slots; ++j) {
      if (total == 0.0) {
        peak = scores[j];
      }
      if (scores[j] > peak) {
        total = total * std::exp(peak - scores[j]);
        peak = scores[j];
      }
      scores[j] = std::exp(scores[j] - peak);
      total = total + scores[j];
      mixed[j] = gate[i] * (scores[j] / total) + (1.0 - gate[i]) * previous[i * slots + j];
    }
    // The HDL convolution truncates each sum at the current memory location.
    double weightSum = 0.0;
    for (std::size_t j = 0; j < slots; ++j) {
      double shifted = 0.0;
      for (std::size_t t = 0; t < j + 1; ++t) {
        shifted = shifted + mixed[t] * shift[i * slots + j - t];
      }
      result[i * slots + j] = 0.0;
      if (gamma[i] == 0.0) {
        result[i * slots + j] = 1.0;
      }
      if (gamma[i] > 0.0 && shifted > 0.0) {
        result[i * slots + j] = std::exp(gamma[i] * std::log(shifted));
      }
      weightSum = weightSum + result[i * slots + j];
    }
    if (weightSum > 0.0) {
      for (std::size_t j = 0; j < slots; ++j) {
        result[i * slots + j] = result[i * slots + j] / weightSum;
      }
    }
  }
  return result;
}
