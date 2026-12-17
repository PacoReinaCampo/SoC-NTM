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

#include "../../../../../library/intelligence/modeling/ntm/top/accelerator_interface_vector.h"
#include "../../../../../library/intelligence/modeling/ntm/top/accelerator_interface_matrix.h"
#include "../../../../../library/intelligence/modeling/ntm/top/accelerator_output_vector.h"
#include "../../../../../library/intelligence/modeling/ntm/top/accelerator_interface_top.h"
#include "../../../../../library/intelligence/modeling/ntm/top/accelerator_top.h"
#include <math.h>

int main(void) {
  {
    double actual[2];
    const double expected[] = {0.84375, 0.671875};
    if (!ntm_modeling_ntm_top_interface_vector(2, 2, (double[]){0.375, 0.75, 0.25, 0.625},
                                              (double[]){0.5, 0.875}, actual))
      return 1;
    for (size_t i = 0; i < 2; ++i)
      if (!(fabs(actual[i] - expected[i]) < 1e-10)) return 1;
  }
  {
    double actual[4];
    const double expected[] = {0.421875, 0.328125, 0.234375, 0.140625};
    if (!ntm_modeling_ntm_top_interface_matrix(2, 2, 2,
                                              (double[]){0.5, 0.875, 0.375, 0.75, 0.25, 0.625, 0.125, 0.5},
                                              (double[]){0.625, 0.125}, actual))
      return 1;
    for (size_t i = 0; i < 4; ++i)
      if (!(fabs(actual[i] - expected[i]) < 1e-10)) return 1;
  }
  {
    double actual[2];
    const double expected[] = {1.21875, 0.921875};
    if (!ntm_modeling_ntm_top_output_vector(
            2, 2, 2, 2, (double[]){0.625, 0.125, 0.5, 0.875, 0.375, 0.75, 0.25, 0.625},
            (double[]){0.75, 0.25, 0.625, 0.125}, (double[]){0.875, 0.375, 0.75, 0.25},
            (double[]){0.125, 0.5}, actual))
      return 1;
    for (size_t i = 0; i < 2; ++i)
      if (!(fabs(actual[i] - expected[i]) < 1e-10)) return 1;
  }
  {
    double actual[4];
    const double expected[] = {0.5495692405381538, 0.5775845567710773, 0.551230753215612, 0.5676154807063281};
    if (!ntm_modeling_ntm_top_interface_top(2, 2, 2, (double[]){0.5, 0.875, 0.375, 0.75},
                                           (double[]){0.625, 0.125, 0.5, 0.875}, actual))
      return 1;
    for (size_t i = 0; i < 4; ++i)
      if (!(fabs(actual[i] - expected[i]) < 1e-10)) return 1;
  }
  {
    double actual[2];
    const double expected[] = {1.6527512663613795, 1.6605634716932394};
    if (!ntm_modeling_ntm_top_top(2, 2, 2, 2, 2, (double[]){0.75, 0.25, 0.625, 0.125},
                                 (double[]){0.875, 0.375, 0.75, 0.25},
                                 (double[]){0.125, 0.5, 0.875, 0.375, 0.75, 0.25, 0.625, 0.125},
                                 (double[]){0.25, 0.625, 0.125, 0.5}, (double[]){0.375, 0.75}, actual))
      return 1;
    for (size_t i = 0; i < 2; ++i)
      if (!(fabs(actual[i] - expected[i]) < 1e-10)) return 1;
  }

  // PU-NTM reset case.
  {
    double actual[1];
    if (!accelerator_top_frame(
            1, 1, 1, 1, 1, 1, (double[]){0.0}, (double[]){0.0}, (double[]){0.0}, (double[]){1.0,
            1.0}, (double[]){0.0, 0.0, 0.0, 0.0, 0.0}, (double[]){0.0}, (double[]){0.0},
            (double[]){1.0}, (double[]){0.0}, actual)) return 1;
    const double expected[] = {0.5};
    for (int i = 0; i < 1; ++i)
      if (!(fabs(actual[i] - expected[i]) < 1e-10)) return 1;
  }

  // PU-NTM asymmetric multi-head case.
  {
    double actual[1];
    if (!accelerator_top_frame(
            2, 1, 2, 1, 2, 2, (double[]){0.25, 0.375, -0.125, 0.5}, (double[]){-0.25, -0.25, -0.5,
            0.25}, (double[]){-0.375, 0.125, 0.25, 0.25}, (double[]){0.25, 0.5, -0.375,
            -0.125}, (double[]){-0.25, -0.125, -0.125, 0.0, 0.125, 0.0, -0.375, -0.125,
            0.0, -0.5, 0.375, 0.0, 0.5, 0.5, -0.125, -0.25, 0.25, 0.25, -0.25, 0.125, 0.0,
            -0.125, -0.125, -0.125}, (double[]){-0.25, -0.25}, (double[]){0.125, -0.25},
            (double[]){0.125, 0.375}, (double[]){0.125, 0.0}, actual)) return 1;
    const double expected[] = {0.04124624017575229};
    for (int i = 0; i < 1; ++i)
      if (!(fabs(actual[i] - expected[i]) < 1e-10)) return 1;
  }
  return 0;
}
