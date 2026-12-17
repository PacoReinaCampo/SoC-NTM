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

// Compute base - B K Z without materializing an identity or an inverse.
void ntm_correct(const ntm_plant *s, const double *base, const double *z, size_t w, double *out) {
  for (size_t i = 0; i < s->n; i++) {
    for (size_t j = 0; j < w; j++) out[i * w + j] = base[i * w + j];
    for (size_t q = 0; q < s->p; q++) {
      double bk = 0;
      for (size_t r = 0; r < s->m; r++) bk += s->B[i * s->m + r] * s->K[r * s->p + q];
      for (size_t j = 0; j < w; j++) out[i * w + j] -= bk * z[q * w + j];
    }
  }
}
ntm_status accelerator_state_matrix_state(const ntm_plant *s, double *out) {
  ntm_status rc = ntm_check(s);
  if (rc != ANN_OK) return rc;
  if (!out) return ANN_DIMENSION;
  double *z = malloc(s->p * s->n * sizeof(double));
  if (!z) return ANN_MEMORY;
  rc = accelerator_state_matrix_output(s, z);
  if (rc == ANN_OK) ntm_correct(s, s->A, z, s->n, out);
  free(z);
  return rc;
}
