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

#include "../accelerator_lstm_controller.hpp"
#include <cmath>
#include <stdexcept>

// Convolutional LSTM step with candidate, input, forget and output rows.
// weights[4,m,n], recurrent[4,m,m], bias[4,m], previous[m], hidden[m], data[n] -> result[m].
std::vector<double> ntm_modeling_lstm_convolutional_controller(
    std::size_t m, std::size_t n, const std::vector<double>& weights, const std::vector<double>& recurrent,
    const std::vector<double>& bias, const std::vector<double>& previous, const std::vector<double>& hidden,
    const std::vector<double>& data) {
  if (m == 0 || n == 0 || weights.size() != 4 * m * n || recurrent.size() != 4 * m * m ||
      bias.size() != 4 * m || previous.size() != m || hidden.size() != m || data.size() != n)
    throw std::invalid_argument("Invalid controller dimensions");
  std::vector<double> gates(4);
  std::vector<double> result(m);
  double cell;
  double value;
  for (size_t i = 0; i < m; ++i) {
    for (size_t z = 0; z < 4; ++z) {
      value = bias[z * m + i];
      for (size_t j = 0; j < n; ++j) {
        value = value + (weights[(z * m + i) * n + j] * data[(((i + n) - j) % n)]);
      }
      for (size_t j = 0; j < m; ++j) {
        value = value + (recurrent[(z * m + i) * m + j] * hidden[(((i + m) - j) % m)]);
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
