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

package ntm.library.intelligence.modeling.ann.functions;

public final class accelerator_layer_norm {
  // Normalize each token and apply learned scale and bias.
  // data[m,n], gain[n], bias[n] -> result[m,n].
  public static double[] accelerator_layer_norm(int m, int n, double[] data, double[] gain, double[] bias) {
    if (m <= 0 || n <= 0 || data == null || data.length != m * n || gain == null || gain.length != n
        || bias == null || bias.length != n)
      throw new IllegalArgumentException("Invalid layer_norm dimensions");
    double[] result = new double[m * n];
    double total;
    double mean;
    double variance;
    double scale;
    double diff;
    for (int i = 0; i < m; ++i) {
      total = 0.0;
      for (int j = 0; j < n; ++j) {
        total = total + data[i * n + j];
      }
      mean = (total / (double) n);
      variance = 0.0;
      for (int j = 0; j < n; ++j) {
        diff = (data[i * n + j] - mean);
        variance = variance + (diff * diff);
      }
      scale = Math.sqrt(((variance / (double) n) + 1e-05));
      for (int j = 0; j < n; ++j) {
        result[i * n + j] = ((((data[i * n + j] - mean) / scale) * gain[j]) + bias[j]);
      }
    }
    return result;
  }

  // PU-NTM frame in row-major order. Dimensions follow SIZE_L, X, R, W, M, S as applicable.
  // bias[length], xi[length], hidden[length] -> result[length].
  public static double[] evaluateFrame(int length, double[] bias, double[] xi, double[] hidden) {
    if (length <= 0 || bias == null || bias.length != length || xi == null || xi.length != length ||
        hidden == null || hidden.length != length)
      throw new IllegalArgumentException("Invalid frame dimensions");
    double[] result = new double[length];
    double mean = 0.0;
    for (int j = 0; j < length; ++j) {
      mean = mean + hidden[j];
    }
    mean = mean / length;
    double variance = 0.0;
    for (int j = 0; j < length; ++j) {
      double diff = hidden[j] - mean;
      variance = variance + diff * diff;
    }
    double scale = 1.0 / Math.sqrt(variance / length + 0.00001);
    for (int j = 0; j < length; ++j) {
      result[j] = (hidden[j] - mean) * scale * xi[j] + bias[j];
    }
    return result;
  }
}
