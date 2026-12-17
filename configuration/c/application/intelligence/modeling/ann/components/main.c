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

#include "../../../../../library/intelligence/modeling/ann/components/accelerator_scaled_dot_product_attention.h"
#include "../../../../../library/intelligence/modeling/ann/components/accelerator_masked_scaled_dot_product_attention.h"
#include "../../../../../library/intelligence/modeling/ann/components/accelerator_multi_head_attention.h"
#include "../../../../../library/intelligence/modeling/ann/components/accelerator_masked_multi_head_attention.h"
#include <math.h>

int main(void) {
  {
    double actual[4];
    const double expected[] = {0.8104291564120258, 0.31042915641202573, 0.8121547365291932,
                               0.3121547365291933};
    if (!ntm_modeling_ann_components_scaled_dot_product_attention(
            2, 2, 2, 2, (double[]){0.625, 0.125, 0.5, 0.875}, (double[]){0.75, 0.25, 0.625, 0.125},
            (double[]){0.875, 0.375, 0.75, 0.25}, actual))
      return 1;
    for (size_t i = 0; i < 4; ++i)
      if (!(fabs(actual[i] - expected[i]) < 1e-10)) return 1;
  }
  {
    double actual[4];
    const double expected[] = {0.8686859806906851, 0.3686859806906852, 0.7522240123137308,
                               0.2522240123137308};
    if (!ntm_modeling_ann_components_masked_scaled_dot_product_attention(
            2, 2, 2, 2, (double[]){0.625, 0.125, 0.5, 0.875}, (double[]){0.75, 0.25, 0.625, 0.125},
            (double[]){0.875, 0.375, 0.75, 0.25}, (double[]){-1.0, -4.0, -7.0, -3.0}, actual))
      return 1;
    for (size_t i = 0; i < 4; ++i)
      if (!(fabs(actual[i] - expected[i]) < 1e-10)) return 1;
  }
  {
    double actual[8];
    const double expected[] = {0.4793050287515224, 0.4409491618747463, 0.48343796598644795,
                               0.4402603390022587, 0.6895708435879743, 0.18957084358797424,
                               0.6912932689196607, 0.19129326891966064};
    if (!ntm_modeling_ann_components_multi_head_attention(
            2, 2, 2, 2, 2, (double[]){0.75, 0.25, 0.625, 0.125, 0.5, 0.875, 0.375, 0.75},
            (double[]){0.875, 0.375, 0.75, 0.25, 0.625, 0.125, 0.5, 0.875},
            (double[]){0.125, 0.5, 0.875, 0.375, 0.75, 0.25, 0.625, 0.125}, actual))
      return 1;
    for (size_t i = 0; i < 8; ++i)
      if (!(fabs(actual[i] - expected[i]) < 1e-10)) return 1;
  }
  {
    double actual[8];
    const double expected[] = {0.15700760535837743, 0.49466539910693713, 0.15769158004650088,
                               0.49455140332558317, 0.7444350848367475,  0.24443508483674753,
                               0.7447215390913907,  0.24472153909139074};
    if (!ntm_modeling_ann_components_masked_multi_head_attention(
            2, 2, 2, 2, 2, (double[]){0.75, 0.25, 0.625, 0.125, 0.5, 0.875, 0.375, 0.75},
            (double[]){0.875, 0.375, 0.75, 0.25, 0.625, 0.125, 0.5, 0.875},
            (double[]){0.125, 0.5, 0.875, 0.375, 0.75, 0.25, 0.625, 0.125},
            (double[]){-2.0, -5.0, -1.0, -4.0}, actual))
      return 1;
    for (size_t i = 0; i < 8; ++i)
      if (!(fabs(actual[i] - expected[i]) < 1e-10)) return 1;
  }

  // Two-position PU-NTM frame.
  {
    double actual[2];
    if (!accelerator_scaled_dot_product_attention_frame(
            2, 1, 1, 2, (double[]){1.0, -1.0}, (double[]){1.0, 0.0, 0.0, 1.0}, (double[]){0.5}, actual)) return 1;
    const double expected[] = {0.7310585786300049, 0.2689414213699951};
    for (int i = 0; i < 2; ++i)
      if (!(fabs(actual[i] - expected[i]) < 1e-10)) return 1;
  }

  // Two-position PU-NTM frame.
  {
    double actual[2];
    if (!accelerator_masked_multi_head_attention_frame(
            2, 1, 1, 2, (double[]){1.0, 0.5, -0.5, 1.0}, (double[]){1.0, -1.0}, (double[]){1.0, 0.0,
            0.0, 1.0}, (double[]){0.5}, (double[]){1.0, 1.0}, actual)) return 1;
    const double expected[] = {0.8655292893150024, -0.09658786794500734};
    for (int i = 0; i < 2; ++i)
      if (!(fabs(actual[i] - expected[i]) < 1e-10)) return 1;
  }

  // Two-position PU-NTM frame.
  {
    double actual[2];
    if (!accelerator_multi_head_attention_frame(
            2, 1, 1, 2, (double[]){1.0, 0.5, -0.5, 1.0}, (double[]){1.0, -1.0}, (double[]){1.0, 0.0,
            0.0, 1.0}, (double[]){0.5}, actual)) return 1;
    const double expected[] = {0.8655292893150024, -0.09658786794500734};
    for (int i = 0; i < 2; ++i)
      if (!(fabs(actual[i] - expected[i]) < 1e-10)) return 1;
  }

  // Two-position PU-NTM frame.
  {
    double actual[2];
    if (!accelerator_masked_scaled_dot_product_attention_frame(
            2, 1, 1, 2, (double[]){1.0, -1.0}, (double[]){1.0, 0.0, 0.0, 1.0}, (double[]){0.5},
            (double[]){1.0, 1.0}, actual)) return 1;
    const double expected[] = {0.7310585786300049, 0.2689414213699951};
    for (int i = 0; i < 2; ++i)
      if (!(fabs(actual[i] - expected[i]) < 1e-10)) return 1;
  }

  // Two-position PU-NTM frame with all positions masked.
  {
    double actual[2];
    if (!accelerator_masked_multi_head_attention_frame(
            2, 1, 1, 2, (double[]){1.0, 0.5, -0.5, 1.0}, (double[]){1.0, -1.0}, (double[]){1.0, 0.0,
            0.0, 1.0}, (double[]){0.75}, (double[]){0.0, 0.0}, actual)) return 1;
    const double expected[] = {0.0, 0.0};
    for (int i = 0; i < 2; ++i)
      if (!(fabs(actual[i] - expected[i]) < 1e-10)) return 1;
  }

  // Two-position PU-NTM frame with all positions masked.
  {
    double actual[2];
    if (!accelerator_masked_scaled_dot_product_attention_frame(
            2, 1, 1, 2, (double[]){1.0, -1.0}, (double[]){1.0, 0.0, 0.0, 1.0}, (double[]){0.75},
            (double[]){0.0, 0.0}, actual)) return 1;
    const double expected[] = {0.0, 0.0};
    for (int i = 0; i < 2; ++i)
      if (!(fabs(actual[i] - expected[i]) < 1e-10)) return 1;
  }
  return 0;
}
