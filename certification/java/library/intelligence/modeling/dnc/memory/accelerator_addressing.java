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

package ntm.library.intelligence.modeling.dnc.memory;

public final class accelerator_addressing {
  // Combine content addressing with usage-based write allocation.
  // keys[n], strength, memory[m,n], usage[m], allocation_gate, write_gate -> result[m].
  public static double[] accelerator_addressing(int n, int m, double[] keys, double strength, double[] memory,
      double[] usage, double allocation_gate, double write_gate) {
    if (n <= 0 || m <= 0 || keys == null || keys.length != n || memory == null || memory.length != m * n
        || usage == null || usage.length != m)
      throw new IllegalArgumentException("Invalid addressing dimensions");
    double[] scores = new double[m];
    double[] lookup = new double[m];
    int[] order = new int[m];
    double[] result = new double[m];
    double peak;
    double total;
    double prefix;
    double dot;
    double aa;
    double bb;
    int position;
    int slot;
    for (int i = 0; i < m; ++i) {
      dot = 0.0;
      aa = 0.0;
      bb = 0.0;
      for (int j = 0; j < n; ++j) {
        dot = dot + (keys[j] * memory[i * n + j]);
        aa = aa + (keys[j] * keys[j]);
        bb = bb + (memory[i * n + j] * memory[i * n + j]);
      }
      scores[i] = ((strength * dot) / (Math.sqrt((aa * bb)) + 1e-08));
    }
    peak = scores[0];
    for (int i = 0; i < m; ++i) {
      if (scores[i] > peak) {
        peak = scores[i];
      }
    }
    total = 0.0;
    for (int i = 0; i < m; ++i) {
      scores[i] = Math.exp((scores[i] - peak));
      total = total + scores[i];
    }
    for (int i = 0; i < m; ++i) {
      lookup[i] = (scores[i] / total);
    }
    for (int i = 0; i < m; ++i) {
      position = 0;
      for (int j = 0; j < m; ++j) {
        if ((usage[j] < usage[i] || (usage[j] == usage[i] && j < i))) {
          position = position + 1;
        }
      }
      order[position] = i;
    }
    prefix = 1.0;
    for (int i = 0; i < m; ++i) {
      slot = order[i];
      result[slot] = ((1.0 - usage[slot]) * prefix);
      prefix = prefix * usage[slot];
    }
    for (int i = 0; i < m; ++i) {
      result[i] = (write_gate * ((allocation_gate * result[i]) + ((1.0 - allocation_gate) * lookup[i])));
    }
    return result;
  }
}
