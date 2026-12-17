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

package ntm.library.intelligence.modeling.ann.top;

public final class accelerator_controller {
  // Cross attention with residual feed-forward block and output projection.
  // data[m,n], context[p,n], first[n,h], bias1[h], second[h,n], bias2[n], projection[n,d] -> result[m,d].
  public static double[] accelerator_controller(int m, int n, int p, int h, int d, double[] data,
      double[] context, double[] first, double[] bias1, double[] second, double[] bias2,
      double[] projection) {
    if (m <= 0 || n <= 0 || p <= 0 || h <= 0 || d <= 0 || data == null || data.length != m * n
        || context == null || context.length != p * n || first == null || first.length != n * h
        || bias1 == null || bias1.length != h || second == null || second.length != h * n || bias2 == null
        || bias2.length != n || projection == null || projection.length != n * d)
      throw new IllegalArgumentException("Invalid controller dimensions");
    double[] scores = new double[p];
    double[] attended = new double[m * n];
    double[] hidden = new double[h];
    double[] layer = new double[m * n];
    double[] result = new double[m * d];
    double peak;
    double total;
    double dot;
    double weighted;
    for (int i = 0; i < m; ++i) {
      for (int j = 0; j < p; ++j) {
        dot = 0.0;
        for (int k = 0; k < n; ++k) {
          dot = dot + (data[i * n + k] * context[j * n + k]);
        }
        scores[j] = (dot / Math.sqrt((double) n));
      }
      peak = scores[0];
      for (int j = 0; j < p; ++j) {
        if (scores[j] > peak) {
          peak = scores[j];
        }
      }
      total = 0.0;
      for (int j = 0; j < p; ++j) {
        scores[j] = Math.exp((scores[j] - peak));
        total = total + scores[j];
      }
      for (int k = 0; k < n; ++k) {
        weighted = 0.0;
        for (int j = 0; j < p; ++j) {
          weighted = weighted + (scores[j] * context[j * n + k]);
        }
        attended[i * n + k] = (data[i * n + k] + (weighted / total));
      }
    }
    for (int i = 0; i < m; ++i) {
      for (int j = 0; j < h; ++j) {
        hidden[j] = bias1[j];
        for (int k = 0; k < n; ++k) {
          hidden[j] = hidden[j] + (attended[i * n + k] * first[k * h + j]);
        }
        if (hidden[j] < 0.0) {
          hidden[j] = 0.0;
        }
      }
      for (int j = 0; j < n; ++j) {
        layer[i * n + j] = (attended[i * n + j] + bias2[j]);
        for (int k = 0; k < h; ++k) {
          layer[i * n + j] = layer[i * n + j] + (hidden[k] * second[k * n + j]);
        }
      }
    }
    for (int i = 0; i < m; ++i) {
      for (int j = 0; j < d; ++j) {
        for (int k = 0; k < n; ++k) {
          result[i * d + j] = result[i * d + j] + (layer[i * n + k] * projection[k * d + j]);
        }
      }
    }
    return result;
  }

  // PU-NTM frame in row-major order. Dimensions follow SIZE_L, X, R, W, M, S as applicable.
  // weights[length,inputs], keys[heads,length,width], values[heads,length,depth],
  // recurrent[length,length], projection[length,channels], bias[length], data[inputs],
  // queries[heads,width], rho[heads,depth], xi[channels], hidden[length] -> result[length].
  public static double[] evaluateFrame(int length, int inputs, int heads, int width, int depth,
      int channels, double[] weights, double[] keys, double[] values, double[] recurrent,
      double[] projection, double[] bias, double[] data, double[] queries, double[] rho, double[] xi,
      double[] hidden) {
    if (length <= 0 || inputs <= 0 || heads <= 0 || width <= 0 || depth <= 0 || channels <= 0 ||
        weights == null || weights.length != length * inputs || keys == null ||
        keys.length != heads * length * width || values == null ||
        values.length != heads * length * depth || recurrent == null ||
        recurrent.length != length * length || projection == null ||
        projection.length != length * channels || bias == null || bias.length != length ||
        data == null || data.length != inputs || queries == null || queries.length != heads * width ||
        rho == null || rho.length != heads * depth || xi == null || xi.length != channels ||
        hidden == null || hidden.length != length)
      throw new IllegalArgumentException("Invalid frame dimensions");
    double[] scores = new double[length];
    double[] result = new double[length];
    // Normalize each head over positions. Excluded positions keep zero weight.
    for (int i = 0; i < heads; ++i) {
      double peak = 0.0;
      double active = 0.0;
      for (int j = 0; j < length; ++j) {
        double score = 0.0;
        for (int k = 0; k < width; ++k) {
          score = score + keys[(i * length + j) * width + k] * queries[i * width + k];
        }
        scores[j] = score / Math.sqrt(width);
        if (active == 0.0 || scores[j] > peak) {
          peak = scores[j];
        }
        active = 1.0;
      }
      double total = 0.0;
      for (int j = 0; j < length; ++j) {
        scores[j] = Math.exp(scores[j] - peak);
        total = total + scores[j];
      }
      if (total > 0.0) {
        for (int j = 0; j < length; ++j) {
          scores[j] = scores[j] / total;
        }
      }
      for (int j = 0; j < length; ++j) {
        for (int k = 0; k < depth; ++k) {
          result[j] = result[j] + scores[j] * (values[(i * length + j) * depth + k] * rho[i * depth + k]);
        }
      }
    }
    for (int j = 0; j < length; ++j) {
      double z = bias[j];
      for (int k = 0; k < inputs; ++k) {
        z = z + weights[j * inputs + k] * data[k];
      }
      for (int k = 0; k < length; ++k) {
        z = z + recurrent[j * length + k] * hidden[k];
      }
      for (int k = 0; k < channels; ++k) {
        z = z + projection[j * channels + k] * xi[k];
      }
      z = z + result[j];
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
