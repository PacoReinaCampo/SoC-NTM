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

// Element-wise addition.
// left[m,n], right[m,n] -> result[m,n].
std::vector<double> accelerator_matrix_adder(std::size_t m, std::size_t n, const std::vector<double>& left,
                                             const std::vector<double>& right);

// Element-wise division.
// left[m,n], right[m,n] -> result[m,n].
std::vector<double> accelerator_matrix_divider(std::size_t m, std::size_t n, const std::vector<double>& left,
                                               const std::vector<double>& right);

// Element-wise multiplication.
// left[m,n], right[m,n] -> result[m,n].
std::vector<double> accelerator_matrix_multiplier(std::size_t m, std::size_t n,
                                                  const std::vector<double>& left,
                                                  const std::vector<double>& right);

// Element-wise subtraction.
// left[m,n], right[m,n] -> result[m,n].
std::vector<double> accelerator_matrix_subtractor(std::size_t m, std::size_t n,
                                                  const std::vector<double>& left,
                                                  const std::vector<double>& right);

// Element-wise addition.
// left, right -> scalar.
double accelerator_scalar_adder(double left, double right);

// Element-wise division.
// left, right -> scalar.
double accelerator_scalar_divider(double left, double right);

// Element-wise multiplication.
// left, right -> scalar.
double accelerator_scalar_multiplier(double left, double right);

// Element-wise subtraction.
// left, right -> scalar.
double accelerator_scalar_subtractor(double left, double right);

// Element-wise addition.
// left[b,m,n], right[b,m,n] -> result[b,m,n].
std::vector<double> accelerator_tensor_adder(std::size_t b, std::size_t m, std::size_t n,
                                             const std::vector<double>& left,
                                             const std::vector<double>& right);

// Element-wise division.
// left[b,m,n], right[b,m,n] -> result[b,m,n].
std::vector<double> accelerator_tensor_divider(std::size_t b, std::size_t m, std::size_t n,
                                               const std::vector<double>& left,
                                               const std::vector<double>& right);

// Element-wise multiplication.
// left[b,m,n], right[b,m,n] -> result[b,m,n].
std::vector<double> accelerator_tensor_multiplier(std::size_t b, std::size_t m, std::size_t n,
                                                  const std::vector<double>& left,
                                                  const std::vector<double>& right);

// Element-wise subtraction.
// left[b,m,n], right[b,m,n] -> result[b,m,n].
std::vector<double> accelerator_tensor_subtractor(std::size_t b, std::size_t m, std::size_t n,
                                                  const std::vector<double>& left,
                                                  const std::vector<double>& right);

// Element-wise addition.
// left[n], right[n] -> result[n].
std::vector<double> accelerator_vector_adder(std::size_t n, const std::vector<double>& left,
                                             const std::vector<double>& right);

// Element-wise division.
// left[n], right[n] -> result[n].
std::vector<double> accelerator_vector_divider(std::size_t n, const std::vector<double>& left,
                                               const std::vector<double>& right);

// Element-wise multiplication.
// left[n], right[n] -> result[n].
std::vector<double> accelerator_vector_multiplier(std::size_t n, const std::vector<double>& left,
                                                  const std::vector<double>& right);

// Element-wise subtraction.
// left[n], right[n] -> result[n].
std::vector<double> accelerator_vector_subtractor(std::size_t n, const std::vector<double>& left,
                                                  const std::vector<double>& right);

bool check_arithmetic_matrix();
bool check_arithmetic_scalar();
bool check_arithmetic_tensor();
bool check_arithmetic_vector();
