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

#include "../ann_controller.hpp"
#include <cmath>
#include <stdexcept>

// Scaled dot-product attention per head with additive mask.
// keys[h,p,n], queries[h,m,n], values[h,p,d], mask[m,p] -> result[h,m,d].
std::vector<double> ntm_modeling_ann_components_masked_multi_head_attention(
    std::size_t h, std::size_t p, std::size_t n, std::size_t m, std::size_t d,
    const std::vector<double>& keys, const std::vector<double>& queries, const std::vector<double>& values,
    const std::vector<double>& mask) {
  if (h == 0 || p == 0 || n == 0 || m == 0 || d == 0 || keys.size() != h * p * n ||
      queries.size() != h * m * n || values.size() != h * p * d || mask.size() != m * p)
    throw std::invalid_argument("Invalid masked_multi_head_attention dimensions");
  std::vector<double> scores(p);
  std::vector<double> result(h * m * d);
  double peak;
  double total;
  double dot;
  double weighted;
  for (size_t z = 0; z < h; ++z) {
    for (size_t i = 0; i < m; ++i) {
      for (size_t j = 0; j < p; ++j) {
        dot = 0.0;
        for (size_t k = 0; k < n; ++k) {
          dot = dot + (queries[(z * m + i) * n + k] * keys[(z * p + j) * n + k]);
        }
        scores[j] = (dot / std::sqrt((double)n)) + mask[i * p + j];
      }
      peak = scores[0];
      for (size_t j = 0; j < p; ++j) {
        if (scores[j] > peak) {
          peak = scores[j];
        }
      }
      total = 0.0;
      for (size_t j = 0; j < p; ++j) {
        scores[j] = std::exp((scores[j] - peak));
        total = total + scores[j];
      }
      for (size_t k = 0; k < d; ++k) {
        weighted = 0.0;
        for (size_t j = 0; j < p; ++j) {
          weighted = weighted + (scores[j] * values[(z * p + j) * d + k]);
        }
        result[(z * m + i) * d + k] = weighted / total;
      }
    }
  }
  return result;
}

// PU-NTM frame in row-major order. Dimensions follow SIZE_L, X, R, W, M, S as applicable.
// weights[length,heads,depth], keys[heads,length,width], values[heads,length,depth],
// queries[heads,width], mask[length] -> result[length].
std::vector<double> accelerator_masked_multi_head_attention_frame(std::size_t length,
    std::size_t heads, std::size_t width, std::size_t depth, const std::vector<double>& weights,
    const std::vector<double>& keys, const std::vector<double>& values,
    const std::vector<double>& queries, const std::vector<double>& mask) {
  if (length == 0 || heads == 0 || width == 0 || depth == 0 ||
      weights.size() != length * heads * depth || keys.size() != heads * length * width ||
      values.size() != heads * length * depth || queries.size() != heads * width ||
      mask.size() != length)
    throw std::invalid_argument("Invalid frame dimensions");
  std::vector<double> scores(length);
  std::vector<double> attended(heads * depth);
  std::vector<double> result(length);
  // Normalize each head over positions. Excluded positions keep zero weight.
  for (std::size_t i = 0; i < heads; ++i) {
    double peak = 0.0;
    double active = 0.0;
    for (std::size_t j = 0; j < length; ++j) {
      double score = 0.0;
      for (std::size_t k = 0; k < width; ++k) {
        score = score + keys[(i * length + j) * width + k] * queries[i * width + k];
      }
      scores[j] = score / std::sqrt(width);
      if (mask[j] != 0.0) {
        if (active == 0.0 || scores[j] > peak) {
          peak = scores[j];
        }
        active = 1.0;
      }
    }
    double total = 0.0;
    for (std::size_t j = 0; j < length; ++j) {
      if (mask[j] == 0.0) {
        scores[j] = 0.0;
      }
      if (mask[j] != 0.0) {
        scores[j] = std::exp(scores[j] - peak);
      }
      total = total + scores[j];
    }
    if (total > 0.0) {
      for (std::size_t j = 0; j < length; ++j) {
        scores[j] = scores[j] / total;
      }
    }
    for (std::size_t k = 0; k < depth; ++k) {
      double weighted = 0.0;
      for (std::size_t j = 0; j < length; ++j) {
        weighted = weighted + scores[j] * values[(i * length + j) * depth + k];
      }
      attended[i * depth + k] = weighted;
    }
  }
  for (std::size_t j = 0; j < length; ++j) {
    double z = 0.0;
    for (std::size_t k = 0; k < heads * depth; ++k) {
      z = z + weights[j * heads * depth + k] * attended[k];
    }
    result[j] = z;
  }
  return result;
}
