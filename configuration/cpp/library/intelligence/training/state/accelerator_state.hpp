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

#ifndef PU_NTM_STATE_HPP
#define PU_NTM_STATE_HPP
#include <cstddef>
#include <vector>

namespace ntm {
using Vector = std::vector<double>;
using Matrix = std::vector<Vector>;
// K[m,p], A[n,n], B[n,m], C[p,n], D[p,m].
struct Plant {
  Matrix K, A, B, C, D;
};
struct Sample {
  Vector x, y;
};
struct Input {
  Matrix u;
  Vector initial_x;
  std::size_t k;
};

Matrix accelerator_state_matrix_feedforward(const Plant&);
Matrix accelerator_state_matrix_input(const Plant&);
Matrix accelerator_state_matrix_output(const Plant&);
Matrix accelerator_state_matrix_state(const Plant&);
Vector accelerator_state_vector_state(const Plant&, const Input&);
Vector accelerator_state_vector_output(const Plant&, const Input&);
Sample accelerator_state_top(const Plant&, const Input&);

namespace detail {
void check(const Plant&);
Matrix solve(const Plant&, const Matrix&);
Matrix correct(const Plant&, Matrix, const Matrix&);
}  // namespace detail
}  // namespace ntm
#endif
