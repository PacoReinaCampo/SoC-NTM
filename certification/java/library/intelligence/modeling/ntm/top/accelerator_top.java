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

package ntm.library.intelligence.modeling.ntm.top;

public final class accelerator_top {
  // Read external memory and project controller output.
  // keys[h,n], memory[m,n], projection[p,h,n], direct[p,d], hidden[d] -> result[p].
  public static double[] accelerator_top(int h, int n, int m, int p, int d, double[] keys, double[] memory,
      double[] projection, double[] direct, double[] hidden) {
    if (h <= 0 || n <= 0 || m <= 0 || p <= 0 || d <= 0 || keys == null || keys.length != h * n
        || memory == null || memory.length != m * n || projection == null || projection.length != p * h * n
        || direct == null || direct.length != p * d || hidden == null || hidden.length != d)
      throw new IllegalArgumentException("Invalid top dimensions");
    double[] reads = new double[h * n];
    double[] scores = new double[m];
    double[] result = new double[p];
    double peak;
    double total;
    double dot;
    for (int i = 0; i < h; ++i) {
      for (int j = 0; j < m; ++j) {
        dot = 0.0;
        for (int k = 0; k < n; ++k) {
          dot = dot + (keys[i * n + k] * memory[j * n + k]);
        }
        scores[j] = (dot / Math.sqrt((double) n));
      }
      peak = scores[0];
      for (int j = 0; j < m; ++j) {
        if (scores[j] > peak) {
          peak = scores[j];
        }
      }
      total = 0.0;
      for (int j = 0; j < m; ++j) {
        scores[j] = Math.exp((scores[j] - peak));
        total = total + scores[j];
      }
      for (int j = 0; j < m; ++j) {
        for (int k = 0; k < n; ++k) {
          reads[i * n + k] = reads[i * n + k] + ((scores[j] / total) * memory[j * n + k]);
        }
      }
    }
    for (int i = 0; i < p; ++i) {
      for (int j = 0; j < h; ++j) {
        for (int k = 0; k < n; ++k) {
          result[i] = result[i] + (projection[(i * h + j) * n + k] * reads[j * n + k]);
        }
      }
      for (int j = 0; j < d; ++j) {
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
  public static double[] evaluateFrame(int inputs, int outputs, int slots, int width, int neurons,
      int heads, double[] weights, double[] keys, double[] recurrent, double[] projection,
      double[] decoder, double[] bias, double[] data, double[] readout, double[] direct) {
    if (inputs > 4 || inputs <= 0 || outputs > 4 || outputs <= 0 || slots > 4 || slots <= 0 ||
        width > 4 || width <= 0 || neurons > 4 || neurons <= 0 || heads > 4 || heads <= 0 ||
        weights == null || weights.length != neurons * inputs || keys == null ||
        keys.length != heads * neurons * width || recurrent == null ||
        recurrent.length != neurons * neurons || projection == null ||
        projection.length != neurons * 2 * width || decoder == null ||
        decoder.length != heads * neurons * (slots + width + 3) || bias == null ||
        bias.length != neurons || data == null || data.length != inputs || readout == null ||
        readout.length != heads * outputs * width || direct == null ||
        direct.length != outputs * neurons)
      throw new IllegalArgumentException("Invalid frame dimensions");
    double[] hidden = new double[neurons];
    double[] following = new double[neurons];
    double[] xi = new double[2 * width];
    double[] rho = new double[heads * (slots + width + 3)];
    double[] memory = new double[slots * width];
    double[] reads = new double[heads * width];
    double[] attention = new double[heads * slots];
    double[] result = new double[outputs];
    // SIZE_T_IN = 3. Reset is followed by two controller steps on the same input.
    for (int l = 0; l < neurons; ++l) {
      hidden[l] = 0.0;
    }
    for (int j = 0; j < slots * width; ++j) {
      memory[j] = 0.0;
    }
    for (int j = 0; j < heads * slots; ++j) {
      attention[j] = 0.0;
    }
    for (int step = 0; step < 2; ++step) {
      // XI packs the add vector followed by the erase vector. RHO is head-major.
      for (int s = 0; s < 2 * width; ++s) {
        double xiSum = 0.0;
        for (int l = 0; l < neurons; ++l) {
          xiSum = xiSum + projection[l * 2 * width + s] * hidden[l];
        }
        xi[s] = xiSum;
      }
      for (int i = 0; i < heads; ++i) {
        for (int t = 0; t < slots + width + 3; ++t) {
          double rhoSum = 0.0;
          for (int l = 0; l < neurons; ++l) {
            rhoSum = rhoSum + decoder[(i * neurons + l) * (slots + width + 3) + t] * hidden[l];
          }
          rho[i * (slots + width + 3) + t] = rhoSum;
        }
      }
      // All heads use the previous weights. Apply every erase term before adding.
      for (int j = 0; j < slots; ++j) {
        for (int k = 0; k < width; ++k) {
          double mask = 1.0;
          double addition = 0.0;
          for (int i = 0; i < heads; ++i) {
            mask = mask - attention[i * slots + j] * xi[width + k];
            addition = addition + attention[i * slots + j] * xi[k];
          }
          memory[j * width + k] = memory[j * width + k] * mask + addition;
        }
      }
      for (int i = 0; i < heads; ++i) {
        for (int k = 0; k < width; ++k) {
          double readSum = 0.0;
          for (int j = 0; j < slots; ++j) {
            readSum = readSum + attention[i * slots + j] * memory[j * width + k];
          }
          reads[i * width + k] = readSum;
        }
      }
      // Only the first address is consumed. At reset RHO is zero, so gamma is zero
      // and the normalized weights are uniform regardless of the initial memory.
      if (step == 0) {
        for (int j = 0; j < heads * slots; ++j) {
          attention[j] = 1.0 / slots;
        }
      }
      // Compute every row from the same previous hidden vector.
      for (int l = 0; l < neurons; ++l) {
        double activation = bias[l];
        for (int x = 0; x < inputs; ++x) {
          activation = activation + weights[l * inputs + x] * data[x];
        }
        for (int i = 0; i < heads; ++i) {
          for (int k = 0; k < width; ++k) {
            activation = activation + keys[(i * neurons + l) * width + k] * reads[i * width + k];
          }
          for (int t = 0; t < slots + width + 3; ++t) {
            activation = activation + decoder[(i * neurons + l) * (slots + width + 3) + t] * rho[i * (slots + width + 3) + t];
          }
        }
        for (int s = 0; s < 2 * width; ++s) {
          activation = activation + projection[l * 2 * width + s] * xi[s];
        }
        for (int t = 0; t < neurons; ++t) {
          activation = activation + recurrent[l * neurons + t] * hidden[t];
        }
        double decay = Math.exp(-Math.abs(activation));
        following[l] = 1.0 / (1.0 + decay);
        if (activation < 0.0) {
          following[l] = decay / (1.0 + decay);
        }
      }
      for (int l = 0; l < neurons; ++l) {
        hidden[l] = following[l];
      }
    }
    // P has axes R,Y,W. Q has axes Y,L.
    for (int y = 0; y < outputs; ++y) {
      double projected = 0.0;
      for (int l = 0; l < neurons; ++l) {
        projected = projected + direct[y * neurons + l] * hidden[l];
      }
      for (int i = 0; i < heads; ++i) {
        for (int k = 0; k < width; ++k) {
          projected = projected + readout[(i * outputs + y) * width + k] * reads[i * width + k];
        }
      }
      result[y] = projected;
    }
    return result;
  }
}
