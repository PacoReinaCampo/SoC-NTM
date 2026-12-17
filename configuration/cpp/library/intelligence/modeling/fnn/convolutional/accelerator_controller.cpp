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

#include "../accelerator_fnn_controller.hpp"
#include <cmath>
#include <stdexcept>

// Convolutional recurrent affine layer with logistic activation.
// weights[m,n], recurrent[m,m], bias[m], hidden[m], data[n] -> result[m].
std::vector<double> ntm_modeling_fnn_convolutional_controller(
    std::size_t m, std::size_t n, const std::vector<double>& weights, const std::vector<double>& recurrent,
    const std::vector<double>& bias, const std::vector<double>& hidden, const std::vector<double>& data) {
  if (m == 0 || n == 0 || weights.size() != m * n || recurrent.size() != m * m || bias.size() != m ||
      hidden.size() != m || data.size() != n)
    throw std::invalid_argument("Invalid controller dimensions");
  std::vector<double> result(m);
  double value;
  for (size_t i = 0; i < m; ++i) {
    value = bias[i];
    for (size_t j = 0; j < n; ++j) {
      value = value + (weights[i * n + j] * data[(((i + n) - j) % n)]);
    }
    for (size_t j = 0; j < m; ++j) {
      value = value + (recurrent[i * m + j] * hidden[(((i + m) - j) % m)]);
    }
    result[i] = 0.5 + (0.5 * std::tanh((value * 0.5)));
  }
  return result;
}
