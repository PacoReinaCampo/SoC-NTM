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

#include "../../ann_controller.hpp"
#include <cmath>
#include <stdexcept>

// Standard LSTM step with candidate, input, forget and output rows.
// weights[4,m,n], recurrent[4,m,m], bias[4,m], previous[m], hidden[m], data[n] -> result[m].
std::vector<double> ntm_modeling_ann_controller_lstm_lstm(
    std::size_t m, std::size_t n, const std::vector<double>& weights, const std::vector<double>& recurrent,
    const std::vector<double>& bias, const std::vector<double>& previous, const std::vector<double>& hidden,
    const std::vector<double>& data) {
  if (m == 0 || n == 0 || weights.size() != 4 * m * n || recurrent.size() != 4 * m * m ||
      bias.size() != 4 * m || previous.size() != m || hidden.size() != m || data.size() != n)
    throw std::invalid_argument("Invalid lstm dimensions");
  std::vector<double> gates(4);
  std::vector<double> result(m);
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
        gates[z] = std::tanh(value);
      } else {
        gates[z] = 0.5 + (0.5 * std::tanh((value * 0.5)));
      }
    }
    cell = (gates[2] * previous[i]) + (gates[1] * gates[0]);
    result[i] = gates[3] * std::tanh(cell);
  }
  return result;
}

// PU-NTM frame in row-major order. Dimensions follow SIZE_L, X, R, W, M, S as applicable.
// weights[length,inputs], keys[heads,length,width], values[heads,length,depth],
// recurrent[length,length], projection[length,channels], bias[length], data[inputs],
// queries[heads,width], rho[heads,depth], xi[channels], hidden[length], previous[length] ->
// result[2 * length].
// Mode 0 selects standard products and mode 1 selects causal convolution.
// Pass zero previous cells after reset or resize. The result contains H followed by the new cells.
std::vector<double> accelerator_lstm_frame(std::size_t length, std::size_t inputs,
    std::size_t heads, std::size_t width, std::size_t depth, std::size_t channels,
    std::size_t mode, const std::vector<double>& weights, const std::vector<double>& keys,
    const std::vector<double>& values, const std::vector<double>& recurrent,
    const std::vector<double>& projection, const std::vector<double>& bias,
    const std::vector<double>& data, const std::vector<double>& queries,
    const std::vector<double>& rho, const std::vector<double>& xi,
    const std::vector<double>& hidden, const std::vector<double>& previous) {
  if (length == 0 || inputs == 0 || heads == 0 || width == 0 || depth == 0 || channels == 0 ||
      mode > 1 || weights.size() != length * inputs || keys.size() != heads * length * width ||
      values.size() != heads * length * depth || recurrent.size() != length * length ||
      projection.size() != length * channels || bias.size() != length || data.size() != inputs ||
      queries.size() != heads * width || rho.size() != heads * depth || xi.size() != channels ||
      hidden.size() != length || previous.size() != length)
    throw std::invalid_argument("Invalid frame dimensions");
  std::vector<double> result(2 * length);
  for (std::size_t j = 0; j < length; ++j) {
    double z = bias[j];
    if (mode == 0) {
      for (std::size_t k = 0; k < inputs; ++k) {
        z = z + weights[j * inputs + k] * data[k];
      }
      for (std::size_t i = 0; i < heads; ++i) {
        for (std::size_t k = 0; k < width; ++k) {
          z = z + keys[(i * length + j) * width + k] * queries[i * width + k];
        }
      }
      for (std::size_t i = 0; i < heads; ++i) {
        for (std::size_t k = 0; k < depth; ++k) {
          z = z + values[(i * length + j) * depth + k] * rho[i * depth + k];
        }
      }
      for (std::size_t k = 0; k < channels; ++k) {
        z = z + projection[j * channels + k] * xi[k];
      }
      for (std::size_t k = 0; k < length; ++k) {
        z = z + recurrent[j * length + k] * hidden[k];
      }
    }
    if (mode == 1) {
      // Causal convolution along the position and head axes.
      for (std::size_t t = 0; t < j + 1; ++t) {
        if (j - t < inputs) {
          for (std::size_t k = 0; k < inputs; ++k) {
            z = z + weights[t * inputs + k] * data[j - t];
          }
        }
      }
      for (std::size_t i = 0; i < heads; ++i) {
        for (std::size_t g = 0; g < i + 1; ++g) {
          for (std::size_t t = 0; t < j + 1; ++t) {
            if (j - t < width) {
              for (std::size_t k = 0; k < width; ++k) {
                z = z + keys[(g * length + t) * width + k] * queries[(i - g) * width + j - t];
              }
            }
          }
        }
      }
      for (std::size_t i = 0; i < heads; ++i) {
        for (std::size_t g = 0; g < i + 1; ++g) {
          for (std::size_t t = 0; t < j + 1; ++t) {
            if (j - t < depth) {
              for (std::size_t k = 0; k < depth; ++k) {
                z = z + values[(g * length + t) * depth + k] * rho[(i - g) * depth + j - t];
              }
            }
          }
        }
      }
      for (std::size_t t = 0; t < j + 1; ++t) {
        if (j - t < channels) {
          for (std::size_t k = 0; k < channels; ++k) {
            z = z + projection[t * channels + k] * xi[j - t];
          }
        }
      }
      for (std::size_t t = 0; t < j + 1; ++t) {
        for (std::size_t k = 0; k < length; ++k) {
          z = z + recurrent[t * length + k] * hidden[j - t];
        }
      }
    }
    double gate = 0.0;
    if (z >= 0.0) {
      gate = 1.0 / (1.0 + std::exp(-z));
    }
    if (z < 0.0) {
      gate = std::exp(z) / (1.0 + std::exp(z));
    }
    result[length + j] = gate * previous[j] + gate * std::tanh(z);
    result[j] = gate * std::tanh(result[length + j]);
  }
  return result;
}
