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

#include "ann_controller.hpp"
#include <cmath>

// Verify the group with a deterministic numerical example per operation.
bool check_intelligence_modeling_ann_components() {
  {
    const auto actual = ntm_modeling_ann_components_scaled_dot_product_attention(
        2, 2, 2, 2, std::vector<double>{0.625, 0.125, 0.5, 0.875},
        std::vector<double>{0.75, 0.25, 0.625, 0.125}, std::vector<double>{0.875, 0.375, 0.75, 0.25});
    const auto expected =
        std::vector<double>{0.8104291564120258, 0.31042915641202573, 0.8121547365291932, 0.3121547365291933};
    if (actual.size() != expected.size()) return false;
    for (std::size_t i = 0; i < expected.size(); ++i)
      if (!(std::abs(actual[i] - expected[i]) < 1e-10)) return false;
  }
  {
    const auto actual = ntm_modeling_ann_components_masked_scaled_dot_product_attention(
        2, 2, 2, 2, std::vector<double>{0.625, 0.125, 0.5, 0.875},
        std::vector<double>{0.75, 0.25, 0.625, 0.125}, std::vector<double>{0.875, 0.375, 0.75, 0.25},
        std::vector<double>{-1.0, -4.0, -7.0, -3.0});
    const auto expected =
        std::vector<double>{0.8686859806906851, 0.3686859806906852, 0.7522240123137308, 0.2522240123137308};
    if (actual.size() != expected.size()) return false;
    for (std::size_t i = 0; i < expected.size(); ++i)
      if (!(std::abs(actual[i] - expected[i]) < 1e-10)) return false;
  }
  {
    const auto actual = ntm_modeling_ann_components_multi_head_attention(
        2, 2, 2, 2, 2, std::vector<double>{0.75, 0.25, 0.625, 0.125, 0.5, 0.875, 0.375, 0.75},
        std::vector<double>{0.875, 0.375, 0.75, 0.25, 0.625, 0.125, 0.5, 0.875},
        std::vector<double>{0.125, 0.5, 0.875, 0.375, 0.75, 0.25, 0.625, 0.125});
    const auto expected = std::vector<double>{0.4793050287515224, 0.4409491618747463, 0.48343796598644795,
                                              0.4402603390022587, 0.6895708435879743, 0.18957084358797424,
                                              0.6912932689196607, 0.19129326891966064};
    if (actual.size() != expected.size()) return false;
    for (std::size_t i = 0; i < expected.size(); ++i)
      if (!(std::abs(actual[i] - expected[i]) < 1e-10)) return false;
  }
  {
    const auto actual = ntm_modeling_ann_components_masked_multi_head_attention(
        2, 2, 2, 2, 2, std::vector<double>{0.75, 0.25, 0.625, 0.125, 0.5, 0.875, 0.375, 0.75},
        std::vector<double>{0.875, 0.375, 0.75, 0.25, 0.625, 0.125, 0.5, 0.875},
        std::vector<double>{0.125, 0.5, 0.875, 0.375, 0.75, 0.25, 0.625, 0.125},
        std::vector<double>{-2.0, -5.0, -1.0, -4.0});
    const auto expected = std::vector<double>{0.15700760535837743, 0.49466539910693713, 0.15769158004650088,
                                              0.49455140332558317, 0.7444350848367475,  0.24443508483674753,
                                              0.7447215390913907,  0.24472153909139074};
    if (actual.size() != expected.size()) return false;
    for (std::size_t i = 0; i < expected.size(); ++i)
      if (!(std::abs(actual[i] - expected[i]) < 1e-10)) return false;
  }
  {
    const auto actual = ntm_modeling_ann_functions_layer_norm(
        2, 2, std::vector<double>{0.375, 0.75, 0.25, 0.625}, std::vector<double>{0.5, 0.875},
        std::vector<double>{0.625, 0.125});
    const auto expected =
        std::vector<double>{0.12507109594433585, 0.9998755820974122, 0.12507109594433585, 0.9998755820974122};
    if (actual.size() != expected.size()) return false;
    for (std::size_t i = 0; i < expected.size(); ++i)
      if (!(std::abs(actual[i] - expected[i]) < 1e-10)) return false;
  }
  {
    const auto actual = ntm_modeling_ann_functions_positional_encoding(
        2, 2, std::vector<double>{0.375, 0.75, 0.25, 0.625}, std::vector<double>{0.5, 0.875, 0.375, 0.75});
    const auto expected = std::vector<double>{0.875, 1.625, 0.625, 1.375};
    if (actual.size() != expected.size()) return false;
    for (std::size_t i = 0; i < expected.size(); ++i)
      if (!(std::abs(actual[i] - expected[i]) < 1e-10)) return false;
  }
  {
    const auto actual = ntm_modeling_ann_inputs_keys_vector(
        2, 2, 2, std::vector<double>{0.5, 0.875, 0.375, 0.75}, std::vector<double>{0.625, 0.125, 0.5, 0.875});
    const auto expected = std::vector<double>{0.359375, 0.640625, 0.578125, 1.09375};
    if (actual.size() != expected.size()) return false;
    for (std::size_t i = 0; i < expected.size(); ++i)
      if (!(std::abs(actual[i] - expected[i]) < 1e-10)) return false;
  }
  {
    const auto actual = ntm_modeling_ann_inputs_queries_vector(
        2, 2, 2, std::vector<double>{0.5, 0.875, 0.375, 0.75}, std::vector<double>{0.625, 0.125, 0.5, 0.875});
    const auto expected = std::vector<double>{0.359375, 0.640625, 0.578125, 1.09375};
    if (actual.size() != expected.size()) return false;
    for (std::size_t i = 0; i < expected.size(); ++i)
      if (!(std::abs(actual[i] - expected[i]) < 1e-10)) return false;
  }
  {
    const auto actual = ntm_modeling_ann_inputs_values_vector(
        2, 2, 2, std::vector<double>{0.5, 0.875, 0.375, 0.75}, std::vector<double>{0.625, 0.125, 0.5, 0.875});
    const auto expected = std::vector<double>{0.359375, 0.640625, 0.578125, 1.09375};
    if (actual.size() != expected.size()) return false;
    for (std::size_t i = 0; i < expected.size(); ++i)
      if (!(std::abs(actual[i] - expected[i]) < 1e-10)) return false;
  }
  {
    const auto actual = ntm_modeling_ann_inputs_inputs_vector(
        2, 2, 2, std::vector<double>{0.5, 0.875, 0.375, 0.75}, std::vector<double>{0.625, 0.125, 0.5, 0.875},
        std::vector<double>{0.75, 0.25});
    const auto expected = std::vector<double>{1.109375, 0.890625, 1.328125, 1.34375};
    if (actual.size() != expected.size()) return false;
    for (std::size_t i = 0; i < expected.size(); ++i)
      if (!(std::abs(actual[i] - expected[i]) < 1e-10)) return false;
  }
  {
    const auto actual = ntm_modeling_ann_controller_fnn_fnn(
        2, 2, 2, 2, std::vector<double>{0.625, 0.125, 0.5, 0.875}, std::vector<double>{0.75, 0.25},
        std::vector<double>{0.875, 0.375, 0.75, 0.25}, std::vector<double>{0.125, 0.5},
        std::vector<double>{0.25, 0.625, 0.125, 0.5});
    const auto expected = std::vector<double>{1.8125, 1.1640625, 1.595703125, 1.080078125};
    if (actual.size() != expected.size()) return false;
    for (std::size_t i = 0; i < expected.size(); ++i)
      if (!(std::abs(actual[i] - expected[i]) < 1e-10)) return false;
  }
  {
    const auto actual = ntm_modeling_ann_top_encoder(
        2, 2, 2, std::vector<double>{0.5, 0.875, 0.375, 0.75}, std::vector<double>{0.625, 0.125, 0.5, 0.875},
        std::vector<double>{0.75, 0.25}, std::vector<double>{0.875, 0.375, 0.75, 0.25},
        std::vector<double>{0.125, 0.5});
    const auto expected =
        std::vector<double>{4.362911282202197, 3.4721621839750583, 4.019231997924101, 3.262026850159308};
    if (actual.size() != expected.size()) return false;
    for (std::size_t i = 0; i < expected.size(); ++i)
      if (!(std::abs(actual[i] - expected[i]) < 1e-10)) return false;
  }
  {
    const auto actual = ntm_modeling_ann_top_decoder(
        2, 2, 2, 2, std::vector<double>{0.625, 0.125, 0.5, 0.875},
        std::vector<double>{0.75, 0.25, 0.625, 0.125}, std::vector<double>{0.875, 0.375, 0.75, 0.25},
        std::vector<double>{0.125, 0.5}, std::vector<double>{0.25, 0.625, 0.125, 0.5},
        std::vector<double>{0.375, 0.75});
    const auto expected =
        std::vector<double>{2.2013160959508995, 2.5448602452282527, 2.2097321960526215, 3.652385891703585};
    if (actual.size() != expected.size()) return false;
    for (std::size_t i = 0; i < expected.size(); ++i)
      if (!(std::abs(actual[i] - expected[i]) < 1e-10)) return false;
  }
  {
    const auto actual = ntm_modeling_ann_top_controller(
        2, 2, 2, 2, 2, std::vector<double>{0.75, 0.25, 0.625, 0.125},
        std::vector<double>{0.875, 0.375, 0.75, 0.25}, std::vector<double>{0.125, 0.5, 0.875, 0.375},
        std::vector<double>{0.25, 0.625}, std::vector<double>{0.375, 0.75, 0.25, 0.625},
        std::vector<double>{0.5, 0.875}, std::vector<double>{0.625, 0.125, 0.5, 0.875});
    const auto expected =
        std::vector<double>{3.3430778363759375, 3.1158387566631927, 3.0735327856632733, 2.8381926251914047};
    if (actual.size() != expected.size()) return false;
    for (std::size_t i = 0; i < expected.size(); ++i)
      if (!(std::abs(actual[i] - expected[i]) < 1e-10)) return false;
  }
  {
    const auto actual = ntm_modeling_ann_controller_lstm_lstm(
        2, 2,
        std::vector<double>{0.375, 0.75, 0.25, 0.625, 0.125, 0.5, 0.875, 0.375, 0.75, 0.25, 0.625, 0.125, 0.5,
                            0.875, 0.375, 0.75},
        std::vector<double>{0.5, 0.875, 0.375, 0.75, 0.25, 0.625, 0.125, 0.5, 0.875, 0.375, 0.75, 0.25, 0.625,
                            0.125, 0.5, 0.875},
        std::vector<double>{0.625, 0.125, 0.5, 0.875, 0.375, 0.75, 0.25, 0.625},
        std::vector<double>{0.75, 0.25}, std::vector<double>{0.875, 0.375}, std::vector<double>{0.125, 0.5});
    const auto expected = std::vector<double>{0.6922681498165542, 0.5957021855465491};
    if (actual.size() != expected.size()) return false;
    for (std::size_t i = 0; i < expected.size(); ++i)
      if (!(std::abs(actual[i] - expected[i]) < 1e-10)) return false;
  }
  return true;
}
