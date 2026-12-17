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

// Normalize each token and apply learned scale and bias.
// data[m,n], gain[n], bias[n] -> result[m,n].
std::vector<double> ntm_modeling_ann_functions_layer_norm(std::size_t m, std::size_t n,
                                                         const std::vector<double>& data,
                                                         const std::vector<double>& gain,
                                                         const std::vector<double>& bias) {
  if (m == 0 || n == 0 || data.size() != m * n || gain.size() != n || bias.size() != n)
    throw std::invalid_argument("Invalid layer_norm dimensions");
  std::vector<double> result(m * n);
  double total;
  double mean;
  double variance;
  double scale;
  double diff;
  for (size_t i = 0; i < m; ++i) {
    total = 0.0;
    for (size_t j = 0; j < n; ++j) {
      total = total + data[i * n + j];
    }
    mean = total / (double)n;
    variance = 0.0;
    for (size_t j = 0; j < n; ++j) {
      diff = data[i * n + j] - mean;
      variance = variance + (diff * diff);
    }
    scale = std::sqrt(((variance / (double)n) + 1.0e-05));
    for (size_t j = 0; j < n; ++j) {
      result[i * n + j] = (((data[i * n + j] - mean) / scale) * gain[j]) + bias[j];
    }
  }
  return result;
}

// PU-NTM frame in row-major order. Dimensions follow SIZE_L, X, R, W, M, S as applicable.
// bias[length], xi[length], hidden[length] -> result[length].
std::vector<double> accelerator_layer_norm_frame(std::size_t length,
    const std::vector<double>& bias, const std::vector<double>& xi,
    const std::vector<double>& hidden) {
  if (length == 0 || bias.size() != length || xi.size() != length || hidden.size() != length)
    throw std::invalid_argument("Invalid frame dimensions");
  std::vector<double> result(length);
  double mean = 0.0;
  for (std::size_t j = 0; j < length; ++j) {
    mean = mean + hidden[j];
  }
  mean = mean / length;
  double variance = 0.0;
  for (std::size_t j = 0; j < length; ++j) {
    double diff = hidden[j] - mean;
    variance = variance + diff * diff;
  }
  double scale = 1.0 / std::sqrt(variance / length + 0.00001);
  for (std::size_t j = 0; j < length; ++j) {
    result[j] = (hidden[j] - mean) * scale * xi[j] + bias[j];
  }
  return result;
}
