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

package ntm.library.math.vector;

public final class accelerator_vector_math {
  // Apply logistic to each element.
  // data[n] -> result[n].
  public static double[] accelerator_vector_logistic_function(int n, double[] data) {
    if (n <= 0 || data == null || data.length != n)
      throw new IllegalArgumentException("Invalid vector_logistic_function dimensions");
    double[] result = new double[n];
    double value;
    double decay;
    double answer;
    for (int i = 0; i < n; ++i) {
      value = data[i];
      decay = Math.exp((-Math.abs(value)));
      if (value < 0.0) {
        answer = (decay / (1.0 + decay));
      } else {
        answer = (1.0 / (1.0 + decay));
      }
      result[i] = answer;
    }
    return result;
  }

  // Apply one plus softplus to each element.
  // data[n] -> result[n].
  public static double[] accelerator_vector_oneplus_function(int n, double[] data) {
    if (n <= 0 || data == null || data.length != n)
      throw new IllegalArgumentException("Invalid vector_oneplus_function dimensions");
    double[] result = new double[n];
    double value;
    double answer;
    for (int i = 0; i < n; ++i) {
      value = data[i];
      answer = (1.0 + Math.log((1.0 + Math.exp((-Math.abs(value))))));
      if (value > 0.0) {
        answer = answer + value;
      }
      result[i] = answer;
    }
    return result;
  }

  // Apply cosh to each element.
  // data[n] -> result[n].
  public static double[] accelerator_vector_cosh_function(int n, double[] data) {
    if (n <= 0 || data == null || data.length != n)
      throw new IllegalArgumentException("Invalid vector_cosh_function dimensions");
    double[] result = new double[n];
    double value;
    double answer;
    for (int i = 0; i < n; ++i) {
      value = data[i];
      answer = Math.cosh(value);
      result[i] = answer;
    }
    return result;
  }

  // Apply sinh to each element.
  // data[n] -> result[n].
  public static double[] accelerator_vector_sinh_function(int n, double[] data) {
    if (n <= 0 || data == null || data.length != n)
      throw new IllegalArgumentException("Invalid vector_sinh_function dimensions");
    double[] result = new double[n];
    double value;
    double answer;
    for (int i = 0; i < n; ++i) {
      value = data[i];
      answer = Math.sinh(value);
      result[i] = answer;
    }
    return result;
  }

  // Apply tanh to each element.
  // data[n] -> result[n].
  public static double[] accelerator_vector_tanh_function(int n, double[] data) {
    if (n <= 0 || data == null || data.length != n)
      throw new IllegalArgumentException("Invalid vector_tanh_function dimensions");
    double[] result = new double[n];
    double value;
    double answer;
    for (int i = 0; i < n; ++i) {
      value = data[i];
      answer = Math.tanh(value);
      result[i] = answer;
    }
    return result;
  }

  // Apply exponentiator to each element.
  // data[n] -> result[n].
  public static double[] accelerator_vector_exponentiator_function(int n, double[] data) {
    if (n <= 0 || data == null || data.length != n)
      throw new IllegalArgumentException("Invalid vector_exponentiator_function dimensions");
    double[] result = new double[n];
    double value;
    double answer;
    for (int i = 0; i < n; ++i) {
      value = data[i];
      answer = Math.exp(value);
      result[i] = answer;
    }
    return result;
  }

  // Apply logarithm to each element.
  // data[n] -> result[n].
  public static double[] accelerator_vector_logarithm_function(int n, double[] data) {
    if (n <= 0 || data == null || data.length != n)
      throw new IllegalArgumentException("Invalid vector_logarithm_function dimensions");
    double[] result = new double[n];
    double value;
    double answer;
    for (int i = 0; i < n; ++i) {
      value = data[i];
      if (!(value > 0.0))
        throw new IllegalArgumentException("vector_logarithm_function");
      answer = Math.log(value);
      result[i] = answer;
    }
    return result;
  }

  // Population mean along the last axis.
  // data[n,q] -> result[n].
  public static double[] accelerator_vector_mean_function(int n, int q, double[] data) {
    if (n <= 0 || q <= 0 || data == null || data.length != n * q)
      throw new IllegalArgumentException("Invalid vector_mean_function dimensions");
    double[] result = new double[n];
    double total;
    for (int i = 0; i < n; ++i) {
      total = 0.0;
      for (int z = 0; z < q; ++z) {
        total = total + data[i * q + z];
      }
      result[i] = (total / (double) q);
    }
    return result;
  }

  // Population standard deviation along the last axis.
  // data[n,q], mean[n] -> result[n].
  public static double[] accelerator_vector_deviation_function(int n, int q, double[] data, double[] mean) {
    if (n <= 0 || q <= 0 || data == null || data.length != n * q || mean == null || mean.length != n)
      throw new IllegalArgumentException("Invalid vector_deviation_function dimensions");
    double[] result = new double[n];
    double total;
    double diff;
    for (int i = 0; i < n; ++i) {
      total = 0.0;
      for (int z = 0; z < q; ++z) {
        diff = (data[i * q + z] - mean[i]);
        total = total + (diff * diff);
      }
      result[i] = Math.sqrt((total / (double) q));
    }
    return result;
  }
}
