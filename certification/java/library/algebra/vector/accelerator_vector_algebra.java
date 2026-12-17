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

package ntm.library.algebra.vector;

public final class accelerator_vector_algebra {
  // Reduce the last axis by product.
  // data[n,q] -> result[n].
  public static double[] accelerator_vector_multiplication(int n, int q, double[] data) {
    if (n <= 0 || q <= 0 || data == null || data.length != n * q)
      throw new IllegalArgumentException("Invalid vector_multiplication dimensions");
    double[] result = new double[n];
    double total;
    for (int i = 0; i < n; ++i) {
      total = 1.0;
      for (int z = 0; z < q; ++z) {
        total = total * data[i * q + z];
      }
      result[i] = total;
    }
    return result;
  }

  // Reduce the last axis by sum.
  // data[n,q] -> result[n].
  public static double[] accelerator_vector_summation(int n, int q, double[] data) {
    if (n <= 0 || q <= 0 || data == null || data.length != n * q)
      throw new IllegalArgumentException("Invalid vector_summation dimensions");
    double[] result = new double[n];
    double total;
    for (int i = 0; i < n; ++i) {
      total = 0.0;
      for (int z = 0; z < q; ++z) {
        total = total + data[i * q + z];
      }
      result[i] = total;
    }
    return result;
  }

  // Causal convolution truncated to the input shape.
  // left[n], right[n] -> result[n].
  public static double[] accelerator_vector_convolution(int n, double[] left, double[] right) {
    if (n <= 0 || left == null || left.length != n || right == null || right.length != n)
      throw new IllegalArgumentException("Invalid vector_convolution dimensions");
    double[] result = new double[n];
    double total;
    for (int i = 0; i < n; ++i) {
      total = 0.0;
      for (int ui = 0; ui < (i + 1); ++ui) {
        total = total + (left[ui] * right[(i - ui)]);
      }
      result[i] = total;
    }
    return result;
  }

  // Accumulate rectangular samples in row-major stream order.
  // data[n], step -> result[n].
  public static double[] accelerator_vector_integration(int n, double[] data, double step) {
    if (n <= 0 || data == null || data.length != n)
      throw new IllegalArgumentException("Invalid vector_integration dimensions");
    double[] result = new double[n];
    double total;
    total = 0.0;
    for (int i = 0; i < n; ++i) {
      total = total + (data[i] * step);
      result[i] = total;
    }
    return result;
  }

  // Backward difference with zero initial sample.
  // data[n], step0 -> result[n].
  public static double[] accelerator_vector_differentiation(int n, double[] data, double step0) {
    if (n <= 0 || data == null || data.length != n)
      throw new IllegalArgumentException("Invalid vector_differentiation dimensions");
    double[] result = new double[n];
    for (int i = 0; i < n; ++i) {
      if (!(step0 != 0.0))
        throw new IllegalArgumentException("vector_differentiation");
      if (i > 0) {
        result[i] = ((data[i] - data[(i - 1)]) / step0);
      }
    }
    return result;
  }

  // Stable prefix softmax in row-major stream order.
  // data[n] -> result[n].
  public static double[] accelerator_vector_softmax(int n, double[] data) {
    if (n <= 0 || data == null || data.length != n)
      throw new IllegalArgumentException("Invalid vector_softmax dimensions");
    double[] result = new double[n];
    double peak;
    double total;
    peak = data[0];
    total = 0.0;
    for (int i = 0; i < n; ++i) {
      if (data[i] > peak) {
        total = total * Math.exp((peak - data[i]));
        peak = data[i];
      }
      result[i] = Math.exp((data[i] - peak));
      total = total + result[i];
      result[i] = result[i] / total;
    }
    return result;
  }

  // Inner product.
  // left[n], right[n] -> scalar.
  public static double accelerator_dot_product(int n, double[] left, double[] right) {
    if (n <= 0 || left == null || left.length != n || right == null || right.length != n)
      throw new IllegalArgumentException("Invalid dot_product dimensions");
    double result;
    result = 0.0;
    for (int i = 0; i < n; ++i) {
      result = result + (left[i] * right[i]);
    }
    return result;
  }

  // Euclidean norm.
  // data[n] -> scalar.
  public static double accelerator_vector_module(int n, double[] data) {
    if (n <= 0 || data == null || data.length != n)
      throw new IllegalArgumentException("Invalid vector_module dimensions");
    double result;
    double total;
    total = 0.0;
    for (int i = 0; i < n; ++i) {
      total = total + (data[i] * data[i]);
    }
    result = Math.sqrt(total);
    return result;
  }

  // Normalized inner product with zero for a zero norm.
  // left[n], right[n] -> scalar.
  public static double accelerator_vector_cosine_similarity(int n, double[] left, double[] right) {
    if (n <= 0 || left == null || left.length != n || right == null || right.length != n)
      throw new IllegalArgumentException("Invalid vector_cosine_similarity dimensions");
    double result;
    double dot;
    double aa;
    double bb;
    dot = 0.0;
    aa = 0.0;
    bb = 0.0;
    for (int i = 0; i < n; ++i) {
      dot = dot + (left[i] * right[i]);
      aa = aa + (left[i] * left[i]);
      bb = bb + (right[i] * right[i]);
    }
    result = 0.0;
    if ((aa > 0.0 && bb > 0.0)) {
      result = ((dot / Math.sqrt(aa)) / Math.sqrt(bb));
    }
    return result;
  }
}
