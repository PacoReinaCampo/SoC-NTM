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

package ntm.library.algebra.matrix;

public final class accelerator_matrix_algebra {
  // Reduce the last axis by product.
  // data[m,n,q] -> result[m,n].
  public static double[] accelerator_matrix_multiplication(int m, int n, int q, double[] data) {
    if (m <= 0 || n <= 0 || q <= 0 || data == null || data.length != m * n * q)
      throw new IllegalArgumentException("Invalid matrix_multiplication dimensions");
    double[] result = new double[m * n];
    double total;
    for (int i = 0; i < m; ++i) {
      for (int j = 0; j < n; ++j) {
        total = 1.0;
        for (int z = 0; z < q; ++z) {
          total = total * data[(i * n + j) * q + z];
        }
        result[i * n + j] = total;
      }
    }
    return result;
  }

  // Reduce the last axis by sum.
  // data[m,n,q] -> result[m,n].
  public static double[] accelerator_matrix_summation(int m, int n, int q, double[] data) {
    if (m <= 0 || n <= 0 || q <= 0 || data == null || data.length != m * n * q)
      throw new IllegalArgumentException("Invalid matrix_summation dimensions");
    double[] result = new double[m * n];
    double total;
    for (int i = 0; i < m; ++i) {
      for (int j = 0; j < n; ++j) {
        total = 0.0;
        for (int z = 0; z < q; ++z) {
          total = total + data[(i * n + j) * q + z];
        }
        result[i * n + j] = total;
      }
    }
    return result;
  }

  // Causal convolution truncated to the input shape.
  // left[m,n], right[m,n] -> result[m,n].
  public static double[] accelerator_matrix_convolution(int m, int n, double[] left, double[] right) {
    if (m <= 0 || n <= 0 || left == null || left.length != m * n || right == null || right.length != m * n)
      throw new IllegalArgumentException("Invalid matrix_convolution dimensions");
    double[] result = new double[m * n];
    double total;
    for (int i = 0; i < m; ++i) {
      for (int j = 0; j < n; ++j) {
        total = 0.0;
        for (int ui = 0; ui < (i + 1); ++ui) {
          for (int uj = 0; uj < (j + 1); ++uj) {
            total = total + (left[ui * n + uj] * right[((i - ui)) * n + (j - uj)]);
          }
        }
        result[i * n + j] = total;
      }
    }
    return result;
  }

  // Accumulate rectangular samples in row-major stream order.
  // data[m,n], step -> result[m,n].
  public static double[] accelerator_matrix_integration(int m, int n, double[] data, double step) {
    if (m <= 0 || n <= 0 || data == null || data.length != m * n)
      throw new IllegalArgumentException("Invalid matrix_integration dimensions");
    double[] result = new double[m * n];
    double total;
    total = 0.0;
    for (int i = 0; i < m; ++i) {
      for (int j = 0; j < n; ++j) {
        total = total + (data[i * n + j] * step);
        result[i * n + j] = total;
      }
    }
    return result;
  }

  // Backward difference with zero initial sample.
  // data[m,n], step0, step1, axis -> result[m,n].
  public static double[] accelerator_matrix_differentiation(
      int m, int n, double[] data, double step0, double step1, int axis) {
    if (m <= 0 || n <= 0 || data == null || data.length != m * n || axis < 0)
      throw new IllegalArgumentException("Invalid matrix_differentiation dimensions");
    double[] result = new double[m * n];
    if (!(axis < 2))
      throw new IllegalArgumentException("matrix_differentiation");
    for (int i = 0; i < m; ++i) {
      for (int j = 0; j < n; ++j) {
        if (axis == 0) {
          if (!(step0 != 0.0))
            throw new IllegalArgumentException("matrix_differentiation");
          if (i > 0) {
            result[i * n + j] = ((data[i * n + j] - data[((i - 1)) * n + j]) / step0);
          }
        }
        if (axis == 1) {
          if (!(step1 != 0.0))
            throw new IllegalArgumentException("matrix_differentiation");
          if (j > 0) {
            result[i * n + j] = ((data[i * n + j] - data[i * n + (j - 1)]) / step1);
          }
        }
      }
    }
    return result;
  }

  // Stable prefix softmax in row-major stream order.
  // data[m,n] -> result[m,n].
  public static double[] accelerator_matrix_softmax(int m, int n, double[] data) {
    if (m <= 0 || n <= 0 || data == null || data.length != m * n)
      throw new IllegalArgumentException("Invalid matrix_softmax dimensions");
    double[] result = new double[m * n];
    double peak;
    double total;
    peak = data[(0) * n + 0];
    total = 0.0;
    for (int i = 0; i < m; ++i) {
      for (int j = 0; j < n; ++j) {
        if (data[(i) * n + j] > peak) {
          total = total * Math.exp((peak - data[(i) * n + j]));
          peak = data[(i) * n + j];
        }
        result[(i) * n + j] = Math.exp((data[(i) * n + j] - peak));
        total = total + result[(i) * n + j];
        result[(i) * n + j] = result[(i) * n + j] / total;
      }
    }
    return result;
  }

  // Swap the final two axes.
  // data[m,n] -> result[n,m].
  public static double[] accelerator_matrix_transpose(int m, int n, double[] data) {
    if (m <= 0 || n <= 0 || data == null || data.length != m * n)
      throw new IllegalArgumentException("Invalid matrix_transpose dimensions");
    double[] result = new double[n * m];
    for (int i = 0; i < m; ++i) {
      for (int j = 0; j < n; ++j) {
        result[j * m + i] = data[i * n + j];
      }
    }
    return result;
  }

  // Contract the inner matrix dimensions.
  // left[m,n], right[n,p] -> result[m,p].
  public static double[] accelerator_matrix_product(int m, int n, int p, double[] left, double[] right) {
    if (m <= 0 || n <= 0 || p <= 0 || left == null || left.length != m * n || right == null
        || right.length != n * p)
      throw new IllegalArgumentException("Invalid matrix_product dimensions");
    double[] result = new double[m * p];
    double total;
    for (int i = 0; i < m; ++i) {
      for (int j = 0; j < p; ++j) {
        total = 0.0;
        for (int k = 0; k < n; ++k) {
          total = total + (left[i * n + k] * right[k * p + j]);
        }
        result[i * p + j] = total;
      }
    }
    return result;
  }

  // Gauss-Jordan inverse with partial pivoting.
  // data[n,n] -> result[n,n].
  public static double[] accelerator_matrix_inverse(int n, double[] data) {
    if (n <= 0 || data == null || data.length != n * n)
      throw new IllegalArgumentException("Invalid matrix_inverse dimensions");
    double[] work = new double[n * n];
    double[] result = new double[n * n];
    int pivot;
    double divisor;
    double swap;
    double factor;
    for (int i = 0; i < n; ++i) {
      for (int j = 0; j < n; ++j) {
        work[i * n + j] = data[i * n + j];
      }
      result[i * n + i] = 1.0;
    }
    for (int i = 0; i < n; ++i) {
      pivot = i;
      for (int j = (i + 1); j < n; ++j) {
        if (Math.abs(work[j * n + i]) > Math.abs(work[(pivot) *n + i])) {
          pivot = j;
        }
      }
      divisor = work[(pivot) *n + i];
      if (!(divisor != 0.0))
        throw new IllegalArgumentException("matrix_inverse");
      for (int k = 0; k < n; ++k) {
        swap = work[i * n + k];
        work[i * n + k] = work[(pivot) *n + k];
        work[(pivot) *n + k] = swap;
        swap = result[i * n + k];
        result[i * n + k] = result[(pivot) *n + k];
        result[(pivot) *n + k] = swap;
        work[i * n + k] = work[i * n + k] / divisor;
        result[i * n + k] = result[i * n + k] / divisor;
      }
      for (int j = 0; j < n; ++j) {
        if (j != i) {
          factor = work[j * n + i];
          for (int k = 0; k < n; ++k) {
            work[j * n + k] = work[j * n + k] - (factor * work[i * n + k]);
            result[j * n + k] = result[j * n + k] - (factor * result[i * n + k]);
          }
        }
      }
    }
    return result;
  }

  // Outer product of two vectors.
  // left[m], right[n] -> result[m,n].
  public static double[] accelerator_transpose_vector_product(int m, int n, double[] left, double[] right) {
    if (m <= 0 || n <= 0 || left == null || left.length != m || right == null || right.length != n)
      throw new IllegalArgumentException("Invalid transpose_vector_product dimensions");
    double[] result = new double[m * n];
    for (int i = 0; i < m; ++i) {
      for (int j = 0; j < n; ++j) {
        result[i * n + j] = (left[i] * right[j]);
      }
    }
    return result;
  }

  // Matrix by column vector.
  // weights[m,n], data[n] -> result[m].
  public static double[] accelerator_matrix_vector_product(int m, int n, double[] weights, double[] data) {
    if (m <= 0 || n <= 0 || weights == null || weights.length != m * n || data == null || data.length != n)
      throw new IllegalArgumentException("Invalid matrix_vector_product dimensions");
    double[] result = new double[m];
    double total;
    for (int i = 0; i < m; ++i) {
      total = 0.0;
      for (int j = 0; j < n; ++j) {
        total = total + (weights[i * n + j] * data[j]);
      }
      result[i] = total;
    }
    return result;
  }

  // Sum causal matrix and vector convolutions over columns.
  // weights[m,n], data[n] -> result[m].
  public static double[] accelerator_matrix_vector_convolution(
      int m, int n, double[] weights, double[] data) {
    if (m <= 0 || n <= 0 || weights == null || weights.length != m * n || data == null || data.length != n)
      throw new IllegalArgumentException("Invalid matrix_vector_convolution dimensions");
    double[] result = new double[m];
    double total;
    for (int i = 0; i < m; ++i) {
      total = 0.0;
      for (int j = 0; j < n; ++j) {
        for (int k = 0; k < (i + 1); ++k) {
          for (int l = 0; l < (j + 1); ++l) {
            total = total + (weights[k * n + l] * data[(j - l)]);
          }
        }
      }
      result[i] = total;
    }
    return result;
  }
}
