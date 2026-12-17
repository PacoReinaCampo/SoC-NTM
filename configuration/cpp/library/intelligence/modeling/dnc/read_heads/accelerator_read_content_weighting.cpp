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

// Softmax of strength-scaled cosine similarities.
// keys[h,n], strength[h], memory[m,n] -> result[h,m].
std::vector<double> ntm_modeling_dnc_read_heads_read_content_weighting(std::size_t h, std::size_t n,
                                                                      std::size_t m,
                                                                      const std::vector<double>& keys,
                                                                      const std::vector<double>& strength,
                                                                      const std::vector<double>& memory) {
  if (h == 0 || n == 0 || m == 0 || keys.size() != h * n || strength.size() != h || memory.size() != m * n)
    throw std::invalid_argument("Invalid read_content_weighting dimensions");
  std::vector<double> scores(m);
  std::vector<double> result(h * m);
  double peak;
  double total;
  double dot;
  double aa;
  double bb;
  for (size_t z = 0; z < h; ++z) {
    for (size_t i = 0; i < m; ++i) {
      dot = 0.0;
      aa = 0.0;
      bb = 0.0;
      for (size_t j = 0; j < n; ++j) {
        dot = dot + (keys[z * n + j] * memory[i * n + j]);
        aa = aa + (keys[z * n + j] * keys[z * n + j]);
        bb = bb + (memory[i * n + j] * memory[i * n + j]);
      }
      scores[i] = (strength[z] * dot) / (std::sqrt((aa * bb)) + 1.0e-08);
    }
    peak = scores[0];
    for (size_t i = 0; i < m; ++i) {
      if (scores[i] > peak) {
        peak = scores[i];
      }
    }
    total = 0.0;
    for (size_t i = 0; i < m; ++i) {
      scores[i] = std::exp((scores[i] - peak));
      total = total + scores[i];
    }
    for (size_t i = 0; i < m; ++i) {
      result[z * m + i] = scores[i] / total;
    }
  }
  return result;
}
