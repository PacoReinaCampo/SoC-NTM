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

#include "../accelerator_math.hpp"
#include <cmath>
#include <stdexcept>

// Apply one plus softplus to each element.
// data[n] -> result[n].
std::vector<double> accelerator_vector_oneplus_function(std::size_t n, const std::vector<double>& data) {
  if (n == 0 || data.size() != n) throw std::invalid_argument("Invalid vector_oneplus_function dimensions");
  std::vector<double> result(n);
  double value;
  double answer;
  for (size_t i = 0; i < n; ++i) {
    value = data[i];
    answer = 1.0 + std::log((1.0 + std::exp((-std::abs(value)))));
    if (value > 0.0) {
      answer = answer + value;
    }
    result[i] = answer;
  }
  return result;
}

// Apply cosh to each element.
// data[n] -> result[n].
std::vector<double> accelerator_vector_cosh_function(std::size_t n, const std::vector<double>& data) {
  if (n == 0 || data.size() != n) throw std::invalid_argument("Invalid vector_cosh_function dimensions");
  std::vector<double> result(n);
  double value;
  double answer;
  for (size_t i = 0; i < n; ++i) {
    value = data[i];
    answer = std::cosh(value);
    result[i] = answer;
  }
  return result;
}

// Apply sinh to each element.
// data[n] -> result[n].
std::vector<double> accelerator_vector_sinh_function(std::size_t n, const std::vector<double>& data) {
  if (n == 0 || data.size() != n) throw std::invalid_argument("Invalid vector_sinh_function dimensions");
  std::vector<double> result(n);
  double value;
  double answer;
  for (size_t i = 0; i < n; ++i) {
    value = data[i];
    answer = std::sinh(value);
    result[i] = answer;
  }
  return result;
}

// Apply tanh to each element.
// data[n] -> result[n].
std::vector<double> accelerator_vector_tanh_function(std::size_t n, const std::vector<double>& data) {
  if (n == 0 || data.size() != n) throw std::invalid_argument("Invalid vector_tanh_function dimensions");
  std::vector<double> result(n);
  double value;
  double answer;
  for (size_t i = 0; i < n; ++i) {
    value = data[i];
    answer = std::tanh(value);
    result[i] = answer;
  }
  return result;
}

// Apply exponentiator to each element.
// data[n] -> result[n].
std::vector<double> accelerator_vector_exponentiator_function(std::size_t n,
                                                              const std::vector<double>& data) {
  if (n == 0 || data.size() != n)
    throw std::invalid_argument("Invalid vector_exponentiator_function dimensions");
  std::vector<double> result(n);
  double value;
  double answer;
  for (size_t i = 0; i < n; ++i) {
    value = data[i];
    answer = std::exp(value);
    result[i] = answer;
  }
  return result;
}

// Apply logarithm to each element.
// data[n] -> result[n].
std::vector<double> accelerator_vector_logarithm_function(std::size_t n, const std::vector<double>& data) {
  if (n == 0 || data.size() != n) throw std::invalid_argument("Invalid vector_logarithm_function dimensions");
  std::vector<double> result(n);
  double value;
  double answer;
  for (size_t i = 0; i < n; ++i) {
    value = data[i];
    if (!(value > 0.0)) throw std::invalid_argument("vector_logarithm_function");
    answer = std::log(value);
    result[i] = answer;
  }
  return result;
}
