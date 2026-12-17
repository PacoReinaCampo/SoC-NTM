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

#include "../../../../../library/intelligence/modeling/dnc/accelerator_controller.hpp"
#include <cmath>

int main(void) {
  {
    const auto actual = ntm_modeling_dnc_memory_vector_content_based_addressing(
        2, 2, std::vector<double>{0.375, 0.75}, 0.5, std::vector<double>{0.625, 0.125, 0.5, 0.875});
    const auto expected = std::vector<double>{0.4520825428991534, 0.5479174571008466};
    if (actual.size() != expected.size()) return 1;
    for (std::size_t i = 0; i < expected.size(); ++i)
      if (!(std::abs(actual[i] - expected[i]) < 1e-10)) return 1;
  }
  {
    const auto actual = ntm_modeling_dnc_memory_matrix_content_based_addressing(
        2, 2, 2, std::vector<double>{0.5, 0.875, 0.375, 0.75}, std::vector<double>{0.625, 0.125},
        std::vector<double>{0.75, 0.25, 0.625, 0.125});
    const auto expected =
        std::vector<double>{0.5138184442206989, 0.4861815557793012, 0.5029114098607035, 0.4970885901392965};
    if (actual.size() != expected.size()) return 1;
    for (std::size_t i = 0; i < expected.size(); ++i)
      if (!(std::abs(actual[i] - expected[i]) < 1e-10)) return 1;
  }
  {
    const auto actual = ntm_modeling_dnc_memory_sort_vector(2, std::vector<double>{0.25, 0.625});
    const auto expected = std::vector<double>{0.0, 1.0};
    if (actual.size() != expected.size()) return 1;
    for (std::size_t i = 0; i < expected.size(); ++i)
      if (!(std::abs(actual[i] - expected[i]) < 1e-10)) return 1;
  }
  {
    const auto actual = ntm_modeling_dnc_memory_allocation_weighting(2, std::vector<double>{0.25, 0.625});
    const auto expected = std::vector<double>{0.75, 0.09375};
    if (actual.size() != expected.size()) return 1;
    for (std::size_t i = 0; i < expected.size(); ++i)
      if (!(std::abs(actual[i] - expected[i]) < 1e-10)) return 1;
  }
  {
    const auto actual = ntm_modeling_dnc_memory_addressing(2, 2, std::vector<double>{0.375, 0.75}, 0.5,
                                                          std::vector<double>{0.625, 0.125, 0.5, 0.875},
                                                          std::vector<double>{0.75, 0.25}, 0.5, 0.5);
    const auto expected = std::vector<double>{0.12864563572478835, 0.3244793642752116};
    if (actual.size() != expected.size()) return 1;
    for (std::size_t i = 0; i < expected.size(); ++i)
      if (!(std::abs(actual[i] - expected[i]) < 1e-10)) return 1;
  }
  {
    const auto actual = ntm_modeling_dnc_memory_forward_weighting(
        2, 2, std::vector<double>{0.375, 0.75, 0.25, 0.625}, std::vector<double>{0.5, 0.875, 0.375, 0.75});
    const auto expected = std::vector<double>{0.84375, 0.671875, 0.703125, 0.5625};
    if (actual.size() != expected.size()) return 1;
    for (std::size_t i = 0; i < expected.size(); ++i)
      if (!(std::abs(actual[i] - expected[i]) < 1e-10)) return 1;
  }
  {
    const auto actual = ntm_modeling_dnc_memory_backward_weighting(
        2, 2, std::vector<double>{0.375, 0.75, 0.25, 0.625}, std::vector<double>{0.5, 0.875, 0.375, 0.75});
    const auto expected = std::vector<double>{0.40625, 0.921875, 0.328125, 0.75};
    if (actual.size() != expected.size()) return 1;
    for (std::size_t i = 0; i < expected.size(); ++i)
      if (!(std::abs(actual[i] - expected[i]) < 1e-10)) return 1;
  }
  {
    const auto actual = ntm_modeling_dnc_memory_memory_matrix(
        2, 2, std::vector<double>{0.375, 0.75, 0.25, 0.625}, std::vector<double>{0.5, 0.875},
        std::vector<double>{0.625, 0.125}, std::vector<double>{0.75, 0.25});
    const auto expected = std::vector<double>{0.546875, 0.71875, 0.6328125, 0.59765625};
    if (actual.size() != expected.size()) return 1;
    for (std::size_t i = 0; i < expected.size(); ++i)
      if (!(std::abs(actual[i] - expected[i]) < 1e-10)) return 1;
  }
  {
    const auto actual = ntm_modeling_dnc_memory_memory_retention_vector(
        2, 2, std::vector<double>{0.375, 0.75, 0.25, 0.625}, std::vector<double>{0.5, 0.875});
    const auto expected = std::vector<double>{0.634765625, 0.283203125};
    if (actual.size() != expected.size()) return 1;
    for (std::size_t i = 0; i < expected.size(); ++i)
      if (!(std::abs(actual[i] - expected[i]) < 1e-10)) return 1;
  }
  {
    const auto actual = ntm_modeling_dnc_memory_precedence_weighting(2, std::vector<double>{0.25, 0.625},
                                                                    std::vector<double>{0.375, 0.75});
    const auto expected = std::vector<double>{0.296875, 0.71875};
    if (actual.size() != expected.size()) return 1;
    for (std::size_t i = 0; i < expected.size(); ++i)
      if (!(std::abs(actual[i] - expected[i]) < 1e-10)) return 1;
  }
  {
    const auto actual = ntm_modeling_dnc_memory_temporal_link_matrix(
        2, std::vector<double>{0.25, 0.625, 0.125, 0.5}, std::vector<double>{0.375, 0.75},
        std::vector<double>{0.5, 0.875});
    const auto expected = std::vector<double>{0.0, 0.25, 0.359375, 0.0};
    if (actual.size() != expected.size()) return 1;
    for (std::size_t i = 0; i < expected.size(); ++i)
      if (!(std::abs(actual[i] - expected[i]) < 1e-10)) return 1;
  }
  {
    const auto actual = ntm_modeling_dnc_memory_usage_vector(2, std::vector<double>{0.25, 0.625},
                                                            std::vector<double>{0.375, 0.75},
                                                            std::vector<double>{0.5, 0.875});
    const auto expected = std::vector<double>{0.265625, 0.79296875};
    if (actual.size() != expected.size()) return 1;
    for (std::size_t i = 0; i < expected.size(); ++i)
      if (!(std::abs(actual[i] - expected[i]) < 1e-10)) return 1;
  }
  return 0;
}
