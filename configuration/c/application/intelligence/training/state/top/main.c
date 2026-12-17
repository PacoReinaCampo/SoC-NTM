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
//              Discrete-time state-space model                                  //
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

#include "accelerator_state.h"
#include <assert.h>
#include <stdio.h>
int main(void) {
  double K[] = {1, -1}, A[] = {1, 2, 0, 1}, B[] = {1, 2, 3, 1}, C[] = {2, -1}, D[] = {2, 1}, z[4];
  ntm_plant s = {2, 2, 1, K, A, B, C, D};
  double u[] = {1, -2, 3, 2, 1, 0}, x0[] = {1, -1};
  ntm_input in = {u, x0, 3, 2};
  double y[2];
  assert(accelerator_state_top(&s, &in, z, y) == ANN_OK && z[0] == 9 && z[1] == -23 && y[0] == 23.5);
  in.k = 3;
  assert(accelerator_state_top(&s, &in, z, y) == ANN_DIMENSION);
  double one = 1, two = 2, three = 3, four = 4, zero = 0;
  ntm_plant scalar = {1, 1, 1, &one, &two, &three, &four, &one};
  ntm_input held = {&two, &zero, 1, 2};
  assert(accelerator_state_top(&scalar, &held, z, y) == ANN_OK && z[0] == -9 && y[0] == -17);
  scalar.K = &zero;
  assert(accelerator_state_top(&scalar, &held, z, y) == ANN_OK && z[0] == 18 && y[0] == 74);
  ntm_plant pivot = {1, 1, 2, (double[]){1, 1}, &one, &two, (double[]){1, 3}, (double[]){-1, 1}};
  ntm_input sequence = {(double[]){1, 2, 3}, &two, 3, 2};
  assert(accelerator_state_top(&pivot, &sequence, z, y) == ANN_OK && z[0] == 88 && y[0] == 437 &&
         y[1] == -85);
  puts("PASS state top");
  return 0;
}
