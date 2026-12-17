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

#include "../accelerator_algebra.hpp"
#include <cmath>
#include <stdexcept>

// Backward difference with zero initial sample.
// data[b,m,n], step0, step1, step2, axis -> result[b,m,n].
std::vector<double> accelerator_tensor_differentiation(std::size_t b, std::size_t m, std::size_t n,
                                                       const std::vector<double>& data, double step0,
                                                       double step1, double step2, std::size_t axis) {
  if (b == 0 || m == 0 || n == 0 || data.size() != b * m * n)
    throw std::invalid_argument("Invalid tensor_differentiation dimensions");
  std::vector<double> result(b * m * n);
  if (!(axis < 3)) throw std::invalid_argument("tensor_differentiation");
  for (size_t i = 0; i < b; ++i) {
    for (size_t j = 0; j < m; ++j) {
      for (size_t k = 0; k < n; ++k) {
        if (axis == 0) {
          if (!(step0 != 0.0)) throw std::invalid_argument("tensor_differentiation");
          if (i > 0) {
            result[(i * m + j) * n + k] =
                (data[(i * m + j) * n + k] - data[(((i - 1)) * m + j) * n + k]) / step0;
          }
        }
        if (axis == 1) {
          if (!(step1 != 0.0)) throw std::invalid_argument("tensor_differentiation");
          if (j > 0) {
            result[(i * m + j) * n + k] =
                (data[(i * m + j) * n + k] - data[(i * m + (j - 1)) * n + k]) / step1;
          }
        }
        if (axis == 2) {
          if (!(step2 != 0.0)) throw std::invalid_argument("tensor_differentiation");
          if (k > 0) {
            result[(i * m + j) * n + k] =
                (data[(i * m + j) * n + k] - data[(i * m + j) * n + (k - 1)]) / step2;
          }
        }
      }
    }
  }
  return result;
}
