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
//              Discrete-time state-space model                                  //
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

package outputs;

import static feedback.accelerator_state_feedback.*;

public final class accelerator_state_outputs {
  private accelerator_state_outputs() {}
  private static double[] sample(double[][] l, double[][] r, double[] x, double[][] u, int step) {
    int t = u[0].length == 1 ? 0 : step;
    double[] v = new double[l.length];
    for (int i = 0; i < v.length; i++) {
      for (int j = 0; j < x.length; j++) v[i] += l[i][j] * x[j];
      for (int j = 0; j < u.length; j++) v[i] += r[i][j] * u[j][t];
    }
    return v;
  }
  // Rows of the result are x(steps) and y(steps), with independent lengths.
  public static double[][] evaluate(double[][] k, double[][] a, double[][] b, double[][] c,
      double[][] d, double[][] u, double[] initial, int steps) {
    int n = a.length, m = k.length, p = d.length;
    shape(a, n, n);
    shape(b, n, m);
    shape(c, p, n);
    shape(d, p, m);
    shape(k, m, p);
    shape(new double[][] {initial}, 1, n);
    if (steps < 0 || u.length != m || (u[0].length != 1 && u[0].length <= steps))
      throw new IllegalArgumentException("Missing input sample");
    shape(u, m, u[0].length);
    double[][] cy = accelerator_state_matrix_output(k, c, d),
               dy = accelerator_state_matrix_feedforward(k, d);
    double[][] ax = correct(a, b, k, cy), bx = correct(b, b, k, dy);
    double[] x = initial.clone();
    for (int t = 0; t < steps; t++) x = sample(ax, bx, x, u, t);
    return new double[][] {x, sample(cy, dy, x, u, steps)};
  }
  public static double[] accelerator_state_vector_state(double[][] k, double[][] a, double[][] b,
      double[][] c, double[][] d, double[][] u, double[] initial, int steps) {
    return evaluate(k, a, b, c, d, u, initial, steps)[0];
  }
  public static double[] accelerator_state_vector_output(double[][] k, double[][] a, double[][] b,
      double[][] c, double[][] d, double[][] u, double[] initial, int steps) {
    return evaluate(k, a, b, c, d, u, initial, steps)[1];
  }
}
