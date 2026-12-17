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
#include <cmath>
#include <stdexcept>
#include <utility>
namespace ntm {
namespace detail {
static void shape(const Matrix& a, size_t rows, size_t cols) {
  if (!rows || !cols || a.size() != rows) throw std::invalid_argument("Invalid row count");
  for (const auto& row : a) {
    if (row.size() != cols) throw std::invalid_argument("Invalid column count");
    for (double x : row)
      if (!std::isfinite(x)) throw std::invalid_argument("Nonfinite coefficient");
  }
}
void check(const Plant& s) {
  const auto n = s.A.size(), m = s.K.size(), p = s.D.size();
  shape(s.A, n, n);
  shape(s.B, n, m);
  shape(s.C, p, n);
  shape(s.D, p, m);
  shape(s.K, m, p);
}
Matrix solve(const Plant& s, const Matrix& rhs) {
  check(s);
  const auto p = s.D.size(), w = rhs.front().size();
  Matrix z(rhs), h(p, Vector(p));
  for (size_t i = 0; i < p; i++) {
    h[i][i] = 1;
    for (size_t j = 0; j < p; j++)
      for (size_t r = 0; r < s.K.size(); r++) h[i][j] += s.D[i][r] * s.K[r][j];
  }
  // Eliminate each column of I + D K with partial pivoting.
  for (size_t i = 0; i < p; i++) {
    size_t best = i;
    for (size_t j = i + 1; j < p; j++)
      if (std::abs(h[j][i]) > std::abs(h[best][i])) best = j;
    std::swap(h[i], h[best]);
    std::swap(z[i], z[best]);
    double div = h[i][i];
    if (div == 0) throw std::domain_error("Singular feedback loop");
    for (size_t j = i; j < p; j++) h[i][j] /= div;
    for (double& x : z[i]) x /= div;
    for (size_t r = 0; r < p; r++)
      if (r != i) {
        const double scale = h[r][i];
        for (size_t j = i; j < p; j++) h[r][j] -= scale * h[i][j];
        for (size_t j = 0; j < w; j++) z[r][j] -= scale * z[i][j];
      }
  }
  return z;
}
Matrix correct(const Plant& s, Matrix base, const Matrix& z) {
  for (size_t i = 0; i < base.size(); i++)
    for (size_t q = 0; q < z.size(); q++) {
      double bk = 0;
      for (size_t j = 0; j < s.K.size(); j++) bk += s.B[i][j] * s.K[j][q];
      for (size_t j = 0; j < base[i].size(); j++) base[i][j] -= bk * z[q][j];
    }
  return base;
}
}  // namespace detail
}  // namespace ntm
