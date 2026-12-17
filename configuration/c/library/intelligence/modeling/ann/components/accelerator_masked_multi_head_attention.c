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

#include "accelerator_masked_multi_head_attention.h"
#include <math.h>

// Scaled dot-product attention per head with additive mask.
// keys[h,p,n], queries[h,m,n], values[h,p,d], mask[m,p] -> result[h,m,d].
bool ntm_modeling_ann_components_masked_multi_head_attention(size_t h, size_t p, size_t n, size_t m, size_t d,
                                                            const double *keys, const double *queries,
                                                            const double *values, const double *mask,
                                                            double *result) {
  if (h == 0 || p == 0 || n == 0 || m == 0 || d == 0 || !keys || !queries || !values || !mask || !result)
    return false;
  for (size_t idx = 0; idx < h * m * d; ++idx) result[idx] = 0.0;
  double scores[p];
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
        scores[j] = (dot / sqrt((double)n)) + mask[i * p + j];
      }
      peak = scores[0];
      for (size_t j = 0; j < p; ++j) {
        if (scores[j] > peak) {
          peak = scores[j];
        }
      }
      total = 0.0;
      for (size_t j = 0; j < p; ++j) {
        scores[j] = exp((scores[j] - peak));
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
  return true;
}

// PU-NTM frame in row-major order. Dimensions follow SIZE_L, X, R, W, M, S as applicable.
// weights[length,heads,depth], keys[heads,length,width], values[heads,length,depth],
// queries[heads,width], mask[length] -> result[length].
bool accelerator_masked_multi_head_attention_frame(size_t length, size_t heads, size_t width,
    size_t depth, const double *weights, const double *keys, const double *values,
    const double *queries, const double *mask, double *result) {
  if (length == 0 || heads == 0 || width == 0 || depth == 0 || !weights || !keys || !values ||
      !queries || !mask || !result)
    return false;
  double scores[length];
  double attended[heads * depth];
  // Normalize each head over positions. Excluded positions keep zero weight.
  for (size_t i = 0; i < heads; ++i) {
    double peak = 0.0;
    double active = 0.0;
    for (size_t j = 0; j < length; ++j) {
      double score = 0.0;
      for (size_t k = 0; k < width; ++k) {
        score = score + keys[(i * length + j) * width + k] * queries[i * width + k];
      }
      scores[j] = score / sqrt(width);
      if (mask[j] != 0.0) {
        if (active == 0.0 || scores[j] > peak) {
          peak = scores[j];
        }
        active = 1.0;
      }
    }
    double total = 0.0;
    for (size_t j = 0; j < length; ++j) {
      if (mask[j] == 0.0) {
        scores[j] = 0.0;
      }
      if (mask[j] != 0.0) {
        scores[j] = exp(scores[j] - peak);
      }
      total = total + scores[j];
    }
    if (total > 0.0) {
      for (size_t j = 0; j < length; ++j) {
        scores[j] = scores[j] / total;
      }
    }
    for (size_t k = 0; k < depth; ++k) {
      double weighted = 0.0;
      for (size_t j = 0; j < length; ++j) {
        weighted = weighted + scores[j] * values[(i * length + j) * depth + k];
      }
      attended[i * depth + k] = weighted;
    }
  }
  for (size_t j = 0; j < length; ++j) {
    double z = 0.0;
    for (size_t k = 0; k < heads * depth; ++k) {
      z = z + weights[j * heads * depth + k] * attended[k];
    }
    result[j] = z;
  }
  return true;
}
