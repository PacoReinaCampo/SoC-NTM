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

package ntm.library.intelligence.modeling.ann.controller.fnn;

public final class accelerator_fnn {
  // Two affine layers with a rectified hidden layer.
  // first[n,p], bias1[p], second[p,d], bias2[d], data[m,n] -> result[m,d].
  public static double[] accelerator_fnn(int n, int p, int d, int m, double[] first, double[] bias1,
      double[] second, double[] bias2, double[] data) {
    if (n <= 0 || p <= 0 || d <= 0 || m <= 0 || first == null || first.length != n * p || bias1 == null
        || bias1.length != p || second == null || second.length != p * d || bias2 == null || bias2.length != d
        || data == null || data.length != m * n)
      throw new IllegalArgumentException("Invalid fnn dimensions");
    double[] hidden = new double[p];
    double[] result = new double[m * d];
    for (int i = 0; i < m; ++i) {
      for (int j = 0; j < p; ++j) {
        hidden[j] = bias1[j];
        for (int k = 0; k < n; ++k) {
          hidden[j] = hidden[j] + (data[i * n + k] * first[k * p + j]);
        }
        if (hidden[j] < 0.0) {
          hidden[j] = 0.0;
        }
      }
      for (int j = 0; j < d; ++j) {
        result[i * d + j] = bias2[j];
        for (int k = 0; k < p; ++k) {
          result[i * d + j] = result[i * d + j] + (hidden[k] * second[k * d + j]);
        }
      }
    }
    return result;
  }

  // PU-NTM frame in row-major order. Dimensions follow SIZE_L, X, R, W, M, S as applicable.
  // weights[length,inputs], keys[heads,length,width], values[heads,length,depth],
  // recurrent[length,length], projection[length,channels], bias[length], data[inputs],
  // queries[heads,width], rho[heads,depth], xi[channels], hidden[length] -> result[length].
  // Mode 0 selects standard products and mode 1 selects causal convolution.
  public static double[] evaluateFrame(int length, int inputs, int heads, int width, int depth,
      int channels, int mode, double[] weights, double[] keys, double[] values, double[] recurrent,
      double[] projection, double[] bias, double[] data, double[] queries, double[] rho, double[] xi,
      double[] hidden) {
    if (length <= 0 || inputs <= 0 || heads <= 0 || width <= 0 || depth <= 0 || channels <= 0 ||
        mode < 0 || mode > 1 || weights == null || weights.length != length * inputs || keys == null ||
        keys.length != heads * length * width || values == null ||
        values.length != heads * length * depth || recurrent == null ||
        recurrent.length != length * length || projection == null ||
        projection.length != length * channels || bias == null || bias.length != length ||
        data == null || data.length != inputs || queries == null || queries.length != heads * width ||
        rho == null || rho.length != heads * depth || xi == null || xi.length != channels ||
        hidden == null || hidden.length != length)
      throw new IllegalArgumentException("Invalid frame dimensions");
    double[] result = new double[length];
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
      result[j] = gate;
    }
    return result;
  }
}
