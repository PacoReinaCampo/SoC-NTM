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

package ntm.math.matrix

object accelerator_matrix_math {
  // Apply logistic to each element.
  // data[m,n] -> result[m,n].
  def accelerator_matrix_logistic_function(m: Int, n: Int, data: Array[Double]): Array[Double] = {
    require(!(m <= 0 || n <= 0 || data.length != m * n), "Invalid matrix_logistic_function dimensions")
    val result = new Array[Double](m * n)
    var value: Double = 0.0
    var decay: Double = 0.0
    var answer: Double = 0.0
    for (i <- 0 until m) {
      for (j <- 0 until n) {
        value = data((i) * n + j)
        decay = scala.math.exp((-scala.math.abs(value)))
        if (value < 0.0) {
          answer = decay / (1.0 + decay)
        } else {
          answer = 1.0 / (1.0 + decay)
        }
        result((i) * n + j) = answer
      }
    }
    result
  }

  // Apply one plus softplus to each element.
  // data[m,n] -> result[m,n].
  def accelerator_matrix_oneplus_function(m: Int, n: Int, data: Array[Double]): Array[Double] = {
    require(!(m <= 0 || n <= 0 || data.length != m * n), "Invalid matrix_oneplus_function dimensions")
    val result = new Array[Double](m * n)
    var value: Double = 0.0
    var answer: Double = 0.0
    for (i <- 0 until m) {
      for (j <- 0 until n) {
        value = data((i) * n + j)
        answer = 1.0 + scala.math.log((1.0 + scala.math.exp((-scala.math.abs(value)))))
        if (value > 0.0) {
          answer = answer + value
        }
        result((i) * n + j) = answer
      }
    }
    result
  }

  // Apply cosh to each element.
  // data[m,n] -> result[m,n].
  def accelerator_matrix_cosh_function(m: Int, n: Int, data: Array[Double]): Array[Double] = {
    require(!(m <= 0 || n <= 0 || data.length != m * n), "Invalid matrix_cosh_function dimensions")
    val result = new Array[Double](m * n)
    var value: Double = 0.0
    var answer: Double = 0.0
    for (i <- 0 until m) {
      for (j <- 0 until n) {
        value = data((i) * n + j)
        answer = scala.math.cosh(value)
        result((i) * n + j) = answer
      }
    }
    result
  }

  // Apply sinh to each element.
  // data[m,n] -> result[m,n].
  def accelerator_matrix_sinh_function(m: Int, n: Int, data: Array[Double]): Array[Double] = {
    require(!(m <= 0 || n <= 0 || data.length != m * n), "Invalid matrix_sinh_function dimensions")
    val result = new Array[Double](m * n)
    var value: Double = 0.0
    var answer: Double = 0.0
    for (i <- 0 until m) {
      for (j <- 0 until n) {
        value = data((i) * n + j)
        answer = scala.math.sinh(value)
        result((i) * n + j) = answer
      }
    }
    result
  }

  // Apply tanh to each element.
  // data[m,n] -> result[m,n].
  def accelerator_matrix_tanh_function(m: Int, n: Int, data: Array[Double]): Array[Double] = {
    require(!(m <= 0 || n <= 0 || data.length != m * n), "Invalid matrix_tanh_function dimensions")
    val result = new Array[Double](m * n)
    var value: Double = 0.0
    var answer: Double = 0.0
    for (i <- 0 until m) {
      for (j <- 0 until n) {
        value = data((i) * n + j)
        answer = scala.math.tanh(value)
        result((i) * n + j) = answer
      }
    }
    result
  }

  // Apply exponentiator to each element.
  // data[m,n] -> result[m,n].
  def accelerator_matrix_exponentiator_function(m: Int, n: Int, data: Array[Double]): Array[Double] = {
    require(!(m <= 0 || n <= 0 || data.length != m * n), "Invalid matrix_exponentiator_function dimensions")
    val result = new Array[Double](m * n)
    var value: Double = 0.0
    var answer: Double = 0.0
    for (i <- 0 until m) {
      for (j <- 0 until n) {
        value = data((i) * n + j)
        answer = scala.math.exp(value)
        result((i) * n + j) = answer
      }
    }
    result
  }

  // Apply logarithm to each element.
  // data[m,n] -> result[m,n].
  def accelerator_matrix_logarithm_function(m: Int, n: Int, data: Array[Double]): Array[Double] = {
    require(!(m <= 0 || n <= 0 || data.length != m * n), "Invalid matrix_logarithm_function dimensions")
    val result = new Array[Double](m * n)
    var value: Double = 0.0
    var answer: Double = 0.0
    for (i <- 0 until m) {
      for (j <- 0 until n) {
        value = data((i) * n + j)
        require(value > 0.0, "matrix_logarithm_function")
        answer = scala.math.log(value)
        result((i) * n + j) = answer
      }
    }
    result
  }

  // Population mean along the last axis.
  // data[m,n,q] -> result[m,n].
  def accelerator_matrix_mean_function(m: Int, n: Int, q: Int, data: Array[Double]): Array[Double] = {
    require(!(m <= 0 || n <= 0 || q <= 0 || data.length != m * n * q), "Invalid matrix_mean_function dimensions")
    val result = new Array[Double](m * n)
    var total: Double = 0.0
    for (i <- 0 until m) {
      for (j <- 0 until n) {
        total = 0.0
        for (z <- 0 until q) {
          total = total + data(((i) * n + j) * q + z)
        }
        result((i) * n + j) = total / q.toDouble
      }
    }
    result
  }

  // Population standard deviation along the last axis.
  // data[m,n,q], mean[m,n] -> result[m,n].
  def accelerator_matrix_deviation_function(m: Int, n: Int, q: Int, data: Array[Double], mean: Array[Double]): Array[Double] = {
    require(!(m <= 0 || n <= 0 || q <= 0 || data.length != m * n * q || mean.length != m * n), "Invalid matrix_deviation_function dimensions")
    val result = new Array[Double](m * n)
    var total: Double = 0.0
    var diff: Double = 0.0
    for (i <- 0 until m) {
      for (j <- 0 until n) {
        total = 0.0
        for (z <- 0 until q) {
          diff = data(((i) * n + j) * q + z) - mean((i) * n + j)
          total = total + (diff * diff)
        }
        result((i) * n + j) = scala.math.sqrt((total / q.toDouble))
      }
    }
    result
  }
}
