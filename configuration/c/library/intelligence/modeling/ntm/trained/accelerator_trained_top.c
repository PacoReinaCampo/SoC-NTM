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
//              Numerical accelerator model                                      //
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

#include "accelerator_trained_top.h"
#include <math.h>

// Read external memory and project controller output with learned bias.
// keys[h,n], memory[m,n], projection[p,h,n], direct[p,d], hidden[d], bias[p] -> result[p].
bool ntm_modeling_ntm_trained_trained_top(size_t h, size_t n, size_t m, size_t p, size_t d, const double *keys,
                                         const double *memory, const double *projection, const double *direct,
                                         const double *hidden, const double *bias, double *result) {
  if (h == 0 || n == 0 || m == 0 || p == 0 || d == 0 || !keys || !memory || !projection || !direct ||
      !hidden || !bias || !result)
    return false;
  for (size_t idx = 0; idx < p; ++idx) result[idx] = 0.0;
  double reads[h * n];
  double scores[m];
  double peak;
  double total;
  double dot;
  for (size_t i = 0; i < h; ++i) {
    for (size_t j = 0; j < m; ++j) {
      dot = 0.0;
      for (size_t k = 0; k < n; ++k) {
        dot = dot + (keys[i * n + k] * memory[j * n + k]);
      }
      scores[j] = dot / sqrt((double)n);
    }
    peak = scores[0];
    for (size_t j = 0; j < m; ++j) {
      if (scores[j] > peak) {
        peak = scores[j];
      }
    }
    total = 0.0;
    for (size_t j = 0; j < m; ++j) {
      scores[j] = exp((scores[j] - peak));
      total = total + scores[j];
    }
    for (size_t j = 0; j < m; ++j) {
      for (size_t k = 0; k < n; ++k) {
        reads[i * n + k] = reads[i * n + k] + ((scores[j] / total) * memory[j * n + k]);
      }
    }
  }
  for (size_t i = 0; i < p; ++i) {
    for (size_t j = 0; j < h; ++j) {
      for (size_t k = 0; k < n; ++k) {
        result[i] = result[i] + (projection[(i * h + j) * n + k] * reads[j * n + k]);
      }
    }
    for (size_t j = 0; j < d; ++j) {
      result[i] = result[i] + (direct[i * d + j] * hidden[j]);
    }
  }
  for (size_t i = 0; i < p; ++i) {
    result[i] = result[i] + bias[i];
  }
  return true;
}
