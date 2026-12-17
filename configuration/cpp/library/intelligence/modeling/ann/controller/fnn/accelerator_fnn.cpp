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

// Two affine layers with a rectified hidden layer.
// first[n,p], bias1[p], second[p,d], bias2[d], data[m,n] -> result[m,d].
std::vector<double> ntm_modeling_ann_controller_fnn_fnn(std::size_t n, std::size_t p, std::size_t d,
                                                       std::size_t m, const std::vector<double>& first,
                                                       const std::vector<double>& bias1,
                                                       const std::vector<double>& second,
                                                       const std::vector<double>& bias2,
                                                       const std::vector<double>& data) {
  if (n == 0 || p == 0 || d == 0 || m == 0 || first.size() != n * p || bias1.size() != p ||
      second.size() != p * d || bias2.size() != d || data.size() != m * n)
    throw std::invalid_argument("Invalid fnn dimensions");
  std::vector<double> hidden(p);
  std::vector<double> result(m * d);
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
  return result;
}

// PU-NTM frame in row-major order. Dimensions follow SIZE_L, X, R, W, M, S as applicable.
// weights[length,inputs], keys[heads,length,width], values[heads,length,depth],
// recurrent[length,length], projection[length,channels], bias[length], data[inputs],
// queries[heads,width], rho[heads,depth], xi[channels], hidden[length] -> result[length].
// Mode 0 selects standard products and mode 1 selects causal convolution.
std::vector<double> accelerator_fnn_frame(std::size_t length, std::size_t inputs,
    std::size_t heads, std::size_t width, std::size_t depth, std::size_t channels,
    std::size_t mode, const std::vector<double>& weights, const std::vector<double>& keys,
    const std::vector<double>& values, const std::vector<double>& recurrent,
    const std::vector<double>& projection, const std::vector<double>& bias,
    const std::vector<double>& data, const std::vector<double>& queries,
    const std::vector<double>& rho, const std::vector<double>& xi,
    const std::vector<double>& hidden) {
  if (length == 0 || inputs == 0 || heads == 0 || width == 0 || depth == 0 || channels == 0 ||
      mode > 1 || weights.size() != length * inputs || keys.size() != heads * length * width ||
      values.size() != heads * length * depth || recurrent.size() != length * length ||
      projection.size() != length * channels || bias.size() != length || data.size() != inputs ||
      queries.size() != heads * width || rho.size() != heads * depth || xi.size() != channels ||
      hidden.size() != length)
    throw std::invalid_argument("Invalid frame dimensions");
  std::vector<double> result(length);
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
    result[j] = gate;
  }
  return result;
}
