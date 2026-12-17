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

// Causal convolution truncated to the input shape.
// left[m,n], right[m,n] -> result[m,n].
bool accelerator_matrix_convolution(size_t m, size_t n, const double *left, const double *right,
                                    double *result);

// Backward difference with zero initial sample.
// data[m,n], step0, step1, axis -> result[m,n].
bool accelerator_matrix_differentiation(size_t m, size_t n, const double *data, double step0, double step1,
                                        size_t axis, double *result);

// Accumulate rectangular samples in row-major stream order.
// data[m,n], step -> result[m,n].
bool accelerator_matrix_integration(size_t m, size_t n, const double *data, double step, double *result);

// Gauss-Jordan inverse with partial pivoting.
// data[n,n] -> result[n,n].
bool accelerator_matrix_inverse(size_t n, const double *data, double *result);

// Reduce the last axis by product.
// data[m,n,q] -> result[m,n].
bool accelerator_matrix_multiplication(size_t m, size_t n, size_t q, const double *data, double *result);

// Contract the inner matrix dimensions.
// left[m,n], right[n,p] -> result[m,p].
bool accelerator_matrix_product(size_t m, size_t n, size_t p, const double *left, const double *right,
                                double *result);

// Stable softmax along the last axis.
// data[m,n] -> result[m,n].
bool accelerator_matrix_softmax(size_t m, size_t n, const double *data, double *result);

// Reduce the last axis by sum.
// data[m,n,q] -> result[m,n].
bool accelerator_matrix_summation(size_t m, size_t n, size_t q, const double *data, double *result);

// Swap the final two axes.
// data[m,n] -> result[n,m].
bool accelerator_matrix_transpose(size_t m, size_t n, const double *data, double *result);

// Sum causal matrix and vector convolutions over columns.
// weights[m,n], data[n] -> result[m].
bool accelerator_matrix_vector_convolution(size_t m, size_t n, const double *weights, const double *data,
                                           double *result);

// Matrix by column vector.
// weights[m,n], data[n] -> result[m].
bool accelerator_matrix_vector_product(size_t m, size_t n, const double *weights, const double *data,
                                       double *result);

// Outer product of two vectors.
// left[m], right[n] -> result[m,n].
bool accelerator_transpose_vector_product(size_t m, size_t n, const double *left, const double *right,
                                          double *result);

// Reduce the last axis by product.
// data[q] -> scalar.
bool accelerator_scalar_multiplication(size_t q, const double *data, double *result);

// Reduce the last axis by sum.
// data[q] -> scalar.
bool accelerator_scalar_summation(size_t q, const double *data, double *result);

// Causal convolution truncated to the input shape.
// left[b,m,n], right[b,m,n] -> result[b,m,n].
bool accelerator_tensor_convolution(size_t b, size_t m, size_t n, const double *left, const double *right,
                                    double *result);

// Backward difference with zero initial sample.
// data[b,m,n], step0, step1, step2, axis -> result[b,m,n].
bool accelerator_tensor_differentiation(size_t b, size_t m, size_t n, const double *data, double step0,
                                        double step1, double step2, size_t axis, double *result);

// Accumulate rectangular samples in row-major stream order.
// data[b,m,n], step -> result[b,m,n].
bool accelerator_tensor_integration(size_t b, size_t m, size_t n, const double *data, double step,
                                    double *result);

// Gauss-Jordan inverse with partial pivoting.
// data[b,n,n] -> result[b,n,n].
bool accelerator_tensor_inverse(size_t b, size_t n, const double *data, double *result);

// Sum causal tensor and matrix convolutions over depth.
// weights[b,m,n], data[b,m] -> result[b,m].
bool accelerator_tensor_matrix_convolution(size_t b, size_t m, size_t n, const double *weights,
                                           const double *data, double *result);

// Apply one matrix per batch to one vector per batch.
// weights[b,m,n], data[b,n] -> result[b,m].
bool accelerator_tensor_matrix_product(size_t b, size_t m, size_t n, const double *weights,
                                       const double *data, double *result);

// Reduce the last axis by product.
// data[b,m,n,q] -> result[b,m,n].
bool accelerator_tensor_multiplication(size_t b, size_t m, size_t n, size_t q, const double *data,
                                       double *result);

// Contract the inner matrix dimensions.
// left[b,m,n], right[b,n,p] -> result[b,m,p].
bool accelerator_tensor_product(size_t b, size_t m, size_t n, size_t p, const double *left,
                                const double *right, double *result);

// Stable softmax along the last axis.
// data[b,m,n] -> result[b,m,n].
bool accelerator_tensor_softmax(size_t b, size_t m, size_t n, const double *data, double *result);

// Reduce the last axis by sum.
// data[b,m,n,q] -> result[b,m,n].
bool accelerator_tensor_summation(size_t b, size_t m, size_t n, size_t q, const double *data, double *result);

// Swap the final two axes.
// data[b,m,n] -> result[b,n,m].
bool accelerator_tensor_transpose(size_t b, size_t m, size_t n, const double *data, double *result);

// Inner product.
// left[n], right[n] -> scalar.
bool accelerator_dot_product(size_t n, const double *left, const double *right, double *result);

// Causal convolution truncated to the input shape.
// left[n], right[n] -> result[n].
bool accelerator_vector_convolution(size_t n, const double *left, const double *right, double *result);

// Normalized inner product with zero for a zero norm.
// left[n], right[n] -> scalar.
bool accelerator_vector_cosine_similarity(size_t n, const double *left, const double *right, double *result);

// Backward difference with zero initial sample.
// data[n], step0 -> result[n].
bool accelerator_vector_differentiation(size_t n, const double *data, double step0, double *result);

// Accumulate rectangular samples in row-major stream order.
// data[n], step -> result[n].
bool accelerator_vector_integration(size_t n, const double *data, double step, double *result);

// Euclidean norm.
// data[n] -> scalar.
bool accelerator_vector_module(size_t n, const double *data, double *result);

// Reduce the last axis by product.
// data[n,q] -> result[n].
bool accelerator_vector_multiplication(size_t n, size_t q, const double *data, double *result);

// Stable softmax along the last axis.
// data[n] -> result[n].
bool accelerator_vector_softmax(size_t n, const double *data, double *result);

// Reduce the last axis by sum.
// data[n,q] -> result[n].
bool accelerator_vector_summation(size_t n, size_t q, const double *data, double *result);
