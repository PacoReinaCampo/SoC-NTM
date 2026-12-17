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

#include <cstddef>
#include <vector>

// Row-major arrays. Invalid inputs throw std::invalid_argument.

// Causal convolution truncated to the input shape.
// left[m,n], right[m,n] -> result[m,n].
std::vector<double> accelerator_matrix_convolution(std::size_t m, std::size_t n,
                                                   const std::vector<double>& left,
                                                   const std::vector<double>& right);

// Backward difference with zero initial sample.
// data[m,n], step0, step1, axis -> result[m,n].
std::vector<double> accelerator_matrix_differentiation(std::size_t m, std::size_t n,
                                                       const std::vector<double>& data, double step0,
                                                       double step1, std::size_t axis);

// Accumulate rectangular samples in row-major stream order.
// data[m,n], step -> result[m,n].
std::vector<double> accelerator_matrix_integration(std::size_t m, std::size_t n,
                                                   const std::vector<double>& data, double step);

// Gauss-Jordan inverse with partial pivoting.
// data[n,n] -> result[n,n].
std::vector<double> accelerator_matrix_inverse(std::size_t n, const std::vector<double>& data);

// Reduce the last axis by product.
// data[m,n,q] -> result[m,n].
std::vector<double> accelerator_matrix_multiplication(std::size_t m, std::size_t n, std::size_t q,
                                                      const std::vector<double>& data);

// Contract the inner matrix dimensions.
// left[m,n], right[n,p] -> result[m,p].
std::vector<double> accelerator_matrix_product(std::size_t m, std::size_t n, std::size_t p,
                                               const std::vector<double>& left,
                                               const std::vector<double>& right);

// Stable softmax along the last axis.
// data[m,n] -> result[m,n].
std::vector<double> accelerator_matrix_softmax(std::size_t m, std::size_t n, const std::vector<double>& data);

// Reduce the last axis by sum.
// data[m,n,q] -> result[m,n].
std::vector<double> accelerator_matrix_summation(std::size_t m, std::size_t n, std::size_t q,
                                                 const std::vector<double>& data);

// Swap the final two axes.
// data[m,n] -> result[n,m].
std::vector<double> accelerator_matrix_transpose(std::size_t m, std::size_t n,
                                                 const std::vector<double>& data);

// Sum causal matrix and vector convolutions over columns.
// weights[m,n], data[n] -> result[m].
std::vector<double> accelerator_matrix_vector_convolution(std::size_t m, std::size_t n,
                                                          const std::vector<double>& weights,
                                                          const std::vector<double>& data);

// Matrix by column vector.
// weights[m,n], data[n] -> result[m].
std::vector<double> accelerator_matrix_vector_product(std::size_t m, std::size_t n,
                                                      const std::vector<double>& weights,
                                                      const std::vector<double>& data);

// Outer product of two vectors.
// left[m], right[n] -> result[m,n].
std::vector<double> accelerator_transpose_vector_product(std::size_t m, std::size_t n,
                                                         const std::vector<double>& left,
                                                         const std::vector<double>& right);

// Reduce the last axis by product.
// data[q] -> scalar.
double accelerator_scalar_multiplication(std::size_t q, const std::vector<double>& data);

// Reduce the last axis by sum.
// data[q] -> scalar.
double accelerator_scalar_summation(std::size_t q, const std::vector<double>& data);

// Causal convolution truncated to the input shape.
// left[b,m,n], right[b,m,n] -> result[b,m,n].
std::vector<double> accelerator_tensor_convolution(std::size_t b, std::size_t m, std::size_t n,
                                                   const std::vector<double>& left,
                                                   const std::vector<double>& right);

// Backward difference with zero initial sample.
// data[b,m,n], step0, step1, step2, axis -> result[b,m,n].
std::vector<double> accelerator_tensor_differentiation(std::size_t b, std::size_t m, std::size_t n,
                                                       const std::vector<double>& data, double step0,
                                                       double step1, double step2, std::size_t axis);

// Accumulate rectangular samples in row-major stream order.
// data[b,m,n], step -> result[b,m,n].
std::vector<double> accelerator_tensor_integration(std::size_t b, std::size_t m, std::size_t n,
                                                   const std::vector<double>& data, double step);

// Gauss-Jordan inverse with partial pivoting.
// data[b,n,n] -> result[b,n,n].
std::vector<double> accelerator_tensor_inverse(std::size_t b, std::size_t n, const std::vector<double>& data);

// Sum causal tensor and matrix convolutions over depth.
// weights[b,m,n], data[b,m] -> result[b,m].
std::vector<double> accelerator_tensor_matrix_convolution(std::size_t b, std::size_t m, std::size_t n,
                                                          const std::vector<double>& weights,
                                                          const std::vector<double>& data);

// Apply one matrix per batch to one vector per batch.
// weights[b,m,n], data[b,n] -> result[b,m].
std::vector<double> accelerator_tensor_matrix_product(std::size_t b, std::size_t m, std::size_t n,
                                                      const std::vector<double>& weights,
                                                      const std::vector<double>& data);

// Reduce the last axis by product.
// data[b,m,n,q] -> result[b,m,n].
std::vector<double> accelerator_tensor_multiplication(std::size_t b, std::size_t m, std::size_t n,
                                                      std::size_t q, const std::vector<double>& data);

// Contract the inner matrix dimensions.
// left[b,m,n], right[b,n,p] -> result[b,m,p].
std::vector<double> accelerator_tensor_product(std::size_t b, std::size_t m, std::size_t n, std::size_t p,
                                               const std::vector<double>& left,
                                               const std::vector<double>& right);

// Stable softmax along the last axis.
// data[b,m,n] -> result[b,m,n].
std::vector<double> accelerator_tensor_softmax(std::size_t b, std::size_t m, std::size_t n,
                                               const std::vector<double>& data);

// Reduce the last axis by sum.
// data[b,m,n,q] -> result[b,m,n].
std::vector<double> accelerator_tensor_summation(std::size_t b, std::size_t m, std::size_t n, std::size_t q,
                                                 const std::vector<double>& data);

// Swap the final two axes.
// data[b,m,n] -> result[b,n,m].
std::vector<double> accelerator_tensor_transpose(std::size_t b, std::size_t m, std::size_t n,
                                                 const std::vector<double>& data);

// Inner product.
// left[n], right[n] -> scalar.
double accelerator_dot_product(std::size_t n, const std::vector<double>& left,
                               const std::vector<double>& right);

// Causal convolution truncated to the input shape.
// left[n], right[n] -> result[n].
std::vector<double> accelerator_vector_convolution(std::size_t n, const std::vector<double>& left,
                                                   const std::vector<double>& right);

// Normalized inner product with zero for a zero norm.
// left[n], right[n] -> scalar.
double accelerator_vector_cosine_similarity(std::size_t n, const std::vector<double>& left,
                                            const std::vector<double>& right);

// Backward difference with zero initial sample.
// data[n], step0 -> result[n].
std::vector<double> accelerator_vector_differentiation(std::size_t n, const std::vector<double>& data,
                                                       double step0);

// Accumulate rectangular samples in row-major stream order.
// data[n], step -> result[n].
std::vector<double> accelerator_vector_integration(std::size_t n, const std::vector<double>& data,
                                                   double step);

// Euclidean norm.
// data[n] -> scalar.
double accelerator_vector_module(std::size_t n, const std::vector<double>& data);

// Reduce the last axis by product.
// data[n,q] -> result[n].
std::vector<double> accelerator_vector_multiplication(std::size_t n, std::size_t q,
                                                      const std::vector<double>& data);

// Stable softmax along the last axis.
// data[n] -> result[n].
std::vector<double> accelerator_vector_softmax(std::size_t n, const std::vector<double>& data);

// Reduce the last axis by sum.
// data[n,q] -> result[n].
std::vector<double> accelerator_vector_summation(std::size_t n, std::size_t q,
                                                 const std::vector<double>& data);

bool check_algebra_matrix();
bool check_algebra_scalar();
bool check_algebra_tensor();
bool check_algebra_vector();
