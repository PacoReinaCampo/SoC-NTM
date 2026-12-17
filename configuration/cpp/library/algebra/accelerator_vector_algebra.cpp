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

#include "accelerator_algebra.hpp"
#include <cmath>

// Verify the group with a deterministic numerical example per operation.
bool check_algebra_vector() {
  {
    const auto actual =
        accelerator_vector_multiplication(2, 2, std::vector<double>{0.375, 0.75, 0.25, 0.625});
    const auto expected = std::vector<double>{0.28125, 0.15625};
    if (actual.size() != expected.size()) return false;
    for (std::size_t i = 0; i < expected.size(); ++i)
      if (!(std::abs(actual[i] - expected[i]) < 1e-10)) return false;
  }
  {
    const auto actual = accelerator_vector_summation(2, 2, std::vector<double>{0.375, 0.75, 0.25, 0.625});
    const auto expected = std::vector<double>{1.125, 0.875};
    if (actual.size() != expected.size()) return false;
    for (std::size_t i = 0; i < expected.size(); ++i)
      if (!(std::abs(actual[i] - expected[i]) < 1e-10)) return false;
  }
  {
    const auto actual =
        accelerator_vector_convolution(2, std::vector<double>{0.25, 0.625}, std::vector<double>{0.375, 0.75});
    const auto expected = std::vector<double>{0.09375, 0.421875};
    if (actual.size() != expected.size()) return false;
    for (std::size_t i = 0; i < expected.size(); ++i)
      if (!(std::abs(actual[i] - expected[i]) < 1e-10)) return false;
  }
  {
    const auto actual = accelerator_vector_integration(2, std::vector<double>{0.25, 0.625}, 0.5);
    const auto expected = std::vector<double>{0.125, 0.4375};
    if (actual.size() != expected.size()) return false;
    for (std::size_t i = 0; i < expected.size(); ++i)
      if (!(std::abs(actual[i] - expected[i]) < 1e-10)) return false;
  }
  {
    const auto actual = accelerator_vector_differentiation(2, std::vector<double>{0.25, 0.625}, 0.5);
    const auto expected = std::vector<double>{0.0, 0.75};
    if (actual.size() != expected.size()) return false;
    for (std::size_t i = 0; i < expected.size(); ++i)
      if (!(std::abs(actual[i] - expected[i]) < 1e-10)) return false;
  }
  {
    const auto actual = accelerator_vector_softmax(2, std::vector<double>{0.25, 0.625});
    const auto expected = std::vector<double>{1.0, 0.5926665999540698};
    if (actual.size() != expected.size()) return false;
    for (std::size_t i = 0; i < expected.size(); ++i)
      if (!(std::abs(actual[i] - expected[i]) < 1e-10)) return false;
  }
  {
    const auto actual = std::vector<double>{
        accelerator_dot_product(2, std::vector<double>{0.25, 0.625}, std::vector<double>{0.375, 0.75})};
    const auto expected = std::vector<double>{0.5625};
    if (actual.size() != expected.size()) return false;
    for (std::size_t i = 0; i < expected.size(); ++i)
      if (!(std::abs(actual[i] - expected[i]) < 1e-10)) return false;
  }
  {
    const auto actual = std::vector<double>{accelerator_vector_module(2, std::vector<double>{0.25, 0.625})};
    const auto expected = std::vector<double>{0.673145600891813};
    if (actual.size() != expected.size()) return false;
    for (std::size_t i = 0; i < expected.size(); ++i)
      if (!(std::abs(actual[i] - expected[i]) < 1e-10)) return false;
  }
  {
    const auto actual = std::vector<double>{accelerator_vector_cosine_similarity(
        2, std::vector<double>{0.25, 0.625}, std::vector<double>{0.375, 0.75})};
    const auto expected = std::vector<double>{0.9965457582448797};
    if (actual.size() != expected.size()) return false;
    for (std::size_t i = 0; i < expected.size(); ++i)
      if (!(std::abs(actual[i] - expected[i]) < 1e-10)) return false;
  }
  return true;
}
