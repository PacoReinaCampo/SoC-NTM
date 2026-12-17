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

#include "../../../../../library/intelligence/modeling/ann/inputs/accelerator_keys_vector.h"
#include "../../../../../library/intelligence/modeling/ann/inputs/accelerator_queries_vector.h"
#include "../../../../../library/intelligence/modeling/ann/inputs/accelerator_values_vector.h"
#include "../../../../../library/intelligence/modeling/ann/inputs/accelerator_inputs_vector.h"
#include <math.h>

int main(void) {
  {
    double actual[4];
    const double expected[] = {0.359375, 0.640625, 0.578125, 1.09375};
    if (!ntm_modeling_ann_inputs_keys_vector(2, 2, 2, (double[]){0.5, 0.875, 0.375, 0.75},
                                            (double[]){0.625, 0.125, 0.5, 0.875}, actual))
      return 1;
    for (size_t i = 0; i < 4; ++i)
      if (!(fabs(actual[i] - expected[i]) < 1e-10)) return 1;
  }
  {
    double actual[4];
    const double expected[] = {0.359375, 0.640625, 0.578125, 1.09375};
    if (!ntm_modeling_ann_inputs_queries_vector(2, 2, 2, (double[]){0.5, 0.875, 0.375, 0.75},
                                               (double[]){0.625, 0.125, 0.5, 0.875}, actual))
      return 1;
    for (size_t i = 0; i < 4; ++i)
      if (!(fabs(actual[i] - expected[i]) < 1e-10)) return 1;
  }
  {
    double actual[4];
    const double expected[] = {0.359375, 0.640625, 0.578125, 1.09375};
    if (!ntm_modeling_ann_inputs_values_vector(2, 2, 2, (double[]){0.5, 0.875, 0.375, 0.75},
                                              (double[]){0.625, 0.125, 0.5, 0.875}, actual))
      return 1;
    for (size_t i = 0; i < 4; ++i)
      if (!(fabs(actual[i] - expected[i]) < 1e-10)) return 1;
  }
  {
    double actual[4];
    const double expected[] = {1.109375, 0.890625, 1.328125, 1.34375};
    if (!ntm_modeling_ann_inputs_inputs_vector(2, 2, 2, (double[]){0.5, 0.875, 0.375, 0.75},
                                              (double[]){0.625, 0.125, 0.5, 0.875}, (double[]){0.75, 0.25},
                                              actual))
      return 1;
    for (size_t i = 0; i < 4; ++i)
      if (!(fabs(actual[i] - expected[i]) < 1e-10)) return 1;
  }

  // Two-position PU-NTM frame.
  {
    double actual[2];
    if (!accelerator_values_vector_frame(
            2, 2, (double[]){0.5, 0.0, 0.0, 0.25}, (double[]){1.0, -1.0}, actual)) return 1;
    const double expected[] = {0.5, -0.25};
    for (int i = 0; i < 2; ++i)
      if (!(fabs(actual[i] - expected[i]) < 1e-10)) return 1;
  }

  // Two-position PU-NTM frame.
  {
    double actual[2];
    if (!accelerator_queries_vector_frame(
            2, (double[]){0.0, 1.0, 1.0, 0.0}, (double[]){0.25, -0.5}, actual)) return 1;
    const double expected[] = {-0.5, 0.25};
    for (int i = 0; i < 2; ++i)
      if (!(fabs(actual[i] - expected[i]) < 1e-10)) return 1;
  }

  // Two-position PU-NTM frame.
  {
    double actual[2];
    if (!accelerator_inputs_vector_frame(
            2, 2, (double[]){1.0, 0.5, -0.5, 1.0}, (double[]){1.0, 1.0}, (double[]){0.5, -0.25}, actual)) return 1;
    const double expected[] = {1.375, 0.5};
    for (int i = 0; i < 2; ++i)
      if (!(fabs(actual[i] - expected[i]) < 1e-10)) return 1;
  }

  // Two-position PU-NTM frame.
  {
    double actual[2];
    if (!accelerator_keys_vector_frame(
            2, 2, (double[]){1.0, 0.5, -0.5, 1.0}, (double[]){0.5, -0.25}, actual)) return 1;
    const double expected[] = {0.375, -0.5};
    for (int i = 0; i < 2; ++i)
      if (!(fabs(actual[i] - expected[i]) < 1e-10)) return 1;
  }
  return 0;
}
