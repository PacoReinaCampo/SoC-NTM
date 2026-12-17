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

#include "accelerator_lstm.h"
#include <math.h>

// Standard LSTM step with candidate, input, forget and output rows.
// weights[4,m,n], recurrent[4,m,m], bias[4,m], previous[m], hidden[m], data[n] -> result[m].
bool ntm_modeling_ann_controller_lstm_lstm(size_t m, size_t n, const double *weights, const double *recurrent,
                                          const double *bias, const double *previous, const double *hidden,
                                          const double *data, double *result) {
  if (m == 0 || n == 0 || !weights || !recurrent || !bias || !previous || !hidden || !data || !result)
    return false;
  for (size_t idx = 0; idx < m; ++idx) result[idx] = 0.0;
  double gates[4];
  double cell;
  double value;
  for (size_t i = 0; i < m; ++i) {
    for (size_t z = 0; z < 4; ++z) {
      value = bias[z * m + i];
      for (size_t j = 0; j < n; ++j) {
        value = value + (weights[(z * m + i) * n + j] * data[j]);
      }
      for (size_t j = 0; j < m; ++j) {
        value = value + (recurrent[(z * m + i) * m + j] * hidden[j]);
      }
      if (z == 0) {
        gates[z] = tanh(value);
      } else {
        gates[z] = 0.5 + (0.5 * tanh((value * 0.5)));
      }
    }
    cell = (gates[2] * previous[i]) + (gates[1] * gates[0]);
    result[i] = gates[3] * tanh(cell);
  }
  return true;
}

// PU-NTM frame in row-major order. Dimensions follow SIZE_L, X, R, W, M, S as applicable.
// weights[length,inputs], keys[heads,length,width], values[heads,length,depth],
// recurrent[length,length], projection[length,channels], bias[length], data[inputs],
// queries[heads,width], rho[heads,depth], xi[channels], hidden[length], previous[length] ->
// result[2 * length].
// Mode 0 selects standard products and mode 1 selects causal convolution.
// Pass zero previous cells after reset or resize. The result contains H followed by the new cells.
bool accelerator_lstm_frame(size_t length, size_t inputs, size_t heads, size_t width, size_t depth,
    size_t channels, size_t mode, const double *weights, const double *keys, const double *values,
    const double *recurrent, const double *projection, const double *bias, const double *data,
    const double *queries, const double *rho, const double *xi, const double *hidden,
    const double *previous, double *result) {
  if (length == 0 || inputs == 0 || heads == 0 || width == 0 || depth == 0 || channels == 0 ||
      mode > 1 || !weights || !keys || !values || !recurrent || !projection || !bias || !data ||
      !queries || !rho || !xi || !hidden || !previous || !result)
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
    result[length + j] = gate * previous[j] + gate * tanh(z);
    result[j] = gate * tanh(result[length + j]);
  }
  return true;
}
