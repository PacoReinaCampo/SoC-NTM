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

package ntm.library.intelligence.modeling.ann.inputs;

public final class accelerator_inputs_vector {
  // Embed input tokens with bias.
  // weights[n,d], data[m,n], bias[d] -> result[m,d].
  public static double[] accelerator_inputs_vector(
      int n, int d, int m, double[] weights, double[] data, double[] bias) {
    if (n <= 0 || d <= 0 || m <= 0 || weights == null || weights.length != n * d || data == null
        || data.length != m * n || bias == null || bias.length != d)
      throw new IllegalArgumentException("Invalid inputs_vector dimensions");
    double[] result = new double[m * d];
    for (int i = 0; i < m; ++i) {
      for (int j = 0; j < d; ++j) {
        result[i * d + j] = bias[j];
        for (int k = 0; k < n; ++k) {
          result[i * d + j] = result[i * d + j] + (data[i * n + k] * weights[k * d + j]);
        }
      }
    }
    return result;
  }

  // PU-NTM frame in row-major order. Dimensions follow SIZE_L, X, R, W, M, S as applicable.
  // weights[length,inputs], bias[length], data[inputs] -> result[length].
  public static double[] evaluateFrame(int length, int inputs, double[] weights, double[] bias,
      double[] data) {
    if (length <= 0 || inputs <= 0 || weights == null || weights.length != length * inputs ||
        bias == null || bias.length != length || data == null || data.length != inputs)
      throw new IllegalArgumentException("Invalid frame dimensions");
    double[] result = new double[length];
    for (int j = 0; j < length; ++j) {
      double z = 0.0;
      for (int k = 0; k < inputs; ++k) {
        z = z + weights[j * inputs + k] * data[k];
      }
      result[j] = z + bias[j];
    }
    return result;
  }
}
