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

package feedback;

public final class accelerator_state_feedback {
  private accelerator_state_feedback() {}
  public static void shape(double[][] a, int n, int m) {
    if (n <= 0 || m <= 0 || a.length != n)
      throw new IllegalArgumentException("Invalid dimensions");
    for (double[] row : a) {
      if (row.length != m)
        throw new IllegalArgumentException("Ragged matrix");
      for (double x : row)
        if (!Double.isFinite(x))
          throw new IllegalArgumentException("Nonfinite input");
    }
  }
  // Solve (I+D K) Z = rhs by partial pivoting on a private augmented matrix.
  private static double[][] solve(double[][] k, double[][] d, double[][] rhs) {
    int p = d.length, m = k.length;
    shape(d, p, m);
    shape(k, m, p);
    if (rhs.length != p)
      throw new IllegalArgumentException("Invalid right-hand side");
    int w = rhs[0].length;
    shape(rhs, p, w);
    double[][] h = new double[p][p + w];
    for (int i = 0; i < p; i++) {
      h[i][i] = 1;
      for (int j = 0; j < p; j++)
        for (int r = 0; r < m; r++) h[i][j] += d[i][r] * k[r][j];
      System.arraycopy(rhs[i], 0, h[i], p, w);
    }
    for (int i = 0; i < p; i++) {
      int pivot = i;
      for (int r = i + 1; r < p; r++)
        if (Math.abs(h[r][i]) > Math.abs(h[pivot][i]))
          pivot = r;
      double[] temp = h[i];
      h[i] = h[pivot];
      h[pivot] = temp;
      double div = h[i][i];
      if (div == 0)
        throw new ArithmeticException("Singular feedback loop");
      for (int j = i; j < p + w; j++) h[i][j] /= div;
      for (int r = 0; r < p; r++)
        if (r != i) {
          double scale = h[r][i];
          for (int j = i; j < p + w; j++) h[r][j] -= scale * h[i][j];
        }
    }
    double[][] z = new double[p][w];
    for (int i = 0; i < p; i++) System.arraycopy(h[i], p, z[i], 0, w);
    return z;
  }
  public static double[][] correct(double[][] base, double[][] b, double[][] k, double[][] z) {
    shape(b, b.length, k.length);
    shape(base, b.length, z[0].length);
    shape(k, k.length, z.length);
    shape(z, z.length, z[0].length);
    double[][] out = new double[b.length][];
    for (int i = 0; i < b.length; i++) {
      out[i] = base[i].clone();
      for (int q = 0; q < z.length; q++) {
        double bk = 0;
        for (int j = 0; j < k.length; j++) bk += b[i][j] * k[j][q];
        for (int j = 0; j < z[q].length; j++) out[i][j] -= bk * z[q][j];
      }
    }
    return out;
  }
  public static double[][] accelerator_state_matrix_feedforward(double[][] k, double[][] d) {
    return solve(k, d, d);
  }
  public static double[][] accelerator_state_matrix_output(
      double[][] k, double[][] c, double[][] d) {
    return solve(k, d, c);
  }
  public static double[][] accelerator_state_matrix_input(
      double[][] k, double[][] b, double[][] d) {
    return correct(b, b, k, solve(k, d, d));
  }
  public static double[][] accelerator_state_matrix_state(
      double[][] k, double[][] a, double[][] b, double[][] c, double[][] d) {
    shape(a, b.length, b.length);
    return correct(a, b, k, solve(k, d, c));
  }
}
