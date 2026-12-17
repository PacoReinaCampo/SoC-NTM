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

package ntm.library.intelligence.modeling.ann.components;

public final class accelerator_masked_scaled_dot_product_attention {
  // Scaled dot-product attention with additive mask.
  // keys[p,n], queries[m,n], values[p,d], mask[m,p] -> result[m,d].
  public static double[] accelerator_masked_scaled_dot_product_attention(
      int p, int n, int m, int d, double[] keys, double[] queries, double[] values, double[] mask) {
    if (p <= 0 || n <= 0 || m <= 0 || d <= 0 || keys == null || keys.length != p * n || queries == null
        || queries.length != m * n || values == null || values.length != p * d || mask == null
        || mask.length != m * p)
      throw new IllegalArgumentException("Invalid masked_scaled_dot_product_attention dimensions");
    double[] scores = new double[p];
    double[] result = new double[m * d];
    double peak;
    double total;
    double dot;
    double weighted;
    for (int i = 0; i < m; ++i) {
      for (int j = 0; j < p; ++j) {
        dot = 0.0;
        for (int k = 0; k < n; ++k) {
          dot = dot + (queries[i * n + k] * keys[j * n + k]);
        }
        scores[j] = ((dot / Math.sqrt((double) n)) + mask[i * p + j]);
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
      for (int k = 0; k < d; ++k) {
        weighted = 0.0;
        for (int j = 0; j < p; ++j) {
          weighted = weighted + (scores[j] * values[j * d + k]);
        }
        result[i * d + k] = (weighted / total);
      }
    }
    return result;
  }

  // PU-NTM frame in row-major order. Dimensions follow SIZE_L, X, R, W, M, S as applicable.
  // keys[heads,length,width], values[heads,length,depth], queries[heads,width], mask[length] ->
  // result[heads * depth].
  public static double[] evaluateFrame(int length, int heads, int width, int depth, double[] keys,
      double[] values, double[] queries, double[] mask) {
    if (length <= 0 || heads <= 0 || width <= 0 || depth <= 0 || keys == null ||
        keys.length != heads * length * width || values == null ||
        values.length != heads * length * depth || queries == null || queries.length != heads * width ||
        mask == null || mask.length != length)
      throw new IllegalArgumentException("Invalid frame dimensions");
    double[] scores = new double[length];
    double[] result = new double[heads * depth];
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
        if (mask[j] != 0.0) {
          if (active == 0.0 || scores[j] > peak) {
            peak = scores[j];
          }
          active = 1.0;
        }
      }
      double total = 0.0;
      for (int j = 0; j < length; ++j) {
        if (mask[j] == 0.0) {
          scores[j] = 0.0;
        }
        if (mask[j] != 0.0) {
          scores[j] = Math.exp(scores[j] - peak);
        }
        total = total + scores[j];
      }
      if (total > 0.0) {
        for (int j = 0; j < length; ++j) {
          scores[j] = scores[j] / total;
        }
      }
      for (int k = 0; k < depth; ++k) {
        double weighted = 0.0;
        for (int j = 0; j < length; ++j) {
          weighted = weighted + scores[j] * values[(i * length + j) * depth + k];
        }
        result[i * depth + k] = weighted;
      }
    }
    return result;
  }
}
