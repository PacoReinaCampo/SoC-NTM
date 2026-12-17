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

package ntm.library.arithmetic.matrix;

public final class accelerator_matrix_arithmetic {
  // Element-wise addition.
  // left[m,n], right[m,n] -> result[m,n].
  public static double[] accelerator_matrix_adder(int m, int n, double[] left, double[] right) {
    if (m <= 0 || n <= 0 || left == null || left.length != m * n || right == null || right.length != m * n)
      throw new IllegalArgumentException("Invalid matrix_adder dimensions");
    double[] result = new double[m * n];
    for (int i = 0; i < m; ++i) {
      for (int j = 0; j < n; ++j) {
        result[i * n + j] = (left[i * n + j] + right[i * n + j]);
      }
    }
    return result;
  }

  // Element-wise subtraction.
  // left[m,n], right[m,n] -> result[m,n].
  public static double[] accelerator_matrix_subtractor(int m, int n, double[] left, double[] right) {
    if (m <= 0 || n <= 0 || left == null || left.length != m * n || right == null || right.length != m * n)
      throw new IllegalArgumentException("Invalid matrix_subtractor dimensions");
    double[] result = new double[m * n];
    for (int i = 0; i < m; ++i) {
      for (int j = 0; j < n; ++j) {
        result[i * n + j] = (left[i * n + j] - right[i * n + j]);
      }
    }
    return result;
  }

  // Element-wise multiplication.
  // left[m,n], right[m,n] -> result[m,n].
  public static double[] accelerator_matrix_multiplier(int m, int n, double[] left, double[] right) {
    if (m <= 0 || n <= 0 || left == null || left.length != m * n || right == null || right.length != m * n)
      throw new IllegalArgumentException("Invalid matrix_multiplier dimensions");
    double[] result = new double[m * n];
    for (int i = 0; i < m; ++i) {
      for (int j = 0; j < n; ++j) {
        result[i * n + j] = (left[i * n + j] * right[i * n + j]);
      }
    }
    return result;
  }

  // Element-wise division.
  // left[m,n], right[m,n] -> result[m,n].
  public static double[] accelerator_matrix_divider(int m, int n, double[] left, double[] right) {
    if (m <= 0 || n <= 0 || left == null || left.length != m * n || right == null || right.length != m * n)
      throw new IllegalArgumentException("Invalid matrix_divider dimensions");
    double[] result = new double[m * n];
    for (int i = 0; i < m; ++i) {
      for (int j = 0; j < n; ++j) {
        if (!(right[i * n + j] != 0.0))
          throw new IllegalArgumentException("matrix_divider");
        result[i * n + j] = (left[i * n + j] / right[i * n + j]);
      }
    }
    return result;
  }
}
