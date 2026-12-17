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

#include "../accelerator_state.hpp"
#include <cmath>
#include <stdexcept>
namespace ntm {
Sample accelerator_state_top(const Plant& s, const Input& in) {
  detail::check(s);
  const size_t n = s.A.size(), m = s.K.size();
  if (in.u.size() != m || in.initial_x.size() != n)
    throw std::invalid_argument("Invalid input dimensions");
  const size_t count = in.u.front().size();
  if (count != 1 && count <= in.k) throw std::invalid_argument("Missing u(k)");
  for (const auto& row : in.u) {
    if (row.size() != count) throw std::invalid_argument("Ragged input");
    for (double v : row)
      if (!std::isfinite(v)) throw std::invalid_argument("Invalid input sample");
  }
  Vector x = in.initial_x;
  for (double v : x)
    if (!std::isfinite(v)) throw std::invalid_argument("Invalid initial state");
  const auto c = accelerator_state_matrix_output(s), d = accelerator_state_matrix_feedforward(s);
  const auto a = detail::correct(s, s.A, c), b = detail::correct(s, s.B, d);
  auto apply = [&](const Matrix& l, const Matrix& r, size_t step) {
    Vector out(l.size());
    for (size_t i = 0; i < out.size(); i++) {
      for (size_t j = 0; j < n; j++) out[i] += l[i][j] * x[j];
      for (size_t j = 0; j < m; j++) out[i] += r[i][j] * in.u[j][count == 1 ? 0 : step];
    }
    return out;
  };
  for (size_t j = 0; j < in.k; j++) x = apply(a, b, j);
  return {x, apply(c, d, in.k)};
}
}  // namespace ntm
