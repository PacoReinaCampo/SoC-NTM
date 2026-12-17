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

#include "../../../../../../library/intelligence/modeling/ann/ann_controller.hpp"
#include <cmath>

int main(void) {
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
    if (actual.size() != expected.size()) return 1;
    for (std::size_t i = 0; i < expected.size(); ++i)
      if (!(std::abs(actual[i] - expected[i]) < 1e-10)) return 1;
  }

  // Two-position PU-NTM frame with standard products.
  {
    const auto actual = accelerator_lstm_frame(
        2, 2, 1, 1, 2, 2, 0, {1.0, 0.5, -0.5, 1.0}, {1.0, -1.0}, {1.0, 0.0, 0.0, 1.0}, {0.0,
        1.0, 1.0, 0.0}, {0.5, 0.0, 0.0, 0.25}, {1.0, 1.0}, {0.5, -0.25}, {0.5}, {1.0,
        -1.0}, {1.0, -1.0}, {0.25, -0.5}, {0.0, 0.0});
    const double expected[] = {0.6962154964367854, -0.05432809051647356, 0.9405901681715804, -0.20482421480982513};
    for (int i = 0; i < 4; ++i)
      if (!(std::abs(actual[i] - expected[i]) < 1e-10)) return 1;
  }

  // Two-position PU-NTM frame with causal convolution.
  {
    const auto actual = accelerator_lstm_frame(
        2, 2, 1, 1, 2, 2, 1, {1.0, 0.5, -0.5, 1.0}, {1.0, -1.0}, {1.0, 0.0, 0.0, 1.0}, {0.0,
        1.0, 1.0, 0.0}, {0.5, 0.0, 0.0, 0.25}, {1.0, 1.0}, {0.5, -0.25}, {0.5}, {1.0,
        -1.0}, {1.0, -1.0}, {0.25, -0.5}, {0.0, 0.0});
    const double expected[] = {0.7400965990008489, -0.02729747882334623, 0.9813551531326903, -0.058295521623360984};
    for (int i = 0; i < 4; ++i)
      if (!(std::abs(actual[i] - expected[i]) < 1e-10)) return 1;
  }
  return 0;
}
