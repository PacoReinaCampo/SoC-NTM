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

#include "../../accelerator_lstm.hpp"
#include <cmath>
#include <stdexcept>

// Accumulate output gradients for joint weights using concatenated features and a bias column.
// features[t,n], upstream[t,m], cell[t,m], outputs[t,m] -> result[m,n].
std::vector<double> ntm_training_lstm_output_lstm_output_trainer(std::size_t t, std::size_t n, std::size_t m,
                                                                const std::vector<double>& features,
                                                                const std::vector<double>& upstream,
                                                                const std::vector<double>& cell,
                                                                const std::vector<double>& outputs) {
  if (t == 0 || n == 0 || m == 0 || features.size() != t * n || upstream.size() != t * m ||
      cell.size() != t * m || outputs.size() != t * m)
    throw std::invalid_argument("Invalid lstm_output_trainer dimensions");
  std::vector<double> result(m * n);
  double total;
  double delta;
  for (size_t i = 0; i < m; ++i) {
    for (size_t j = 0; j < n; ++j) {
      total = 0.0;
      for (size_t z = 0; z < t; ++z) {
        delta = ((upstream[z * m + i] * std::tanh(cell[z * m + i])) * outputs[z * m + i]) *
                (1.0 - outputs[z * m + i]);
        total = total + (delta * features[z * n + j]);
      }
      result[i * n + j] = total;
    }
  }
  return result;
}
