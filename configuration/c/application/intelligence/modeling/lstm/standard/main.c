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

#include "../../../../../library/intelligence/modeling/lstm/standard/accelerator_activation_gate_vector.h"
#include "../../../../../library/intelligence/modeling/lstm/standard/accelerator_forget_gate_vector.h"
#include "../../../../../library/intelligence/modeling/lstm/standard/accelerator_input_gate_vector.h"
#include "../../../../../library/intelligence/modeling/lstm/standard/accelerator_output_gate_vector.h"
#include "../../../../../library/intelligence/modeling/lstm/standard/accelerator_state_gate_vector.h"
#include "../../../../../library/intelligence/modeling/lstm/standard/accelerator_hidden_gate_vector.h"
#include "../../../../../library/intelligence/modeling/lstm/standard/accelerator_controller.h"
#include <math.h>

int main(void) {
  {
    double actual[2];
    const double expected[] = {0.9496423165987963, 0.7805884522440585};
    if (!ntm_modeling_lstm_standard_activation_gate_vector(
            2, 2, (double[]){0.375, 0.75, 0.25, 0.625}, (double[]){0.5, 0.875, 0.375, 0.75},
            (double[]){0.625, 0.125}, (double[]){0.75, 0.25}, (double[]){0.875, 0.375}, actual))
      return 1;
    for (size_t i = 0; i < 2; ++i)
      if (!(fabs(actual[i] - expected[i]) < 1e-10)) return 1;
  }
  {
    double actual[2];
    const double expected[] = {0.8615382094310357, 0.7401743620390163};
    if (!ntm_modeling_lstm_standard_forget_gate_vector(
            2, 2, (double[]){0.375, 0.75, 0.25, 0.625}, (double[]){0.5, 0.875, 0.375, 0.75},
            (double[]){0.625, 0.125}, (double[]){0.75, 0.25}, (double[]){0.875, 0.375}, actual))
      return 1;
    for (size_t i = 0; i < 2; ++i)
      if (!(fabs(actual[i] - expected[i]) < 1e-10)) return 1;
  }
  {
    double actual[2];
    const double expected[] = {0.8615382094310357, 0.7401743620390163};
    if (!ntm_modeling_lstm_standard_input_gate_vector(
            2, 2, (double[]){0.375, 0.75, 0.25, 0.625}, (double[]){0.5, 0.875, 0.375, 0.75},
            (double[]){0.625, 0.125}, (double[]){0.75, 0.25}, (double[]){0.875, 0.375}, actual))
      return 1;
    for (size_t i = 0; i < 2; ++i)
      if (!(fabs(actual[i] - expected[i]) < 1e-10)) return 1;
  }
  {
    double actual[2];
    const double expected[] = {0.8615382094310357, 0.7401743620390163};
    if (!ntm_modeling_lstm_standard_output_gate_vector(
            2, 2, (double[]){0.375, 0.75, 0.25, 0.625}, (double[]){0.5, 0.875, 0.375, 0.75},
            (double[]){0.625, 0.125}, (double[]){0.75, 0.25}, (double[]){0.875, 0.375}, actual))
      return 1;
    for (size_t i = 0; i < 2; ++i)
      if (!(fabs(actual[i] - expected[i]) < 1e-10)) return 1;
  }
  {
    double actual[2];
    const double expected[] = {0.359375, 0.640625};
    if (!ntm_modeling_lstm_standard_state_gate_vector(2, (double[]){0.25, 0.625}, (double[]){0.375, 0.75},
                                                     (double[]){0.5, 0.875}, (double[]){0.625, 0.125},
                                                     actual))
      return 1;
    for (size_t i = 0; i < 2; ++i)
      if (!(fabs(actual[i] - expected[i]) < 1e-10)) return 1;
  }
  {
    double actual[2];
    const double expected[] = {0.09184449840139092, 0.4159497917620367};
    if (!ntm_modeling_lstm_standard_hidden_gate_vector(2, (double[]){0.25, 0.625}, (double[]){0.375, 0.75},
                                                      actual))
      return 1;
    for (size_t i = 0; i < 2; ++i)
      if (!(fabs(actual[i] - expected[i]) < 1e-10)) return 1;
  }
  {
    double actual[2];
    const double expected[] = {0.6922681498165542, 0.5957021855465491};
    if (!ntm_modeling_lstm_standard_controller(2, 2,
                                              (double[]){0.375, 0.75, 0.25, 0.625, 0.125, 0.5, 0.875, 0.375,
                                                         0.75, 0.25, 0.625, 0.125, 0.5, 0.875, 0.375, 0.75},
                                              (double[]){0.5, 0.875, 0.375, 0.75, 0.25, 0.625, 0.125, 0.5,
                                                         0.875, 0.375, 0.75, 0.25, 0.625, 0.125, 0.5, 0.875},
                                              (double[]){0.625, 0.125, 0.5, 0.875, 0.375, 0.75, 0.25, 0.625},
                                              (double[]){0.75, 0.25}, (double[]){0.875, 0.375},
                                              (double[]){0.125, 0.5}, actual))
      return 1;
    for (size_t i = 0; i < 2; ++i)
      if (!(fabs(actual[i] - expected[i]) < 1e-10)) return 1;
  }
  return 0;
}
