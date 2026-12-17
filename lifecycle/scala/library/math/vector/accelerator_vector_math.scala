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

package ntm.math.vector

object accelerator_vector_math {
  // Apply logistic to each element.
  // data[n] -> result[n].
  def accelerator_vector_logistic_function(n: Int, data: Array[Double]): Array[Double] = {
    require(!(n <= 0 || data.length != n), "Invalid vector_logistic_function dimensions")
    val result = new Array[Double](n)
    var value: Double = 0.0
    var decay: Double = 0.0
    var answer: Double = 0.0
    for (i <- 0 until n) {
      value = data(i)
      decay = scala.math.exp((-scala.math.abs(value)))
      if (value < 0.0) {
        answer = decay / (1.0 + decay)
      } else {
        answer = 1.0 / (1.0 + decay)
      }
      result(i) = answer
    }
    result
  }

  // Apply one plus softplus to each element.
  // data[n] -> result[n].
  def accelerator_vector_oneplus_function(n: Int, data: Array[Double]): Array[Double] = {
    require(!(n <= 0 || data.length != n), "Invalid vector_oneplus_function dimensions")
    val result = new Array[Double](n)
    var value: Double = 0.0
    var answer: Double = 0.0
    for (i <- 0 until n) {
      value = data(i)
      answer = 1.0 + scala.math.log((1.0 + scala.math.exp((-scala.math.abs(value)))))
      if (value > 0.0) {
        answer = answer + value
      }
      result(i) = answer
    }
    result
  }

  // Apply cosh to each element.
  // data[n] -> result[n].
  def accelerator_vector_cosh_function(n: Int, data: Array[Double]): Array[Double] = {
    require(!(n <= 0 || data.length != n), "Invalid vector_cosh_function dimensions")
    val result = new Array[Double](n)
    var value: Double = 0.0
    var answer: Double = 0.0
    for (i <- 0 until n) {
      value = data(i)
      answer = scala.math.cosh(value)
      result(i) = answer
    }
    result
  }

  // Apply sinh to each element.
  // data[n] -> result[n].
  def accelerator_vector_sinh_function(n: Int, data: Array[Double]): Array[Double] = {
    require(!(n <= 0 || data.length != n), "Invalid vector_sinh_function dimensions")
    val result = new Array[Double](n)
    var value: Double = 0.0
    var answer: Double = 0.0
    for (i <- 0 until n) {
      value = data(i)
      answer = scala.math.sinh(value)
      result(i) = answer
    }
    result
  }

  // Apply tanh to each element.
  // data[n] -> result[n].
  def accelerator_vector_tanh_function(n: Int, data: Array[Double]): Array[Double] = {
    require(!(n <= 0 || data.length != n), "Invalid vector_tanh_function dimensions")
    val result = new Array[Double](n)
    var value: Double = 0.0
    var answer: Double = 0.0
    for (i <- 0 until n) {
      value = data(i)
      answer = scala.math.tanh(value)
      result(i) = answer
    }
    result
  }

  // Apply exponentiator to each element.
  // data[n] -> result[n].
  def accelerator_vector_exponentiator_function(n: Int, data: Array[Double]): Array[Double] = {
    require(!(n <= 0 || data.length != n), "Invalid vector_exponentiator_function dimensions")
    val result = new Array[Double](n)
    var value: Double = 0.0
    var answer: Double = 0.0
    for (i <- 0 until n) {
      value = data(i)
      answer = scala.math.exp(value)
      result(i) = answer
    }
    result
  }

  // Apply logarithm to each element.
  // data[n] -> result[n].
  def accelerator_vector_logarithm_function(n: Int, data: Array[Double]): Array[Double] = {
    require(!(n <= 0 || data.length != n), "Invalid vector_logarithm_function dimensions")
    val result = new Array[Double](n)
    var value: Double = 0.0
    var answer: Double = 0.0
    for (i <- 0 until n) {
      value = data(i)
      require(value > 0.0, "vector_logarithm_function")
      answer = scala.math.log(value)
      result(i) = answer
    }
    result
  }

  // Population mean along the last axis.
  // data[n,q] -> result[n].
  def accelerator_vector_mean_function(n: Int, q: Int, data: Array[Double]): Array[Double] = {
    require(!(n <= 0 || q <= 0 || data.length != n * q), "Invalid vector_mean_function dimensions")
    val result = new Array[Double](n)
    var total: Double = 0.0
    for (i <- 0 until n) {
      total = 0.0
      for (z <- 0 until q) {
        total = total + data((i) * q + z)
      }
      result(i) = total / q.toDouble
    }
    result
  }

  // Population standard deviation along the last axis.
  // data[n,q], mean[n] -> result[n].
  def accelerator_vector_deviation_function(n: Int, q: Int, data: Array[Double], mean: Array[Double]): Array[Double] = {
    require(!(n <= 0 || q <= 0 || data.length != n * q || mean.length != n), "Invalid vector_deviation_function dimensions")
    val result = new Array[Double](n)
    var total: Double = 0.0
    var diff: Double = 0.0
    for (i <- 0 until n) {
      total = 0.0
      for (z <- 0 until q) {
        diff = data((i) * q + z) - mean(i)
        total = total + (diff * diff)
      }
      result(i) = scala.math.sqrt((total / q.toDouble))
    }
    result
  }
}
