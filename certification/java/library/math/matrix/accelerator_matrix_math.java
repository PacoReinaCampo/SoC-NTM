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

package ntm.library.math.matrix;

public final class accelerator_matrix_math {
  // Apply logistic to each element.
  // data[m,n] -> result[m,n].
  public static double[] accelerator_matrix_logistic_function(int m, int n, double[] data) {
    if (m <= 0 || n <= 0 || data == null || data.length != m * n)
      throw new IllegalArgumentException("Invalid matrix_logistic_function dimensions");
    double[] result = new double[m * n];
    double value;
    double decay;
    double answer;
    for (int i = 0; i < m; ++i) {
      for (int j = 0; j < n; ++j) {
        value = data[i * n + j];
        decay = Math.exp((-Math.abs(value)));
        if (value < 0.0) {
          answer = (decay / (1.0 + decay));
        } else {
          answer = (1.0 / (1.0 + decay));
        }
        result[i * n + j] = answer;
      }
    }
    return result;
  }

  // Apply one plus softplus to each element.
  // data[m,n] -> result[m,n].
  public static double[] accelerator_matrix_oneplus_function(int m, int n, double[] data) {
    if (m <= 0 || n <= 0 || data == null || data.length != m * n)
      throw new IllegalArgumentException("Invalid matrix_oneplus_function dimensions");
    double[] result = new double[m * n];
    double value;
    double answer;
    for (int i = 0; i < m; ++i) {
      for (int j = 0; j < n; ++j) {
        value = data[i * n + j];
        answer = (1.0 + Math.log((1.0 + Math.exp((-Math.abs(value))))));
        if (value > 0.0) {
          answer = answer + value;
        }
        result[i * n + j] = answer;
      }
    }
    return result;
  }

  // Apply cosh to each element.
  // data[m,n] -> result[m,n].
  public static double[] accelerator_matrix_cosh_function(int m, int n, double[] data) {
    if (m <= 0 || n <= 0 || data == null || data.length != m * n)
      throw new IllegalArgumentException("Invalid matrix_cosh_function dimensions");
    double[] result = new double[m * n];
    double value;
    double answer;
    for (int i = 0; i < m; ++i) {
      for (int j = 0; j < n; ++j) {
        value = data[i * n + j];
        answer = Math.cosh(value);
        result[i * n + j] = answer;
      }
    }
    return result;
  }

  // Apply sinh to each element.
  // data[m,n] -> result[m,n].
  public static double[] accelerator_matrix_sinh_function(int m, int n, double[] data) {
    if (m <= 0 || n <= 0 || data == null || data.length != m * n)
      throw new IllegalArgumentException("Invalid matrix_sinh_function dimensions");
    double[] result = new double[m * n];
    double value;
    double answer;
    for (int i = 0; i < m; ++i) {
      for (int j = 0; j < n; ++j) {
        value = data[i * n + j];
        answer = Math.sinh(value);
        result[i * n + j] = answer;
      }
    }
    return result;
  }

  // Apply tanh to each element.
  // data[m,n] -> result[m,n].
  public static double[] accelerator_matrix_tanh_function(int m, int n, double[] data) {
    if (m <= 0 || n <= 0 || data == null || data.length != m * n)
      throw new IllegalArgumentException("Invalid matrix_tanh_function dimensions");
    double[] result = new double[m * n];
    double value;
    double answer;
    for (int i = 0; i < m; ++i) {
      for (int j = 0; j < n; ++j) {
        value = data[i * n + j];
        answer = Math.tanh(value);
        result[i * n + j] = answer;
      }
    }
    return result;
  }

  // Apply exponentiator to each element.
  // data[m,n] -> result[m,n].
  public static double[] accelerator_matrix_exponentiator_function(int m, int n, double[] data) {
    if (m <= 0 || n <= 0 || data == null || data.length != m * n)
      throw new IllegalArgumentException("Invalid matrix_exponentiator_function dimensions");
    double[] result = new double[m * n];
    double value;
    double answer;
    for (int i = 0; i < m; ++i) {
      for (int j = 0; j < n; ++j) {
        value = data[i * n + j];
        answer = Math.exp(value);
        result[i * n + j] = answer;
      }
    }
    return result;
  }

  // Apply logarithm to each element.
  // data[m,n] -> result[m,n].
  public static double[] accelerator_matrix_logarithm_function(int m, int n, double[] data) {
    if (m <= 0 || n <= 0 || data == null || data.length != m * n)
      throw new IllegalArgumentException("Invalid matrix_logarithm_function dimensions");
    double[] result = new double[m * n];
    double value;
    double answer;
    for (int i = 0; i < m; ++i) {
      for (int j = 0; j < n; ++j) {
        value = data[i * n + j];
        if (!(value > 0.0))
          throw new IllegalArgumentException("matrix_logarithm_function");
        answer = Math.log(value);
        result[i * n + j] = answer;
      }
    }
    return result;
  }

  // Population mean along the last axis.
  // data[m,n,q] -> result[m,n].
  public static double[] accelerator_matrix_mean_function(int m, int n, int q, double[] data) {
    if (m <= 0 || n <= 0 || q <= 0 || data == null || data.length != m * n * q)
      throw new IllegalArgumentException("Invalid matrix_mean_function dimensions");
    double[] result = new double[m * n];
    double total;
    for (int i = 0; i < m; ++i) {
      for (int j = 0; j < n; ++j) {
        total = 0.0;
        for (int z = 0; z < q; ++z) {
          total = total + data[(i * n + j) * q + z];
        }
        result[i * n + j] = (total / (double) q);
      }
    }
    return result;
  }

  // Population standard deviation along the last axis.
  // data[m,n,q], mean[m,n] -> result[m,n].
  public static double[] accelerator_matrix_deviation_function(
      int m, int n, int q, double[] data, double[] mean) {
    if (m <= 0 || n <= 0 || q <= 0 || data == null || data.length != m * n * q || mean == null
        || mean.length != m * n)
      throw new IllegalArgumentException("Invalid matrix_deviation_function dimensions");
    double[] result = new double[m * n];
    double total;
    double diff;
    for (int i = 0; i < m; ++i) {
      for (int j = 0; j < n; ++j) {
        total = 0.0;
        for (int z = 0; z < q; ++z) {
          diff = (data[(i * n + j) * q + z] - mean[i * n + j]);
          total = total + (diff * diff);
        }
        result[i * n + j] = Math.sqrt((total / (double) q));
      }
    }
    return result;
  }
}
