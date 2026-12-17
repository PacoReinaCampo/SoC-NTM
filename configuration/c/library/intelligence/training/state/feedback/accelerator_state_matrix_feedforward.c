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

#include "../accelerator_state.h"
#include <math.h>
#include <stdlib.h>
#include <stdint.h>

static int finite_array(const double *v, size_t len) {
  for (size_t i = 0; i < len; i++)
    if (!isfinite(v[i])) return 0;
  return 1;
}

ntm_status ntm_check(const ntm_plant *s) {
  if (!s || !s->A || !s->B || !s->C || !s->D || !s->K || !s->n || !s->m || !s->p)
    return ANN_DIMENSION;
  size_t n = s->n, m = s->m, p = s->p, limit = SIZE_MAX / sizeof(double);
  if (n > limit / n || p > limit / p || n > limit / m || p > limit / m || n > limit / p)
    return ANN_DIMENSION;
  if (!finite_array(s->A, n * n) || !finite_array(s->B, n * m) || !finite_array(s->C, p * n) ||
      !finite_array(s->D, p * m) || !finite_array(s->K, m * p))
    return ANN_NONFINITE;
  return ANN_OK;
}

ntm_status ntm_solve(const ntm_plant *s, const double *rhs, size_t width, double *z) {
  ntm_status status = ntm_check(s);
  if (status != ANN_OK) return status;
  if (!z || !rhs || !width || width > SIZE_MAX / sizeof(double) / s->p) return ANN_DIMENSION;
  size_t p = s->p, m = s->m;
  double *h = malloc(p * p * sizeof(double));
  if (!h) return ANN_MEMORY;
  for (size_t i = 0; i < p; i++)
    for (size_t j = 0; j < p; j++) {
      double value = i == j ? 1.0 : 0.0;
      for (size_t r = 0; r < m; r++) value += s->D[i * m + r] * s->K[r * p + j];
      h[i * p + j] = value;
    }
  for (size_t j = 0; j < p * width; j++) z[j] = rhs[j];
  // Partial pivoting on I + D K, with all right-hand sides in lockstep.
  for (size_t i = 0; i < p; i++) {
    size_t pivot = i;
    for (size_t r = i + 1; r < p; r++)
      if (fabs(h[r * p + i]) > fabs(h[pivot * p + i])) pivot = r;
    double div = h[pivot * p + i];
    if (div == 0) {
      free(h);
      return ANN_SINGULAR;
    }
    for (size_t j = i; j < p; j++) {
      double t = h[i * p + j];
      h[i * p + j] = h[pivot * p + j];
      h[pivot * p + j] = t;
      h[i * p + j] /= div;
    }
    for (size_t j = 0; j < width; j++) {
      double t = z[i * width + j];
      z[i * width + j] = z[pivot * width + j];
      z[pivot * width + j] = t;
      z[i * width + j] /= div;
    }
    for (size_t r = 0; r < p; r++)
      if (r != i) {
        double scale = h[r * p + i];
        for (size_t j = i; j < p; j++) h[r * p + j] -= scale * h[i * p + j];
        for (size_t j = 0; j < width; j++) z[r * width + j] -= scale * z[i * width + j];
      }
  }
  free(h);
  return finite_array(z, p * width) ? ANN_OK : ANN_NONFINITE;
}

ntm_status accelerator_state_matrix_feedforward(const ntm_plant *s, double *dy) {
  return s ? ntm_solve(s, s->D, s->m, dy) : ANN_DIMENSION;
}
