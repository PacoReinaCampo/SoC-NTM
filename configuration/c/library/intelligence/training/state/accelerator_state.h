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

#ifndef PU_NTM_STATE_H
#define PU_NTM_STATE_H
#include <stddef.h>

#ifdef __cplusplus
extern "C" {
#endif

// Row-major arrays. A[n,n], B[n,m], C[p,n], D[p,m], K[m,p].
// Inputs and caller-owned output buffers must be disjoint.
typedef struct {
  size_t n, m, p;
  const double *K, *A, *B, *C, *D;
} ntm_plant;
typedef enum { ANN_OK, ANN_DIMENSION, ANN_SINGULAR, ANN_MEMORY, ANN_NONFINITE } ntm_status;

ntm_status accelerator_state_matrix_feedforward(const ntm_plant *s, double *dy);
ntm_status accelerator_state_matrix_input(const ntm_plant *s, double *bx);
ntm_status accelerator_state_matrix_output(const ntm_plant *s, double *cy);
ntm_status accelerator_state_matrix_state(const ntm_plant *s, double *ax);

// U[m,samples] has either one held column or columns 0 through k.
typedef struct {
  const double *u, *initial_x;
  size_t samples, k;
} ntm_input;
ntm_status accelerator_state_vector_state(const ntm_plant *s, const ntm_input *in, double *x);
ntm_status accelerator_state_vector_output(const ntm_plant *s, const ntm_input *in, double *y);
ntm_status accelerator_state_top(const ntm_plant *s, const ntm_input *in, double *x, double *y);

// Internal kernels shared by the seven blocks.
ntm_status ntm_solve(const ntm_plant *s, const double *rhs, size_t width, double *z);
void ntm_correct(const ntm_plant *s, const double *base, const double *z, size_t width, double *out);
ntm_status ntm_check(const ntm_plant *s);
#ifdef __cplusplus
}
#endif
#endif
