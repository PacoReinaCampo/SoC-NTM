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

package ntm.library.intelligence.modeling.ntm.trained;

public final class accelerator_trained_top {
  // Read external memory and project controller output with learned bias.
  // keys[h,n], memory[m,n], projection[p,h,n], direct[p,d], hidden[d], bias[p] -> result[p].
  public static double[] accelerator_trained_top(int h, int n, int m, int p, int d, double[] keys,
      double[] memory, double[] projection, double[] direct, double[] hidden, double[] bias) {
    if (h <= 0 || n <= 0 || m <= 0 || p <= 0 || d <= 0 || keys == null || keys.length != h * n
        || memory == null || memory.length != m * n || projection == null || projection.length != p * h * n
        || direct == null || direct.length != p * d || hidden == null || hidden.length != d || bias == null
        || bias.length != p)
      throw new IllegalArgumentException("Invalid trained_top dimensions");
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
    for (int i = 0; i < p; ++i) {
      result[i] = result[i] + bias[i];
    }
    return result;
  }
}
