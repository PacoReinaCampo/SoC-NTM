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

public final class accelerator_interface_top {
  // Decode read keys into soft memory reads.
  // keys[h,n], memory[m,n] -> result[h,n].
  public static double[] accelerator_interface_top(int h, int n, int m, double[] keys, double[] memory) {
    if (h <= 0 || n <= 0 || m <= 0 || keys == null || keys.length != h * n || memory == null
        || memory.length != m * n)
      throw new IllegalArgumentException("Invalid interface_top dimensions");
    double[] scores = new double[m];
    double[] result = new double[h * n];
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
          result[i * n + k] = result[i * n + k] + ((scores[j] / total) * memory[j * n + k]);
        }
      }
    }
    return result;
  }
}
