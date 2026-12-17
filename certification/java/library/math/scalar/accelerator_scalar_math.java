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

package ntm.library.math.scalar;

public final class accelerator_scalar_math {
  // Apply logistic to each element.
  // data -> scalar.
  public static double accelerator_scalar_logistic_function(double data) {
    double result;
    double value;
    double decay;
    double answer;
    value = data;
    decay = Math.exp((-Math.abs(value)));
    if (value < 0.0) {
      answer = (decay / (1.0 + decay));
    } else {
      answer = (1.0 / (1.0 + decay));
    }
    result = answer;
    return result;
  }

  // Apply one plus softplus to each element.
  // data -> scalar.
  public static double accelerator_scalar_oneplus_function(double data) {
    double result;
    double value;
    double answer;
    value = data;
    answer = (1.0 + Math.log((1.0 + Math.exp((-Math.abs(value))))));
    if (value > 0.0) {
      answer = answer + value;
    }
    result = answer;
    return result;
  }

  // Apply cosh to each element.
  // data -> scalar.
  public static double accelerator_scalar_cosh_function(double data) {
    double result;
    double value;
    double answer;
    value = data;
    answer = Math.cosh(value);
    result = answer;
    return result;
  }

  // Apply sinh to each element.
  // data -> scalar.
  public static double accelerator_scalar_sinh_function(double data) {
    double result;
    double value;
    double answer;
    value = data;
    answer = Math.sinh(value);
    result = answer;
    return result;
  }

  // Apply tanh to each element.
  // data -> scalar.
  public static double accelerator_scalar_tanh_function(double data) {
    double result;
    double value;
    double answer;
    value = data;
    answer = Math.tanh(value);
    result = answer;
    return result;
  }

  // Apply exponentiator to each element.
  // data -> scalar.
  public static double accelerator_scalar_exponentiator_function(double data) {
    double result;
    double value;
    double answer;
    value = data;
    answer = Math.exp(value);
    result = answer;
    return result;
  }

  // Apply logarithm to each element.
  // data -> scalar.
  public static double accelerator_scalar_logarithm_function(double data) {
    double result;
    double value;
    double answer;
    value = data;
    if (!(value > 0.0))
      throw new IllegalArgumentException("scalar_logarithm_function");
    answer = Math.log(value);
    result = answer;
    return result;
  }

  // Population mean along the last axis.
  // data[q] -> scalar.
  public static double accelerator_scalar_mean_function(int q, double[] data) {
    if (q <= 0 || data == null || data.length != q)
      throw new IllegalArgumentException("Invalid scalar_mean_function dimensions");
    double result;
    double total;
    total = 0.0;
    for (int z = 0; z < q; ++z) {
      total = total + data[z];
    }
    result = (total / (double) q);
    return result;
  }

  // Population standard deviation along the last axis.
  // data[q], mean -> scalar.
  public static double accelerator_scalar_deviation_function(int q, double[] data, double mean) {
    if (q <= 0 || data == null || data.length != q)
      throw new IllegalArgumentException("Invalid scalar_deviation_function dimensions");
    double result;
    double total;
    double diff;
    total = 0.0;
    for (int z = 0; z < q; ++z) {
      diff = (data[z] - mean);
      total = total + (diff * diff);
    }
    result = Math.sqrt((total / (double) q));
    return result;
  }
}
