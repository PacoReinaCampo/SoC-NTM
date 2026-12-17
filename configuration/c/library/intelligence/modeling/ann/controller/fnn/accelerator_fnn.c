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

#include "accelerator_fnn.h"
#include <math.h>

// Two affine layers with a rectified hidden layer.
// first[n,p], bias1[p], second[p,d], bias2[d], data[m,n] -> result[m,d].
bool ntm_modeling_ann_controller_fnn_fnn(size_t n, size_t p, size_t d, size_t m, const double *first,
                                        const double *bias1, const double *second, const double *bias2,
                                        const double *data, double *result) {
  if (n == 0 || p == 0 || d == 0 || m == 0 || !first || !bias1 || !second || !bias2 || !data || !result)
    return false;
  for (size_t idx = 0; idx < m * d; ++idx) result[idx] = 0.0;
  double hidden[p];
  for (size_t i = 0; i < m; ++i) {
    for (size_t j = 0; j < p; ++j) {
      hidden[j] = bias1[j];
      for (size_t k = 0; k < n; ++k) {
        hidden[j] = hidden[j] + (data[i * n + k] * first[k * p + j]);
      }
      if (hidden[j] < 0.0) {
        hidden[j] = 0.0;
      }
    }
    for (size_t j = 0; j < d; ++j) {
      result[i * d + j] = bias2[j];
      for (size_t k = 0; k < p; ++k) {
        result[i * d + j] = result[i * d + j] + (hidden[k] * second[k * d + j]);
      }
    }
  }
  return true;
}

// PU-NTM frame in row-major order. Dimensions follow SIZE_L, X, R, W, M, S as applicable.
// weights[length,inputs], keys[heads,length,width], values[heads,length,depth],
// recurrent[length,length], projection[length,channels], bias[length], data[inputs],
// queries[heads,width], rho[heads,depth], xi[channels], hidden[length] -> result[length].
// Mode 0 selects standard products and mode 1 selects causal convolution.
bool accelerator_fnn_frame(size_t length, size_t inputs, size_t heads, size_t width, size_t depth,
    size_t channels, size_t mode, const double *weights, const double *keys, const double *values,
    const double *recurrent, const double *projection, const double *bias, const double *data,
    const double *queries, const double *rho, const double *xi, const double *hidden, double *result) {
  if (length == 0 || inputs == 0 || heads == 0 || width == 0 || depth == 0 || channels == 0 ||
      mode > 1 || !weights || !keys || !values || !recurrent || !projection || !bias || !data ||
      !queries || !rho || !xi || !hidden || !result)
    return false;
  for (size_t j = 0; j < length; ++j) {
    double z = bias[j];
    if (mode == 0) {
      for (size_t k = 0; k < inputs; ++k) {
        z = z + weights[j * inputs + k] * data[k];
      }
      for (size_t i = 0; i < heads; ++i) {
        for (size_t k = 0; k < width; ++k) {
          z = z + keys[(i * length + j) * width + k] * queries[i * width + k];
        }
      }
      for (size_t i = 0; i < heads; ++i) {
        for (size_t k = 0; k < depth; ++k) {
          z = z + values[(i * length + j) * depth + k] * rho[i * depth + k];
        }
      }
      for (size_t k = 0; k < channels; ++k) {
        z = z + projection[j * channels + k] * xi[k];
      }
      for (size_t k = 0; k < length; ++k) {
        z = z + recurrent[j * length + k] * hidden[k];
      }
    }
    if (mode == 1) {
      // Causal convolution along the position and head axes.
      for (size_t t = 0; t < j + 1; ++t) {
        if (j - t < inputs) {
          for (size_t k = 0; k < inputs; ++k) {
            z = z + weights[t * inputs + k] * data[j - t];
          }
        }
      }
      for (size_t i = 0; i < heads; ++i) {
        for (size_t g = 0; g < i + 1; ++g) {
          for (size_t t = 0; t < j + 1; ++t) {
            if (j - t < width) {
              for (size_t k = 0; k < width; ++k) {
                z = z + keys[(g * length + t) * width + k] * queries[(i - g) * width + j - t];
              }
            }
          }
        }
      }
      for (size_t i = 0; i < heads; ++i) {
        for (size_t g = 0; g < i + 1; ++g) {
          for (size_t t = 0; t < j + 1; ++t) {
            if (j - t < depth) {
              for (size_t k = 0; k < depth; ++k) {
                z = z + values[(g * length + t) * depth + k] * rho[(i - g) * depth + j - t];
              }
            }
          }
        }
      }
      for (size_t t = 0; t < j + 1; ++t) {
        if (j - t < channels) {
          for (size_t k = 0; k < channels; ++k) {
            z = z + projection[t * channels + k] * xi[j - t];
          }
        }
      }
      for (size_t t = 0; t < j + 1; ++t) {
        for (size_t k = 0; k < length; ++k) {
          z = z + recurrent[t * length + k] * hidden[j - t];
        }
      }
    }
    double gate = 0.0;
    if (z >= 0.0) {
      gate = 1.0 / (1.0 + exp(-z));
    }
    if (z < 0.0) {
      gate = exp(z) / (1.0 + exp(z));
    }
    result[j] = gate;
  }
  return true;
}
