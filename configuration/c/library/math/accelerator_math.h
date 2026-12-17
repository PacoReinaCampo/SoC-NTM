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

#pragma once

#include <stdbool.h>
#include <stddef.h>

// Row-major arrays. Provide disjoint output storage. False indicates an invalid input.

// Population standard deviation along the last axis.
// data[m,n,q], mean[m,n] -> result[m,n].
bool accelerator_matrix_deviation_function(size_t m, size_t n, size_t q, const double *data,
                                           const double *mean, double *result);

// Apply logistic to each element.
// data[m,n] -> result[m,n].
bool accelerator_matrix_logistic_function(size_t m, size_t n, const double *data, double *result);

// Population mean along the last axis.
// data[m,n,q] -> result[m,n].
bool accelerator_matrix_mean_function(size_t m, size_t n, size_t q, const double *data, double *result);

// Apply one plus softplus to each element.
// data[m,n] -> result[m,n].
bool accelerator_matrix_oneplus_function(size_t m, size_t n, const double *data, double *result);

// Apply cosh to each element.
// data[m,n] -> result[m,n].
bool accelerator_matrix_cosh_function(size_t m, size_t n, const double *data, double *result);

// Apply sinh to each element.
// data[m,n] -> result[m,n].
bool accelerator_matrix_sinh_function(size_t m, size_t n, const double *data, double *result);

// Apply tanh to each element.
// data[m,n] -> result[m,n].
bool accelerator_matrix_tanh_function(size_t m, size_t n, const double *data, double *result);

// Apply exponentiator to each element.
// data[m,n] -> result[m,n].
bool accelerator_matrix_exponentiator_function(size_t m, size_t n, const double *data, double *result);

// Apply logarithm to each element.
// data[m,n] -> result[m,n].
bool accelerator_matrix_logarithm_function(size_t m, size_t n, const double *data, double *result);

// Population standard deviation along the last axis.
// data[q], mean -> scalar.
bool accelerator_scalar_deviation_function(size_t q, const double *data, double mean, double *result);

// Apply logistic to each element.
// data -> scalar.
bool accelerator_scalar_logistic_function(double data, double *result);

// Population mean along the last axis.
// data[q] -> scalar.
bool accelerator_scalar_mean_function(size_t q, const double *data, double *result);

// Apply one plus softplus to each element.
// data -> scalar.
bool accelerator_scalar_oneplus_function(double data, double *result);

// Apply cosh to each element.
// data -> scalar.
bool accelerator_scalar_cosh_function(double data, double *result);

// Apply sinh to each element.
// data -> scalar.
bool accelerator_scalar_sinh_function(double data, double *result);

// Apply tanh to each element.
// data -> scalar.
bool accelerator_scalar_tanh_function(double data, double *result);

// Apply exponentiator to each element.
// data -> scalar.
bool accelerator_scalar_exponentiator_function(double data, double *result);

// Apply logarithm to each element.
// data -> scalar.
bool accelerator_scalar_logarithm_function(double data, double *result);

// Population standard deviation along the last axis.
// data[n,q], mean[n] -> result[n].
bool accelerator_vector_deviation_function(size_t n, size_t q, const double *data, const double *mean,
                                           double *result);

// Apply logistic to each element.
// data[n] -> result[n].
bool accelerator_vector_logistic_function(size_t n, const double *data, double *result);

// Population mean along the last axis.
// data[n,q] -> result[n].
bool accelerator_vector_mean_function(size_t n, size_t q, const double *data, double *result);

// Apply one plus softplus to each element.
// data[n] -> result[n].
bool accelerator_vector_oneplus_function(size_t n, const double *data, double *result);

// Apply cosh to each element.
// data[n] -> result[n].
bool accelerator_vector_cosh_function(size_t n, const double *data, double *result);

// Apply sinh to each element.
// data[n] -> result[n].
bool accelerator_vector_sinh_function(size_t n, const double *data, double *result);

// Apply tanh to each element.
// data[n] -> result[n].
bool accelerator_vector_tanh_function(size_t n, const double *data, double *result);

// Apply exponentiator to each element.
// data[n] -> result[n].
bool accelerator_vector_exponentiator_function(size_t n, const double *data, double *result);

// Apply logarithm to each element.
// data[n] -> result[n].
bool accelerator_vector_logarithm_function(size_t n, const double *data, double *result);
