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

#include "accelerator_state.hpp"
#include <cassert>
#include <stdexcept>
#include <iostream>
using namespace ntm;
int main() {
  ntm::Plant s = {{{1}, {-1}}, {{1, 2}, {0, 1}}, {{1, 2}, {3, 1}}, {{2, -1}}, {{2, 1}}};
  ntm::Input in = {{{1, -2, 3}, {2, 1, 0}}, {1, -1}, 2};
  auto result = accelerator_state_top(s, in);
  assert((result.x == Vector{9, -23} && result.y == Vector{23.5}));
  in.k = 0;
  assert(accelerator_state_top(s, in).y[0] == 3.5);
  Plant scalar = {{{1}}, {{2}}, {{3}}, {{4}}, {{1}}};
  Input held = {{{2}}, {0}, 2};
  result = accelerator_state_top(scalar, held);
  assert(result.x[0] == -9 && result.y[0] == -17);
  scalar.K[0][0] = 0;
  result = accelerator_state_top(scalar, held);
  assert(result.x[0] == 18 && result.y[0] == 74);
  result = accelerator_state_top({{{1, 1}}, {{1}}, {{2}}, {{1}, {3}}, {{-1}, {1}}},
                                 {{{1, 2, 3}}, {2}, 2});
  assert((result.x[0] == 88 && result.y == Vector{437, -85}));
  std::cout << "PASS state top\n";
}
