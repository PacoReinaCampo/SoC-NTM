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

#include "accelerator_top.h"
#include <math.h>

// Read external memory and project controller output.
// keys[h,n], memory[m,n], projection[p,h,n], direct[p,d], hidden[d] -> result[p].
bool ntm_modeling_ntm_top_top(size_t h, size_t n, size_t m, size_t p, size_t d, const double *keys,
                             const double *memory, const double *projection, const double *direct,
                             const double *hidden, double *result) {
  if (h == 0 || n == 0 || m == 0 || p == 0 || d == 0 || !keys || !memory || !projection || !direct ||
      !hidden || !result)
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
  return true;
}

// PU-NTM frame. Use flat row-major arrays and extents from 1 to 4.
// Pass X, Y, N, W, L, R sizes and the W, K, U, V, D, B, X, P, Q input streams.
// Return Y after the two updates of model_top. Each call starts from reset.
// weights[neurons * inputs], keys[heads * neurons * width], recurrent[neurons * neurons],
// projection[neurons * 2 * width], decoder[heads * neurons * (slots + width + 3)],
// bias[neurons], data[inputs], readout[heads * outputs * width], direct[outputs * neurons] ->
// result[outputs].
bool accelerator_top_frame(size_t inputs, size_t outputs, size_t slots, size_t width,
    size_t neurons, size_t heads, const double *weights, const double *keys,
    const double *recurrent, const double *projection, const double *decoder, const double *bias,
    const double *data, const double *readout, const double *direct, double *result) {
  if (inputs > 4 || inputs == 0 || outputs > 4 || outputs == 0 || slots > 4 || slots == 0 ||
      width > 4 || width == 0 || neurons > 4 || neurons == 0 || heads > 4 || heads == 0 || !weights ||
      !keys || !recurrent || !projection || !decoder || !bias || !data || !readout || !direct ||
      !result)
    return false;
  double hidden[neurons];
  double following[neurons];
  double xi[2 * width];
  double rho[heads * (slots + width + 3)];
  double memory[slots * width];
  double reads[heads * width];
  double attention[heads * slots];
  // SIZE_T_IN = 3. Reset is followed by two controller steps on the same input.
  for (size_t l = 0; l < neurons; ++l) {
    hidden[l] = 0.0;
  }
  for (size_t j = 0; j < slots * width; ++j) {
    memory[j] = 0.0;
  }
  for (size_t j = 0; j < heads * slots; ++j) {
    attention[j] = 0.0;
  }
  for (size_t step = 0; step < 2; ++step) {
    // XI packs the add vector followed by the erase vector. RHO is head-major.
    for (size_t s = 0; s < 2 * width; ++s) {
      double xiSum = 0.0;
      for (size_t l = 0; l < neurons; ++l) {
        xiSum = xiSum + projection[l * 2 * width + s] * hidden[l];
      }
      xi[s] = xiSum;
    }
    for (size_t i = 0; i < heads; ++i) {
      for (size_t t = 0; t < slots + width + 3; ++t) {
        double rhoSum = 0.0;
        for (size_t l = 0; l < neurons; ++l) {
          rhoSum = rhoSum + decoder[(i * neurons + l) * (slots + width + 3) + t] * hidden[l];
        }
        rho[i * (slots + width + 3) + t] = rhoSum;
      }
    }
    // All heads use the previous weights. Apply every erase term before adding.
    for (size_t j = 0; j < slots; ++j) {
      for (size_t k = 0; k < width; ++k) {
        double mask = 1.0;
        double addition = 0.0;
        for (size_t i = 0; i < heads; ++i) {
          mask = mask - attention[i * slots + j] * xi[width + k];
          addition = addition + attention[i * slots + j] * xi[k];
        }
        memory[j * width + k] = memory[j * width + k] * mask + addition;
      }
    }
    for (size_t i = 0; i < heads; ++i) {
      for (size_t k = 0; k < width; ++k) {
        double readSum = 0.0;
        for (size_t j = 0; j < slots; ++j) {
          readSum = readSum + attention[i * slots + j] * memory[j * width + k];
        }
        reads[i * width + k] = readSum;
      }
    }
    // Only the first address is consumed. At reset RHO is zero, so gamma is zero
    // and the normalized weights are uniform regardless of the initial memory.
    if (step == 0) {
      for (size_t j = 0; j < heads * slots; ++j) {
        attention[j] = 1.0 / slots;
      }
    }
    // Compute every row from the same previous hidden vector.
    for (size_t l = 0; l < neurons; ++l) {
      double activation = bias[l];
      for (size_t x = 0; x < inputs; ++x) {
        activation = activation + weights[l * inputs + x] * data[x];
      }
      for (size_t i = 0; i < heads; ++i) {
        for (size_t k = 0; k < width; ++k) {
          activation = activation + keys[(i * neurons + l) * width + k] * reads[i * width + k];
        }
        for (size_t t = 0; t < slots + width + 3; ++t) {
          activation = activation + decoder[(i * neurons + l) * (slots + width + 3) + t] * rho[i * (slots + width + 3) + t];
        }
      }
      for (size_t s = 0; s < 2 * width; ++s) {
        activation = activation + projection[l * 2 * width + s] * xi[s];
      }
      for (size_t t = 0; t < neurons; ++t) {
        activation = activation + recurrent[l * neurons + t] * hidden[t];
      }
      double decay = exp(-fabs(activation));
      following[l] = 1.0 / (1.0 + decay);
      if (activation < 0.0) {
        following[l] = decay / (1.0 + decay);
      }
    }
    for (size_t l = 0; l < neurons; ++l) {
      hidden[l] = following[l];
    }
  }
  // P has axes R,Y,W. Q has axes Y,L.
  for (size_t y = 0; y < outputs; ++y) {
    double projected = 0.0;
    for (size_t l = 0; l < neurons; ++l) {
      projected = projected + direct[y * neurons + l] * hidden[l];
    }
    for (size_t i = 0; i < heads; ++i) {
      for (size_t k = 0; k < width; ++k) {
        projected = projected + readout[(i * outputs + y) * width + k] * reads[i * width + k];
      }
    }
    result[y] = projected;
  }
  return true;
}
