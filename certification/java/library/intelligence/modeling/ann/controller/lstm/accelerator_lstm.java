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

package ntm.library.intelligence.modeling.ann.controller.lstm;

public final class accelerator_lstm {
  // Standard LSTM step with candidate, input, forget and output rows.
  // weights[4,m,n], recurrent[4,m,m], bias[4,m], previous[m], hidden[m], data[n] -> result[m].
  public static double[] accelerator_lstm(int m, int n, double[] weights, double[] recurrent, double[] bias,
      double[] previous, double[] hidden, double[] data) {
    if (m <= 0 || n <= 0 || weights == null || weights.length != 4 * m * n || recurrent == null
        || recurrent.length != 4 * m * m || bias == null || bias.length != 4 * m || previous == null
        || previous.length != m || hidden == null || hidden.length != m || data == null || data.length != n)
      throw new IllegalArgumentException("Invalid lstm dimensions");
    double[] gates = new double[4];
    double[] result = new double[m];
    double cell;
    double value;
    for (int i = 0; i < m; ++i) {
      for (int z = 0; z < 4; ++z) {
        value = bias[z * m + i];
        for (int j = 0; j < n; ++j) {
          value = value + (weights[(z * m + i) * n + j] * data[j]);
        }
        for (int j = 0; j < m; ++j) {
          value = value + (recurrent[(z * m + i) * m + j] * hidden[j]);
        }
        if (z == 0) {
          gates[z] = Math.tanh(value);
        } else {
          gates[z] = (0.5 + (0.5 * Math.tanh((value * 0.5))));
        }
      }
      cell = ((gates[2] * previous[i]) + (gates[1] * gates[0]));
      result[i] = (gates[3] * Math.tanh(cell));
    }
    return result;
  }

  // PU-NTM frame in row-major order. Dimensions follow SIZE_L, X, R, W, M, S as applicable.
  // weights[length,inputs], keys[heads,length,width], values[heads,length,depth],
  // recurrent[length,length], projection[length,channels], bias[length], data[inputs],
  // queries[heads,width], rho[heads,depth], xi[channels], hidden[length], previous[length] ->
  // result[2 * length].
  // Mode 0 selects standard products and mode 1 selects causal convolution.
  // Pass zero previous cells after reset or resize. The result contains H followed by the new cells.
  public static double[] evaluateFrame(int length, int inputs, int heads, int width, int depth,
      int channels, int mode, double[] weights, double[] keys, double[] values, double[] recurrent,
      double[] projection, double[] bias, double[] data, double[] queries, double[] rho, double[] xi,
      double[] hidden, double[] previous) {
    if (length <= 0 || inputs <= 0 || heads <= 0 || width <= 0 || depth <= 0 || channels <= 0 ||
        mode < 0 || mode > 1 || weights == null || weights.length != length * inputs || keys == null ||
        keys.length != heads * length * width || values == null ||
        values.length != heads * length * depth || recurrent == null ||
        recurrent.length != length * length || projection == null ||
        projection.length != length * channels || bias == null || bias.length != length ||
        data == null || data.length != inputs || queries == null || queries.length != heads * width ||
        rho == null || rho.length != heads * depth || xi == null || xi.length != channels ||
        hidden == null || hidden.length != length || previous == null || previous.length != length)
      throw new IllegalArgumentException("Invalid frame dimensions");
    double[] result = new double[2 * length];
    for (int j = 0; j < length; ++j) {
      double z = bias[j];
      if (mode == 0) {
        for (int k = 0; k < inputs; ++k) {
          z = z + weights[j * inputs + k] * data[k];
        }
        for (int i = 0; i < heads; ++i) {
          for (int k = 0; k < width; ++k) {
            z = z + keys[(i * length + j) * width + k] * queries[i * width + k];
          }
        }
        for (int i = 0; i < heads; ++i) {
          for (int k = 0; k < depth; ++k) {
            z = z + values[(i * length + j) * depth + k] * rho[i * depth + k];
          }
        }
        for (int k = 0; k < channels; ++k) {
          z = z + projection[j * channels + k] * xi[k];
        }
        for (int k = 0; k < length; ++k) {
          z = z + recurrent[j * length + k] * hidden[k];
        }
      }
      if (mode == 1) {
        // Causal convolution along the position and head axes.
        for (int t = 0; t < j + 1; ++t) {
          if (j - t < inputs) {
            for (int k = 0; k < inputs; ++k) {
              z = z + weights[t * inputs + k] * data[j - t];
            }
          }
        }
        for (int i = 0; i < heads; ++i) {
          for (int g = 0; g < i + 1; ++g) {
            for (int t = 0; t < j + 1; ++t) {
              if (j - t < width) {
                for (int k = 0; k < width; ++k) {
                  z = z + keys[(g * length + t) * width + k] * queries[(i - g) * width + j - t];
                }
              }
            }
          }
        }
        for (int i = 0; i < heads; ++i) {
          for (int g = 0; g < i + 1; ++g) {
            for (int t = 0; t < j + 1; ++t) {
              if (j - t < depth) {
                for (int k = 0; k < depth; ++k) {
                  z = z + values[(g * length + t) * depth + k] * rho[(i - g) * depth + j - t];
                }
              }
            }
          }
        }
        for (int t = 0; t < j + 1; ++t) {
          if (j - t < channels) {
            for (int k = 0; k < channels; ++k) {
              z = z + projection[t * channels + k] * xi[j - t];
            }
          }
        }
        for (int t = 0; t < j + 1; ++t) {
          for (int k = 0; k < length; ++k) {
            z = z + recurrent[t * length + k] * hidden[j - t];
          }
        }
      }
      double gate = 0.0;
      if (z >= 0.0) {
        gate = 1.0 / (1.0 + Math.exp(-z));
      }
      if (z < 0.0) {
        gate = Math.exp(z) / (1.0 + Math.exp(z));
      }
      result[length + j] = gate * previous[j] + gate * Math.tanh(z);
      result[j] = gate * Math.tanh(result[length + j]);
    }
    return result;
  }
}
