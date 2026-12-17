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

#include "../accelerator_controller.hpp"
#include <cmath>
#include <stdexcept>

// Read external memory and project controller output.
// keys[h,n], memory[m,n], projection[p,h,n], direct[p,d], hidden[d] -> result[p].
std::vector<double> ntm_modeling_ntm_top_top(std::size_t h, std::size_t n, std::size_t m, std::size_t p,
                                            std::size_t d, const std::vector<double>& keys,
                                            const std::vector<double>& memory,
                                            const std::vector<double>& projection,
                                            const std::vector<double>& direct,
                                            const std::vector<double>& hidden) {
  if (h == 0 || n == 0 || m == 0 || p == 0 || d == 0 || keys.size() != h * n || memory.size() != m * n ||
      projection.size() != p * h * n || direct.size() != p * d || hidden.size() != d)
    throw std::invalid_argument("Invalid top dimensions");
  std::vector<double> reads(h * n);
  std::vector<double> scores(m);
  std::vector<double> result(p);
  double peak;
  double total;
  double dot;
  for (size_t i = 0; i < h; ++i) {
    for (size_t j = 0; j < m; ++j) {
      dot = 0.0;
      for (size_t k = 0; k < n; ++k) {
        dot = dot + (keys[i * n + k] * memory[j * n + k]);
      }
      scores[j] = dot / std::sqrt((double)n);
    }
    peak = scores[0];
    for (size_t j = 0; j < m; ++j) {
      if (scores[j] > peak) {
        peak = scores[j];
      }
    }
    total = 0.0;
    for (size_t j = 0; j < m; ++j) {
      scores[j] = std::exp((scores[j] - peak));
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
  return result;
}

// PU-NTM frame. Use flat row-major arrays and extents from 1 to 4.
// Pass X, Y, N, W, L, R sizes and the W, K, U, V, D, B, X, P, Q input streams.
// Return Y after the two updates of model_top. Each call starts from reset.
// weights[neurons * inputs], keys[heads * neurons * width], recurrent[neurons * neurons],
// projection[neurons * 2 * width], decoder[heads * neurons * (slots + width + 3)],
// bias[neurons], data[inputs], readout[heads * outputs * width], direct[outputs * neurons] ->
// result[outputs].
std::vector<double> accelerator_top_frame(std::size_t inputs, std::size_t outputs,
    std::size_t slots, std::size_t width, std::size_t neurons, std::size_t heads,
    const std::vector<double>& weights, const std::vector<double>& keys,
    const std::vector<double>& recurrent, const std::vector<double>& projection,
    const std::vector<double>& decoder, const std::vector<double>& bias,
    const std::vector<double>& data, const std::vector<double>& readout,
    const std::vector<double>& direct) {
  if (inputs > 4 || inputs == 0 || outputs > 4 || outputs == 0 || slots > 4 || slots == 0 ||
      width > 4 || width == 0 || neurons > 4 || neurons == 0 || heads > 4 || heads == 0 ||
      weights.size() != neurons * inputs || keys.size() != heads * neurons * width ||
      recurrent.size() != neurons * neurons || projection.size() != neurons * 2 * width ||
      decoder.size() != heads * neurons * (slots + width + 3) || bias.size() != neurons ||
      data.size() != inputs || readout.size() != heads * outputs * width ||
      direct.size() != outputs * neurons)
    throw std::invalid_argument("Invalid frame dimensions");
  std::vector<double> hidden(neurons);
  std::vector<double> following(neurons);
  std::vector<double> xi(2 * width);
  std::vector<double> rho(heads * (slots + width + 3));
  std::vector<double> memory(slots * width);
  std::vector<double> reads(heads * width);
  std::vector<double> attention(heads * slots);
  std::vector<double> result(outputs);
  // SIZE_T_IN = 3. Reset is followed by two controller steps on the same input.
  for (std::size_t l = 0; l < neurons; ++l) {
    hidden[l] = 0.0;
  }
  for (std::size_t j = 0; j < slots * width; ++j) {
    memory[j] = 0.0;
  }
  for (std::size_t j = 0; j < heads * slots; ++j) {
    attention[j] = 0.0;
  }
  for (std::size_t step = 0; step < 2; ++step) {
    // XI packs the add vector followed by the erase vector. RHO is head-major.
    for (std::size_t s = 0; s < 2 * width; ++s) {
      double xiSum = 0.0;
      for (std::size_t l = 0; l < neurons; ++l) {
        xiSum = xiSum + projection[l * 2 * width + s] * hidden[l];
      }
      xi[s] = xiSum;
    }
    for (std::size_t i = 0; i < heads; ++i) {
      for (std::size_t t = 0; t < slots + width + 3; ++t) {
        double rhoSum = 0.0;
        for (std::size_t l = 0; l < neurons; ++l) {
          rhoSum = rhoSum + decoder[(i * neurons + l) * (slots + width + 3) + t] * hidden[l];
        }
        rho[i * (slots + width + 3) + t] = rhoSum;
      }
    }
    // All heads use the previous weights. Apply every erase term before adding.
    for (std::size_t j = 0; j < slots; ++j) {
      for (std::size_t k = 0; k < width; ++k) {
        double mask = 1.0;
        double addition = 0.0;
        for (std::size_t i = 0; i < heads; ++i) {
          mask = mask - attention[i * slots + j] * xi[width + k];
          addition = addition + attention[i * slots + j] * xi[k];
        }
        memory[j * width + k] = memory[j * width + k] * mask + addition;
      }
    }
    for (std::size_t i = 0; i < heads; ++i) {
      for (std::size_t k = 0; k < width; ++k) {
        double readSum = 0.0;
        for (std::size_t j = 0; j < slots; ++j) {
          readSum = readSum + attention[i * slots + j] * memory[j * width + k];
        }
        reads[i * width + k] = readSum;
      }
    }
    // Only the first address is consumed. At reset RHO is zero, so gamma is zero
    // and the normalized weights are uniform regardless of the initial memory.
    if (step == 0) {
      for (std::size_t j = 0; j < heads * slots; ++j) {
        attention[j] = 1.0 / slots;
      }
    }
    // Compute every row from the same previous hidden vector.
    for (std::size_t l = 0; l < neurons; ++l) {
      double activation = bias[l];
      for (std::size_t x = 0; x < inputs; ++x) {
        activation = activation + weights[l * inputs + x] * data[x];
      }
      for (std::size_t i = 0; i < heads; ++i) {
        for (std::size_t k = 0; k < width; ++k) {
          activation = activation + keys[(i * neurons + l) * width + k] * reads[i * width + k];
        }
        for (std::size_t t = 0; t < slots + width + 3; ++t) {
          activation = activation + decoder[(i * neurons + l) * (slots + width + 3) + t] * rho[i * (slots + width + 3) + t];
        }
      }
      for (std::size_t s = 0; s < 2 * width; ++s) {
        activation = activation + projection[l * 2 * width + s] * xi[s];
      }
      for (std::size_t t = 0; t < neurons; ++t) {
        activation = activation + recurrent[l * neurons + t] * hidden[t];
      }
      double decay = std::exp(-std::abs(activation));
      following[l] = 1.0 / (1.0 + decay);
      if (activation < 0.0) {
        following[l] = decay / (1.0 + decay);
      }
    }
    for (std::size_t l = 0; l < neurons; ++l) {
      hidden[l] = following[l];
    }
  }
  // P has axes R,Y,W. Q has axes Y,L.
  for (std::size_t y = 0; y < outputs; ++y) {
    double projected = 0.0;
    for (std::size_t l = 0; l < neurons; ++l) {
      projected = projected + direct[y * neurons + l] * hidden[l];
    }
    for (std::size_t i = 0; i < heads; ++i) {
      for (std::size_t k = 0; k < width; ++k) {
        projected = projected + readout[(i * outputs + y) * width + k] * reads[i * width + k];
      }
    }
    result[y] = projected;
  }
  return result;
}
