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

package ntm.library.intelligence.modeling.ntm.memory;

public final class accelerator_matrix_content_based_addressing {
  // Stream the normalized exponential of strength-scaled cosine scores.
  // keys[h,n], strength[h], memory[m,n] -> result[h,m].
  public static double[] accelerator_matrix_content_based_addressing(
      int h, int n, int m, double[] keys, double[] strength, double[] memory) {
    if (h <= 0 || n <= 0 || m <= 0 || keys == null || keys.length != h * n || strength == null
        || strength.length != h || memory == null || memory.length != m * n)
      throw new IllegalArgumentException("Invalid matrix_content_based_addressing dimensions");
    double[] scores = new double[m];
    double[] result = new double[h * m];
    double peak;
    double total;
    double dot;
    double aa;
    double bb;
    peak = 0.0;
    total = 0.0;
    for (int z = 0; z < h; ++z) {
      for (int i = 0; i < m; ++i) {
        dot = 0.0;
        aa = 0.0;
        bb = 0.0;
        for (int j = 0; j < n; ++j) {
          dot = dot + (keys[(z) * n + j] * memory[(i) * n + j]);
          aa = aa + (keys[(z) * n + j] * keys[(z) * n + j]);
          bb = bb + (memory[(i) * n + j] * memory[(i) * n + j]);
        }
        scores[i] = 0.0;
        if ((aa > 0.0 && bb > 0.0)) {
          scores[i] = strength[z] * (dot / (Math.sqrt(aa) * Math.sqrt(bb)));
        }
      }
      for (int i = 0; i < m; ++i) {
        if (total == 0.0) {
          peak = scores[i];
        }
        if (scores[i] > peak) {
          total = total * Math.exp((peak - scores[i]));
          peak = scores[i];
        }
        scores[i] = Math.exp((scores[i] - peak));
        total = total + scores[i];
        result[(z) * m + i] = scores[i] / total;
      }
    }
    return result;
  }
}
