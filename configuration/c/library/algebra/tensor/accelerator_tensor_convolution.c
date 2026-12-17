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

#include "../accelerator_algebra.h"
#include <math.h>

// Causal convolution truncated to the input shape.
// left[b,m,n], right[b,m,n] -> result[b,m,n].
bool accelerator_tensor_convolution(size_t b, size_t m, size_t n, const double *left, const double *right,
                                    double *result) {
  if (b == 0 || m == 0 || n == 0 || !left || !right || !result) return false;
  for (size_t idx = 0; idx < b * m * n; ++idx) result[idx] = 0.0;
  double total;
  for (size_t i = 0; i < b; ++i) {
    for (size_t j = 0; j < m; ++j) {
      for (size_t k = 0; k < n; ++k) {
        total = 0.0;
        for (size_t ui = 0; ui < (i + 1); ++ui) {
          for (size_t uj = 0; uj < (j + 1); ++uj) {
            for (size_t uk = 0; uk < (k + 1); ++uk) {
              total =
                  total + (left[(ui * m + uj) * n + uk] * right[(((i - ui)) * m + (j - uj)) * n + (k - uk)]);
            }
          }
        }
        result[(i * m + j) * n + k] = total;
      }
    }
  }
  return true;
}
