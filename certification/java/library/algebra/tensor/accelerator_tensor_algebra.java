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

package ntm.library.algebra.tensor;

public final class accelerator_tensor_algebra {
  // Reduce the last axis by product.
  // data[b,m,n,q] -> result[b,m,n].
  public static double[] accelerator_tensor_multiplication(int b, int m, int n, int q, double[] data) {
    if (b <= 0 || m <= 0 || n <= 0 || q <= 0 || data == null || data.length != b * m * n * q)
      throw new IllegalArgumentException("Invalid tensor_multiplication dimensions");
    double[] result = new double[b * m * n];
    double total;
    for (int i = 0; i < b; ++i) {
      for (int j = 0; j < m; ++j) {
        for (int k = 0; k < n; ++k) {
          total = 1.0;
          for (int z = 0; z < q; ++z) {
            total = total * data[((i * m + j) * n + k) * q + z];
          }
          result[(i * m + j) * n + k] = total;
        }
      }
    }
    return result;
  }

  // Reduce the last axis by sum.
  // data[b,m,n,q] -> result[b,m,n].
  public static double[] accelerator_tensor_summation(int b, int m, int n, int q, double[] data) {
    if (b <= 0 || m <= 0 || n <= 0 || q <= 0 || data == null || data.length != b * m * n * q)
      throw new IllegalArgumentException("Invalid tensor_summation dimensions");
    double[] result = new double[b * m * n];
    double total;
    for (int i = 0; i < b; ++i) {
      for (int j = 0; j < m; ++j) {
        for (int k = 0; k < n; ++k) {
          total = 0.0;
          for (int z = 0; z < q; ++z) {
            total = total + data[((i * m + j) * n + k) * q + z];
          }
          result[(i * m + j) * n + k] = total;
        }
      }
    }
    return result;
  }

  // Causal convolution truncated to the input shape.
  // left[b,m,n], right[b,m,n] -> result[b,m,n].
  public static double[] accelerator_tensor_convolution(int b, int m, int n, double[] left, double[] right) {
    if (b <= 0 || m <= 0 || n <= 0 || left == null || left.length != b * m * n || right == null
        || right.length != b * m * n)
      throw new IllegalArgumentException("Invalid tensor_convolution dimensions");
    double[] result = new double[b * m * n];
    double total;
    for (int i = 0; i < b; ++i) {
      for (int j = 0; j < m; ++j) {
        for (int k = 0; k < n; ++k) {
          total = 0.0;
          for (int ui = 0; ui < (i + 1); ++ui) {
            for (int uj = 0; uj < (j + 1); ++uj) {
              for (int uk = 0; uk < (k + 1); ++uk) {
                total = total
                    + (left[(ui * m + uj) * n + uk] * right[(((i - ui)) * m + (j - uj)) * n + (k - uk)]);
              }
            }
          }
          result[(i * m + j) * n + k] = total;
        }
      }
    }
    return result;
  }

  // Accumulate rectangular samples in row-major stream order.
  // data[b,m,n], step -> result[b,m,n].
  public static double[] accelerator_tensor_integration(int b, int m, int n, double[] data, double step) {
    if (b <= 0 || m <= 0 || n <= 0 || data == null || data.length != b * m * n)
      throw new IllegalArgumentException("Invalid tensor_integration dimensions");
    double[] result = new double[b * m * n];
    double total;
    total = 0.0;
    for (int i = 0; i < b; ++i) {
      for (int j = 0; j < m; ++j) {
        for (int k = 0; k < n; ++k) {
          total = total + (data[(i * m + j) * n + k] * step);
          result[(i * m + j) * n + k] = total;
        }
      }
    }
    return result;
  }

  // Backward difference with zero initial sample.
  // data[b,m,n], step0, step1, step2, axis -> result[b,m,n].
  public static double[] accelerator_tensor_differentiation(
      int b, int m, int n, double[] data, double step0, double step1, double step2, int axis) {
    if (b <= 0 || m <= 0 || n <= 0 || data == null || data.length != b * m * n || axis < 0)
      throw new IllegalArgumentException("Invalid tensor_differentiation dimensions");
    double[] result = new double[b * m * n];
    if (!(axis < 3))
      throw new IllegalArgumentException("tensor_differentiation");
    for (int i = 0; i < b; ++i) {
      for (int j = 0; j < m; ++j) {
        for (int k = 0; k < n; ++k) {
          if (axis == 0) {
            if (!(step0 != 0.0))
              throw new IllegalArgumentException("tensor_differentiation");
            if (i > 0) {
              result[(i * m + j) * n + k] =
                  ((data[(i * m + j) * n + k] - data[(((i - 1)) * m + j) * n + k]) / step0);
            }
          }
          if (axis == 1) {
            if (!(step1 != 0.0))
              throw new IllegalArgumentException("tensor_differentiation");
            if (j > 0) {
              result[(i * m + j) * n + k] =
                  ((data[(i * m + j) * n + k] - data[(i * m + (j - 1)) * n + k]) / step1);
            }
          }
          if (axis == 2) {
            if (!(step2 != 0.0))
              throw new IllegalArgumentException("tensor_differentiation");
            if (k > 0) {
              result[(i * m + j) * n + k] =
                  ((data[(i * m + j) * n + k] - data[(i * m + j) * n + (k - 1)]) / step2);
            }
          }
        }
      }
    }
    return result;
  }

  // Stable prefix softmax in row-major stream order.
  // data[b,m,n] -> result[b,m,n].
  public static double[] accelerator_tensor_softmax(int b, int m, int n, double[] data) {
    if (b <= 0 || m <= 0 || n <= 0 || data == null || data.length != b * m * n)
      throw new IllegalArgumentException("Invalid tensor_softmax dimensions");
    double[] result = new double[b * m * n];
    double peak;
    double total;
    peak = data[((0) * m + 0) * n + 0];
    total = 0.0;
    for (int i = 0; i < b; ++i) {
      for (int j = 0; j < m; ++j) {
        for (int k = 0; k < n; ++k) {
          if (data[((i) * m + j) * n + k] > peak) {
            total = total * Math.exp((peak - data[((i) * m + j) * n + k]));
            peak = data[((i) * m + j) * n + k];
          }
          result[((i) * m + j) * n + k] = Math.exp((data[((i) * m + j) * n + k] - peak));
          total = total + result[((i) * m + j) * n + k];
          result[((i) * m + j) * n + k] = result[((i) * m + j) * n + k] / total;
        }
      }
    }
    return result;
  }

  // Swap the final two axes.
  // data[b,m,n] -> result[b,n,m].
  public static double[] accelerator_tensor_transpose(int b, int m, int n, double[] data) {
    if (b <= 0 || m <= 0 || n <= 0 || data == null || data.length != b * m * n)
      throw new IllegalArgumentException("Invalid tensor_transpose dimensions");
    double[] result = new double[b * n * m];
    for (int z = 0; z < b; ++z) {
      for (int i = 0; i < m; ++i) {
        for (int j = 0; j < n; ++j) {
          result[(z * n + j) * m + i] = data[(z * m + i) * n + j];
        }
      }
    }
    return result;
  }

  // Contract the inner matrix dimensions.
  // left[b,m,n], right[b,n,p] -> result[b,m,p].
  public static double[] accelerator_tensor_product(
      int b, int m, int n, int p, double[] left, double[] right) {
    if (b <= 0 || m <= 0 || n <= 0 || p <= 0 || left == null || left.length != b * m * n || right == null
        || right.length != b * n * p)
      throw new IllegalArgumentException("Invalid tensor_product dimensions");
    double[] result = new double[b * m * p];
    double total;
    for (int z = 0; z < b; ++z) {
      for (int i = 0; i < m; ++i) {
        for (int j = 0; j < p; ++j) {
          total = 0.0;
          for (int k = 0; k < n; ++k) {
            total = total + (left[(z * m + i) * n + k] * right[(z * n + k) * p + j]);
          }
          result[(z * m + i) * p + j] = total;
        }
      }
    }
    return result;
  }

  // Gauss-Jordan inverse with partial pivoting.
  // data[b,n,n] -> result[b,n,n].
  public static double[] accelerator_tensor_inverse(int b, int n, double[] data) {
    if (b <= 0 || n <= 0 || data == null || data.length != b * n * n)
      throw new IllegalArgumentException("Invalid tensor_inverse dimensions");
    double[] work = new double[n * n];
    double[] result = new double[b * n * n];
    int pivot;
    double divisor;
    double swap;
    double factor;
    for (int z = 0; z < b; ++z) {
      for (int i = 0; i < n; ++i) {
        for (int j = 0; j < n; ++j) {
          work[i * n + j] = data[(z * n + i) * n + j];
        }
        result[(z * n + i) * n + i] = 1.0;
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
          throw new IllegalArgumentException("tensor_inverse");
        for (int k = 0; k < n; ++k) {
          swap = work[i * n + k];
          work[i * n + k] = work[(pivot) *n + k];
          work[(pivot) *n + k] = swap;
          swap = result[(z * n + i) * n + k];
          result[(z * n + i) * n + k] = result[(z * n + pivot) * n + k];
          result[(z * n + pivot) * n + k] = swap;
          work[i * n + k] = work[i * n + k] / divisor;
          result[(z * n + i) * n + k] = result[(z * n + i) * n + k] / divisor;
        }
        for (int j = 0; j < n; ++j) {
          if (j != i) {
            factor = work[j * n + i];
            for (int k = 0; k < n; ++k) {
              work[j * n + k] = work[j * n + k] - (factor * work[i * n + k]);
              result[(z * n + j) * n + k] =
                  result[(z * n + j) * n + k] - (factor * result[(z * n + i) * n + k]);
            }
          }
        }
      }
    }
    return result;
  }

  // Apply one matrix per batch to one vector per batch.
  // weights[b,m,n], data[b,n] -> result[b,m].
  public static double[] accelerator_tensor_matrix_product(
      int b, int m, int n, double[] weights, double[] data) {
    if (b <= 0 || m <= 0 || n <= 0 || weights == null || weights.length != b * m * n || data == null
        || data.length != b * n)
      throw new IllegalArgumentException("Invalid tensor_matrix_product dimensions");
    double[] result = new double[b * m];
    double total;
    for (int i = 0; i < b; ++i) {
      for (int j = 0; j < m; ++j) {
        total = 0.0;
        for (int k = 0; k < n; ++k) {
          total = total + (weights[(i * m + j) * n + k] * data[i * n + k]);
        }
        result[i * m + j] = total;
      }
    }
    return result;
  }

  // Sum causal tensor and matrix convolutions over depth.
  // weights[b,m,n], data[b,m] -> result[b,m].
  public static double[] accelerator_tensor_matrix_convolution(
      int b, int m, int n, double[] weights, double[] data) {
    if (b <= 0 || m <= 0 || n <= 0 || weights == null || weights.length != b * m * n || data == null
        || data.length != b * m)
      throw new IllegalArgumentException("Invalid tensor_matrix_convolution dimensions");
    double[] result = new double[b * m];
    double total;
    for (int i = 0; i < b; ++i) {
      for (int j = 0; j < m; ++j) {
        total = 0.0;
        for (int k = 0; k < n; ++k) {
          for (int l = 0; l < (i + 1); ++l) {
            for (int u = 0; u < (j + 1); ++u) {
              for (int v = 0; v < (k + 1); ++v) {
                total = total + (weights[(l * m + u) * n + v] * data[((i - l)) * m + (j - u)]);
              }
            }
          }
        }
        result[i * m + j] = total;
      }
    }
    return result;
  }
}
