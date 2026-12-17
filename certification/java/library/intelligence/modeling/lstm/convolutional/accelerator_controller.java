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

package ntm.library.intelligence.modeling.lstm.convolutional;

public final class accelerator_controller {
  // Convolutional LSTM step with candidate, input, forget and output rows.
  // weights[4,m,n], recurrent[4,m,m], bias[4,m], previous[m], hidden[m], data[n] -> result[m].
  public static double[] accelerator_controller(int m, int n, double[] weights, double[] recurrent,
      double[] bias, double[] previous, double[] hidden, double[] data) {
    if (m <= 0 || n <= 0 || weights == null || weights.length != 4 * m * n || recurrent == null
        || recurrent.length != 4 * m * m || bias == null || bias.length != 4 * m || previous == null
        || previous.length != m || hidden == null || hidden.length != m || data == null || data.length != n)
      throw new IllegalArgumentException("Invalid controller dimensions");
    double[] gates = new double[4];
    double[] result = new double[m];
    double cell;
    double value;
    for (int i = 0; i < m; ++i) {
      for (int z = 0; z < 4; ++z) {
        value = bias[z * m + i];
        for (int j = 0; j < n; ++j) {
          value = value + (weights[(z * m + i) * n + j] * data[(((i + n) - j) % n)]);
        }
        for (int j = 0; j < m; ++j) {
          value = value + (recurrent[(z * m + i) * m + j] * hidden[(((i + m) - j) % m)]);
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
}
