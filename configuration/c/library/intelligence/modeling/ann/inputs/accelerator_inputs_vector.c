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

#include "accelerator_inputs_vector.h"
#include <math.h>

// Embed input tokens with bias.
// weights[n,d], data[m,n], bias[d] -> result[m,d].
bool ntm_modeling_ann_inputs_inputs_vector(size_t n, size_t d, size_t m, const double *weights,
                                          const double *data, const double *bias, double *result) {
  if (n == 0 || d == 0 || m == 0 || !weights || !data || !bias || !result) return false;
  for (size_t idx = 0; idx < m * d; ++idx) result[idx] = 0.0;
  for (size_t i = 0; i < m; ++i) {
    for (size_t j = 0; j < d; ++j) {
      result[i * d + j] = bias[j];
      for (size_t k = 0; k < n; ++k) {
        result[i * d + j] = result[i * d + j] + (data[i * n + k] * weights[k * d + j]);
      }
    }
  }
  return true;
}

// PU-NTM frame in row-major order. Dimensions follow SIZE_L, X, R, W, M, S as applicable.
// weights[length,inputs], bias[length], data[inputs] -> result[length].
bool accelerator_inputs_vector_frame(size_t length, size_t inputs, const double *weights,
    const double *bias, const double *data, double *result) {
  if (length == 0 || inputs == 0 || !weights || !bias || !data || !result)
    return false;
  for (size_t j = 0; j < length; ++j) {
    double z = 0.0;
    for (size_t k = 0; k < inputs; ++k) {
      z = z + weights[j * inputs + k] * data[k];
    }
    result[j] = z + bias[j];
  }
  return true;
}
