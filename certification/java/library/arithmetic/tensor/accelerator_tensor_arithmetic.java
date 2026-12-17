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

package ntm.library.arithmetic.tensor;

public final class accelerator_tensor_arithmetic {
  // Element-wise addition.
  // left[b,m,n], right[b,m,n] -> result[b,m,n].
  public static double[] accelerator_tensor_adder(int b, int m, int n, double[] left, double[] right) {
    if (b <= 0 || m <= 0 || n <= 0 || left == null || left.length != b * m * n || right == null
        || right.length != b * m * n)
      throw new IllegalArgumentException("Invalid tensor_adder dimensions");
    double[] result = new double[b * m * n];
    for (int i = 0; i < b; ++i) {
      for (int j = 0; j < m; ++j) {
        for (int k = 0; k < n; ++k) {
          result[(i * m + j) * n + k] = (left[(i * m + j) * n + k] + right[(i * m + j) * n + k]);
        }
      }
    }
    return result;
  }

  // Element-wise subtraction.
  // left[b,m,n], right[b,m,n] -> result[b,m,n].
  public static double[] accelerator_tensor_subtractor(int b, int m, int n, double[] left, double[] right) {
    if (b <= 0 || m <= 0 || n <= 0 || left == null || left.length != b * m * n || right == null
        || right.length != b * m * n)
      throw new IllegalArgumentException("Invalid tensor_subtractor dimensions");
    double[] result = new double[b * m * n];
    for (int i = 0; i < b; ++i) {
      for (int j = 0; j < m; ++j) {
        for (int k = 0; k < n; ++k) {
          result[(i * m + j) * n + k] = (left[(i * m + j) * n + k] - right[(i * m + j) * n + k]);
        }
      }
    }
    return result;
  }

  // Element-wise multiplication.
  // left[b,m,n], right[b,m,n] -> result[b,m,n].
  public static double[] accelerator_tensor_multiplier(int b, int m, int n, double[] left, double[] right) {
    if (b <= 0 || m <= 0 || n <= 0 || left == null || left.length != b * m * n || right == null
        || right.length != b * m * n)
      throw new IllegalArgumentException("Invalid tensor_multiplier dimensions");
    double[] result = new double[b * m * n];
    for (int i = 0; i < b; ++i) {
      for (int j = 0; j < m; ++j) {
        for (int k = 0; k < n; ++k) {
          result[(i * m + j) * n + k] = (left[(i * m + j) * n + k] * right[(i * m + j) * n + k]);
        }
      }
    }
    return result;
  }

  // Element-wise division.
  // left[b,m,n], right[b,m,n] -> result[b,m,n].
  public static double[] accelerator_tensor_divider(int b, int m, int n, double[] left, double[] right) {
    if (b <= 0 || m <= 0 || n <= 0 || left == null || left.length != b * m * n || right == null
        || right.length != b * m * n)
      throw new IllegalArgumentException("Invalid tensor_divider dimensions");
    double[] result = new double[b * m * n];
    for (int i = 0; i < b; ++i) {
      for (int j = 0; j < m; ++j) {
        for (int k = 0; k < n; ++k) {
          if (!(right[(i * m + j) * n + k] != 0.0))
            throw new IllegalArgumentException("tensor_divider");
          result[(i * m + j) * n + k] = (left[(i * m + j) * n + k] / right[(i * m + j) * n + k]);
        }
      }
    }
    return result;
  }
}
