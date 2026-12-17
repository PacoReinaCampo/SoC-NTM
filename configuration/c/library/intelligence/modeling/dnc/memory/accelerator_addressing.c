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

#include "accelerator_addressing.h"
#include <math.h>

// Combine content addressing with usage-based write allocation.
// keys[n], strength, memory[m,n], usage[m], allocation_gate, write_gate -> result[m].
bool ntm_modeling_dnc_memory_addressing(size_t n, size_t m, const double *keys, double strength,
                                       const double *memory, const double *usage, double allocation_gate,
                                       double write_gate, double *result) {
  if (n == 0 || m == 0 || !keys || !memory || !usage || !result) return false;
  for (size_t idx = 0; idx < m; ++idx) result[idx] = 0.0;
  double scores[m];
  double lookup[m];
  size_t order[m];
  double peak;
  double total;
  double prefix;
  double dot;
  double aa;
  double bb;
  size_t position;
  size_t slot;
  for (size_t i = 0; i < m; ++i) {
    dot = 0.0;
    aa = 0.0;
    bb = 0.0;
    for (size_t j = 0; j < n; ++j) {
      dot = dot + (keys[j] * memory[i * n + j]);
      aa = aa + (keys[j] * keys[j]);
      bb = bb + (memory[i * n + j] * memory[i * n + j]);
    }
    scores[i] = (strength * dot) / (sqrt((aa * bb)) + 1.0e-08);
  }
  peak = scores[0];
  for (size_t i = 0; i < m; ++i) {
    if (scores[i] > peak) {
      peak = scores[i];
    }
  }
  total = 0.0;
  for (size_t i = 0; i < m; ++i) {
    scores[i] = exp((scores[i] - peak));
    total = total + scores[i];
  }
  for (size_t i = 0; i < m; ++i) {
    lookup[i] = scores[i] / total;
  }
  for (size_t i = 0; i < m; ++i) {
    position = 0;
    for (size_t j = 0; j < m; ++j) {
      if ((usage[j] < usage[i] || (usage[j] == usage[i] && j < i))) {
        position = position + 1;
      }
    }
    order[position] = i;
  }
  prefix = 1.0;
  for (size_t i = 0; i < m; ++i) {
    slot = order[i];
    result[slot] = (1.0 - usage[slot]) * prefix;
    prefix = prefix * usage[slot];
  }
  for (size_t i = 0; i < m; ++i) {
    result[i] = write_gate * ((allocation_gate * result[i]) + ((1.0 - allocation_gate) * lookup[i]));
  }
  return true;
}
