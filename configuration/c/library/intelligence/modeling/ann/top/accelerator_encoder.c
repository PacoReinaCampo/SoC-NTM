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

#include "accelerator_encoder.h"
#include <math.h>

// Self attention with residual feed-forward block.
// data[m,n], first[n,h], bias1[h], second[h,n], bias2[n] -> result[m,n].
bool ntm_modeling_ann_top_encoder(size_t m, size_t n, size_t h, const double *data, const double *first,
                                 const double *bias1, const double *second, const double *bias2,
                                 double *result) {
  if (m == 0 || n == 0 || h == 0 || !data || !first || !bias1 || !second || !bias2 || !result) return false;
  for (size_t idx = 0; idx < m * n; ++idx) result[idx] = 0.0;
  double scores[m];
  double attended[m * n];
  double hidden[h];
  double peak;
  double total;
  double dot;
  double weighted;
  for (size_t i = 0; i < m; ++i) {
    for (size_t j = 0; j < m; ++j) {
      dot = 0.0;
      for (size_t k = 0; k < n; ++k) {
        dot = dot + (data[i * n + k] * data[j * n + k]);
      }
      scores[j] = dot / sqrt((double)n);
    }
    peak = scores[0];
    for (size_t j = 0; j < m; ++j) {
      if (scores[j] > peak) {
        peak = scores[j];
      }
    }
    total = 0.0;
    for (size_t j = 0; j < m; ++j) {
      scores[j] = exp((scores[j] - peak));
      total = total + scores[j];
    }
    for (size_t k = 0; k < n; ++k) {
      weighted = 0.0;
      for (size_t j = 0; j < m; ++j) {
        weighted = weighted + (scores[j] * data[j * n + k]);
      }
      attended[i * n + k] = data[i * n + k] + (weighted / total);
    }
  }
  for (size_t i = 0; i < m; ++i) {
    for (size_t j = 0; j < h; ++j) {
      hidden[j] = bias1[j];
      for (size_t k = 0; k < n; ++k) {
        hidden[j] = hidden[j] + (attended[i * n + k] * first[k * h + j]);
      }
      if (hidden[j] < 0.0) {
        hidden[j] = 0.0;
      }
    }
    for (size_t j = 0; j < n; ++j) {
      result[i * n + j] = attended[i * n + j] + bias2[j];
      for (size_t k = 0; k < h; ++k) {
        result[i * n + j] = result[i * n + j] + (hidden[k] * second[k * n + j]);
      }
    }
  }
  return true;
}

// PU-NTM frame in row-major order. Dimensions follow SIZE_L, X, R, W, M, S as applicable.
// weights[length,inputs], keys[heads,length,width], values[heads,length,depth],
// recurrent[length,length], projection[length,channels], bias[length], data[inputs],
// queries[heads,width], rho[heads,depth], xi[channels], hidden[length] -> result[length].
bool accelerator_encoder_frame(size_t length, size_t inputs, size_t heads, size_t width,
    size_t depth, size_t channels, const double *weights, const double *keys, const double *values,
    const double *recurrent, const double *projection, const double *bias, const double *data,
    const double *queries, const double *rho, const double *xi, const double *hidden, double *result) {
  if (length == 0 || inputs == 0 || heads == 0 || width == 0 || depth == 0 || channels == 0 ||
      !weights || !keys || !values || !recurrent || !projection || !bias || !data || !queries ||
      !rho || !xi || !hidden || !result)
    return false;
  double scores[length];
  for (size_t j = 0; j < length; ++j) result[j] = 0.0;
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
      if (active == 0.0 || scores[j] > peak) {
        peak = scores[j];
      }
      active = 1.0;
    }
    double total = 0.0;
    for (size_t j = 0; j < length; ++j) {
      scores[j] = exp(scores[j] - peak);
      total = total + scores[j];
    }
    if (total > 0.0) {
      for (size_t j = 0; j < length; ++j) {
        scores[j] = scores[j] / total;
      }
    }
    for (size_t j = 0; j < length; ++j) {
      for (size_t k = 0; k < depth; ++k) {
        result[j] = result[j] + scores[j] * (values[(i * length + j) * depth + k] * rho[i * depth + k]);
      }
    }
  }
  for (size_t j = 0; j < length; ++j) {
    double z = bias[j];
    for (size_t k = 0; k < inputs; ++k) {
      z = z + weights[j * inputs + k] * data[k];
    }
    for (size_t k = 0; k < length; ++k) {
      z = z + recurrent[j * length + k] * hidden[k];
    }
    for (size_t k = 0; k < channels; ++k) {
      z = z + projection[j * channels + k] * xi[k];
    }
    z = z + result[j];
    result[j] = tanh(z);
  }
  return true;
}
