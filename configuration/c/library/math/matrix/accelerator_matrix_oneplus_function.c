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

#include "../accelerator_math.h"
#include <math.h>

// Apply one plus softplus to each element.
// data[m,n] -> result[m,n].
bool accelerator_matrix_oneplus_function(size_t m, size_t n, const double *data, double *result) {
  if (m == 0 || n == 0 || !data || !result) return false;
  for (size_t idx = 0; idx < m * n; ++idx) result[idx] = 0.0;
  double value;
  double answer;
  for (size_t i = 0; i < m; ++i) {
    for (size_t j = 0; j < n; ++j) {
      value = data[i * n + j];
      answer = 1.0 + log((1.0 + exp((-fabs(value)))));
      if (value > 0.0) {
        answer = answer + value;
      }
      result[i * n + j] = answer;
    }
  }
  return true;
}

// Apply cosh to each element.
// data[m,n] -> result[m,n].
bool accelerator_matrix_cosh_function(size_t m, size_t n, const double *data, double *result) {
  if (m == 0 || n == 0 || !data || !result) return false;
  for (size_t idx = 0; idx < m * n; ++idx) result[idx] = 0.0;
  double value;
  double answer;
  for (size_t i = 0; i < m; ++i) {
    for (size_t j = 0; j < n; ++j) {
      value = data[i * n + j];
      answer = cosh(value);
      result[i * n + j] = answer;
    }
  }
  return true;
}

// Apply sinh to each element.
// data[m,n] -> result[m,n].
bool accelerator_matrix_sinh_function(size_t m, size_t n, const double *data, double *result) {
  if (m == 0 || n == 0 || !data || !result) return false;
  for (size_t idx = 0; idx < m * n; ++idx) result[idx] = 0.0;
  double value;
  double answer;
  for (size_t i = 0; i < m; ++i) {
    for (size_t j = 0; j < n; ++j) {
      value = data[i * n + j];
      answer = sinh(value);
      result[i * n + j] = answer;
    }
  }
  return true;
}

// Apply tanh to each element.
// data[m,n] -> result[m,n].
bool accelerator_matrix_tanh_function(size_t m, size_t n, const double *data, double *result) {
  if (m == 0 || n == 0 || !data || !result) return false;
  for (size_t idx = 0; idx < m * n; ++idx) result[idx] = 0.0;
  double value;
  double answer;
  for (size_t i = 0; i < m; ++i) {
    for (size_t j = 0; j < n; ++j) {
      value = data[i * n + j];
      answer = tanh(value);
      result[i * n + j] = answer;
    }
  }
  return true;
}

// Apply exponentiator to each element.
// data[m,n] -> result[m,n].
bool accelerator_matrix_exponentiator_function(size_t m, size_t n, const double *data, double *result) {
  if (m == 0 || n == 0 || !data || !result) return false;
  for (size_t idx = 0; idx < m * n; ++idx) result[idx] = 0.0;
  double value;
  double answer;
  for (size_t i = 0; i < m; ++i) {
    for (size_t j = 0; j < n; ++j) {
      value = data[i * n + j];
      answer = exp(value);
      result[i * n + j] = answer;
    }
  }
  return true;
}

// Apply logarithm to each element.
// data[m,n] -> result[m,n].
bool accelerator_matrix_logarithm_function(size_t m, size_t n, const double *data, double *result) {
  if (m == 0 || n == 0 || !data || !result) return false;
  for (size_t idx = 0; idx < m * n; ++idx) result[idx] = 0.0;
  double value;
  double answer;
  for (size_t i = 0; i < m; ++i) {
    for (size_t j = 0; j < n; ++j) {
      value = data[i * n + j];
      if (!(value > 0.0)) return false;
      answer = log(value);
      result[i * n + j] = answer;
    }
  }
  return true;
}
