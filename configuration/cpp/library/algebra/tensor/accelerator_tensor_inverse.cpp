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

// Gauss-Jordan inverse with partial pivoting.
// data[b,n,n] -> result[b,n,n].
std::vector<double> accelerator_tensor_inverse(std::size_t b, std::size_t n,
                                               const std::vector<double>& data) {
  if (b == 0 || n == 0 || data.size() != b * n * n)
    throw std::invalid_argument("Invalid tensor_inverse dimensions");
  std::vector<double> work(n * n);
  std::vector<double> result(b * n * n);
  std::size_t pivot;
  double divisor;
  double swap;
  double factor;
  for (size_t z = 0; z < b; ++z) {
    for (size_t i = 0; i < n; ++i) {
      for (size_t j = 0; j < n; ++j) {
        work[i * n + j] = data[(z * n + i) * n + j];
      }
      result[(z * n + i) * n + i] = 1.0;
    }
    for (size_t i = 0; i < n; ++i) {
      pivot = i;
      for (size_t j = (i + 1); j < n; ++j) {
        if (std::abs(work[j * n + i]) > std::abs(work[(pivot)*n + i])) {
          pivot = j;
        }
      }
      divisor = work[(pivot)*n + i];
      if (!(divisor != 0.0)) throw std::invalid_argument("tensor_inverse");
      for (size_t k = 0; k < n; ++k) {
        swap = work[i * n + k];
        work[i * n + k] = work[(pivot)*n + k];
        work[(pivot)*n + k] = swap;
        swap = result[(z * n + i) * n + k];
        result[(z * n + i) * n + k] = result[(z * n + pivot) * n + k];
        result[(z * n + pivot) * n + k] = swap;
        work[i * n + k] = work[i * n + k] / divisor;
        result[(z * n + i) * n + k] = result[(z * n + i) * n + k] / divisor;
      }
      for (size_t j = 0; j < n; ++j) {
        if (j != i) {
          factor = work[j * n + i];
          for (size_t k = 0; k < n; ++k) {
            work[j * n + k] = work[j * n + k] - (factor * work[i * n + k]);
            result[(z * n + j) * n + k] =
                result[(z * n + j) * n + k] - (factor * result[(z * n + i) * n + k]);
          }
        }
      }
    }
  }
  return result;
}
