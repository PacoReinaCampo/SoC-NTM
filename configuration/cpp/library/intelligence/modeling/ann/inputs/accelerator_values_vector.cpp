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

// Project tokens into values.
// weights[n,d], data[m,n] -> result[m,d].
std::vector<double> ntm_modeling_ann_inputs_values_vector(std::size_t n, std::size_t d, std::size_t m,
                                                         const std::vector<double>& weights,
                                                         const std::vector<double>& data) {
  if (n == 0 || d == 0 || m == 0 || weights.size() != n * d || data.size() != m * n)
    throw std::invalid_argument("Invalid values_vector dimensions");
  std::vector<double> result(m * d);
  for (size_t i = 0; i < m; ++i) {
    for (size_t j = 0; j < d; ++j) {
      for (size_t k = 0; k < n; ++k) {
        result[i * d + j] = result[i * d + j] + (data[i * n + k] * weights[k * d + j]);
      }
    }
  }
  return result;
}

// PU-NTM frame in row-major order. Dimensions follow SIZE_L, X, R, W, M, S as applicable.
// projection[length,channels], xi[channels] -> result[length].
std::vector<double> accelerator_values_vector_frame(std::size_t length, std::size_t channels,
    const std::vector<double>& projection, const std::vector<double>& xi) {
  if (length == 0 || channels == 0 || projection.size() != length * channels ||
      xi.size() != channels)
    throw std::invalid_argument("Invalid frame dimensions");
  std::vector<double> result(length);
  for (std::size_t j = 0; j < length; ++j) {
    double z = 0.0;
    for (std::size_t k = 0; k < channels; ++k) {
      z = z + projection[j * channels + k] * xi[k];
    }
    result[j] = z;
  }
  return result;
}
