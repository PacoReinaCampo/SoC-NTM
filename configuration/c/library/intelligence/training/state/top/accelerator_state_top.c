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

static void sample(const double *left, const double *right, size_t rows, const ntm_plant *s,
                   const ntm_input *in, const double *x, size_t step, double *out) {
  size_t t = in->samples == 1 ? 0 : step;
  for (size_t i = 0; i < rows; i++) {
    double v = 0;
    for (size_t j = 0; j < s->n; j++) v += left[i * s->n + j] * x[j];
    for (size_t j = 0; j < s->m; j++) v += right[i * s->m + j] * in->u[j * in->samples + t];
    out[i] = v;
  }
}
ntm_status accelerator_state_top(const ntm_plant *s, const ntm_input *in, double *x, double *y) {
  ntm_status rc = ntm_check(s);
  if (rc != ANN_OK) return rc;
  if (!in || !in->u || !in->initial_x || !x || !y || (in->samples != 1 && in->samples <= in->k) ||
      in->samples > SIZE_MAX / sizeof(double) / s->m)
    return ANN_DIMENSION;
  size_t n = s->n, m = s->m, p = s->p;
  for (size_t i = 0; i < m * in->samples; i++)
    if (!isfinite(in->u[i])) return ANN_NONFINITE;
  for (size_t i = 0; i < n; i++)
    if (!isfinite(in->initial_x[i])) return ANN_NONFINITE;
  double *a = malloc(n * n * sizeof(double)), *b = malloc(n * m * sizeof(double)),
         *c = malloc(p * n * sizeof(double)), *d = malloc(p * m * sizeof(double)),
         *next = malloc(n * sizeof(double));
  if (!a || !b || !c || !d || !next) {
    rc = ANN_MEMORY;
    goto done;
  }
  rc = accelerator_state_matrix_output(s, c);
  if (rc != ANN_OK) goto done;
  rc = accelerator_state_matrix_feedforward(s, d);
  if (rc != ANN_OK) goto done;
  ntm_correct(s, s->A, c, n, a);
  ntm_correct(s, s->B, d, m, b);
  for (size_t i = 0; i < n; i++) x[i] = in->initial_x[i];
  for (size_t t = 0; t < in->k; t++) {
    sample(a, b, n, s, in, x, t, next);
    for (size_t i = 0; i < n; i++) x[i] = next[i];
  }
  sample(c, d, p, s, in, x, in->k, y);
done:
  free(a);
  free(b);
  free(c);
  free(d);
  free(next);
  return rc;
}
