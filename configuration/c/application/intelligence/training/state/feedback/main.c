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
  assert(accelerator_state_matrix_state(&s, z) == ANN_OK && z[0] == 2 && z[1] == 1.5 && z[2] == -2 &&
         z[3] == 2);
  assert(accelerator_state_matrix_input(&s, z) == ANN_OK && z[0] == 2 && z[1] == 2.5 && z[2] == 1 &&
         z[3] == 0);
  assert(accelerator_state_matrix_output(&s, z) == ANN_OK && z[0] == 1 && z[1] == -0.5);
  assert(accelerator_state_matrix_feedforward(&s, z) == ANN_OK && z[0] == 1 && z[1] == 0.5);
  K[0] = 0;
  assert(accelerator_state_matrix_feedforward(&s, z) == ANN_SINGULAR);
  puts("PASS state feedback");
  return 0;
}
