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

#include "accelerator_addressing.h"
#include <math.h>

// Interpolate, apply the causal shift and normalize each head.
// keys[n], strength, gate, shift[m], gamma, memory[m,n], previous[m] -> result[m].
bool ntm_modeling_ntm_memory_addressing(size_t n, size_t m, const double *keys, double strength, double gate,
                                        const double *shift, double gamma, const double *memory,
                                        const double *previous, double *result) {
  if (n == 0 || m == 0 || !keys || !shift || !memory || !previous || !result)
    return false;
  for (size_t idx = 0; idx < m; ++idx)
    result[idx] = 0.0;
  double scores[m];
  double lookup[m];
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
      scores[i] = strength * (dot / (sqrt(aa) * sqrt(bb)));
    }
  }
  for (size_t i = 0; i < m; ++i) {
    if (total == 0.0) {
      peak = scores[i];
    }
    if (scores[i] > peak) {
      total = total * exp((peak - scores[i]));
      peak = scores[i];
    }
    scores[i] = exp((scores[i] - peak));
    total = total + scores[i];
    lookup[i] = ((gate * scores[i]) / total) + ((1.0 - gate) * previous[i]);
  }
  if (!(gamma >= 0.0))
    return false;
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
        return false;
      if (shifted > 0.0) {
        result[i] = exp((gamma * log(shifted)));
      }
    }
    total = total + result[i];
  }
  if (total > 0.0) {
    for (size_t i = 0; i < m; ++i) {
      result[i] = result[i] / total;
    }
  }
  return true;
}

// PU-NTM frame. Use flat row-major arrays and extents from 1 to 4.
// Pass N, W, R sizes. Each head has its own shift and previous weights.
// Use nonnegative gates, weights, shifts and exponents. Gamma zero resets a head.
// keys[heads * width], strength[heads], gate[heads], shift[heads * slots], gamma[heads],
// memory[slots * width], previous[heads * slots] -> result[heads * slots].
bool accelerator_addressing_frame(size_t slots, size_t width, size_t heads, const double *keys,
    const double *strength, const double *gate, const double *shift, const double *gamma,
    const double *memory, const double *previous, double *result) {
  if (slots > 4 || slots == 0 || width > 4 || width == 0 || heads > 4 || heads == 0 || !keys ||
      !strength || !gate || !shift || !gamma || !memory || !previous || !result)
    return false;
  double scores[slots];
  double mixed[slots];
  // Carry the prefix denominator across heads as in function_matrix_softmax.
  double peak = 0.0;
  double total = 0.0;
  for (size_t i = 0; i < heads; ++i) {
    for (size_t j = 0; j < slots; ++j) {
      double dot = 0.0;
      double keyNorm = 0.0;
      double rowNorm = 0.0;
      for (size_t k = 0; k < width; ++k) {
        double keyValue = keys[i * width + k];
        double cellValue = memory[j * width + k];
        dot = dot + keyValue * cellValue;
        keyNorm = keyNorm + keyValue * keyValue;
        rowNorm = rowNorm + cellValue * cellValue;
      }
      scores[j] = 0.0;
      if (keyNorm > 0.0 && rowNorm > 0.0) {
        scores[j] = strength[i] * (dot / (sqrt(keyNorm) * sqrt(rowNorm)));
      }
    }
    for (size_t j = 0; j < slots; ++j) {
      if (total == 0.0) {
        peak = scores[j];
      }
      if (scores[j] > peak) {
        total = total * exp(peak - scores[j]);
        peak = scores[j];
      }
      scores[j] = exp(scores[j] - peak);
      total = total + scores[j];
      mixed[j] = gate[i] * (scores[j] / total) + (1.0 - gate[i]) * previous[i * slots + j];
    }
    // The HDL convolution truncates each sum at the current memory location.
    double weightSum = 0.0;
    for (size_t j = 0; j < slots; ++j) {
      double shifted = 0.0;
      for (size_t t = 0; t < j + 1; ++t) {
        shifted = shifted + mixed[t] * shift[i * slots + j - t];
      }
      result[i * slots + j] = 0.0;
      if (gamma[i] == 0.0) {
        result[i * slots + j] = 1.0;
      }
      if (gamma[i] > 0.0 && shifted > 0.0) {
        result[i * slots + j] = exp(gamma[i] * log(shifted));
      }
      weightSum = weightSum + result[i * slots + j];
    }
    if (weightSum > 0.0) {
      for (size_t j = 0; j < slots; ++j) {
        result[i * slots + j] = result[i * slots + j] / weightSum;
      }
    }
  }
  return true;
}
