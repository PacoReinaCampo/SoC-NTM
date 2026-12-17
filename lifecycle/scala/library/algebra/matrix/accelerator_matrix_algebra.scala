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

package ntm.algebra.matrix

object accelerator_matrix_algebra {
  // Reduce the last axis by product.
  // data[m,n,q] -> result[m,n].
  def accelerator_matrix_multiplication(m: Int, n: Int, q: Int, data: Array[Double]): Array[Double] = {
    require(!(m <= 0 || n <= 0 || q <= 0 || data.length != m * n * q), "Invalid matrix_multiplication dimensions")
    val result = new Array[Double](m * n)
    var total: Double = 0.0
    for (i <- 0 until m) {
      for (j <- 0 until n) {
        total = 1.0
        for (z <- 0 until q) {
          total = total * data(((i) * n + j) * q + z)
        }
        result((i) * n + j) = total
      }
    }
    result
  }

  // Reduce the last axis by sum.
  // data[m,n,q] -> result[m,n].
  def accelerator_matrix_summation(m: Int, n: Int, q: Int, data: Array[Double]): Array[Double] = {
    require(!(m <= 0 || n <= 0 || q <= 0 || data.length != m * n * q), "Invalid matrix_summation dimensions")
    val result = new Array[Double](m * n)
    var total: Double = 0.0
    for (i <- 0 until m) {
      for (j <- 0 until n) {
        total = 0.0
        for (z <- 0 until q) {
          total = total + data(((i) * n + j) * q + z)
        }
        result((i) * n + j) = total
      }
    }
    result
  }

  // Causal convolution truncated to the input shape.
  // left[m,n], right[m,n] -> result[m,n].
  def accelerator_matrix_convolution(m: Int, n: Int, left: Array[Double], right: Array[Double]): Array[Double] = {
    require(!(m <= 0 || n <= 0 || left.length != m * n || right.length != m * n), "Invalid matrix_convolution dimensions")
    val result = new Array[Double](m * n)
    var total: Double = 0.0
    for (i <- 0 until m) {
      for (j <- 0 until n) {
        total = 0.0
        for (ui <- 0 until (i + 1)) {
          for (uj <- 0 until (j + 1)) {
            total = total + (left((ui) * n + uj) * right(((i - ui)) * n + (j - uj)))
          }
        }
        result((i) * n + j) = total
      }
    }
    result
  }

  // Accumulate rectangular samples in row-major stream order.
  // data[m,n], step -> result[m,n].
  def accelerator_matrix_integration(m: Int, n: Int, data: Array[Double], step: Double): Array[Double] = {
    require(!(m <= 0 || n <= 0 || data.length != m * n), "Invalid matrix_integration dimensions")
    val result = new Array[Double](m * n)
    var total: Double = 0.0
    total = 0.0
    for (i <- 0 until m) {
      for (j <- 0 until n) {
        total = total + (data((i) * n + j) * step)
        result((i) * n + j) = total
      }
    }
    result
  }

  // Backward difference with zero initial sample.
  // data[m,n], step0, step1, axis -> result[m,n].
  def accelerator_matrix_differentiation(m: Int, n: Int, data: Array[Double], step0: Double, step1: Double, axis: Int): Array[Double] = {
    require(!(m <= 0 || n <= 0 || data.length != m * n || axis < 0), "Invalid matrix_differentiation dimensions")
    val result = new Array[Double](m * n)
    require(axis < 2, "matrix_differentiation")
    for (i <- 0 until m) {
      for (j <- 0 until n) {
        if (axis == 0) {
          require(step0 != 0.0, "matrix_differentiation")
          if (i > 0) {
            result((i) * n + j) = (data((i) * n + j) - data(((i - 1)) * n + j)) / step0
          }
        }
        if (axis == 1) {
          require(step1 != 0.0, "matrix_differentiation")
          if (j > 0) {
            result((i) * n + j) = (data((i) * n + j) - data((i) * n + (j - 1))) / step1
          }
        }
      }
    }
    result
  }

  // Stable prefix softmax in row-major stream order.
  // data[m,n] -> result[m,n].
  def accelerator_matrix_softmax(m: Int, n: Int, data: Array[Double]): Array[Double] = {
    require(!(m <= 0 || n <= 0 || data.length != m * n), "Invalid matrix_softmax dimensions")
    val result = new Array[Double](m * n)
    var peak: Double = 0.0
    var total: Double = 0.0
    peak = data((0) * n + 0)
    total = 0.0
    for (i <- 0 until m) {
      for (j <- 0 until n) {
        if (data((i) * n + j) > peak) {
          total = total * scala.math.exp((peak - data((i) * n + j)))
          peak = data((i) * n + j)
        }
        result((i) * n + j) = scala.math.exp((data((i) * n + j) - peak))
        total = total + result((i) * n + j)
        result((i) * n + j) = result((i) * n + j) / total
      }
    }
    result
  }

  // Swap the final two axes.
  // data[m,n] -> result[n,m].
  def accelerator_matrix_transpose(m: Int, n: Int, data: Array[Double]): Array[Double] = {
    require(!(m <= 0 || n <= 0 || data.length != m * n), "Invalid matrix_transpose dimensions")
    val result = new Array[Double](n * m)
    for (i <- 0 until m) {
      for (j <- 0 until n) {
        result((j) * m + i) = data((i) * n + j)
      }
    }
    result
  }

  // Contract the inner matrix dimensions.
  // left[m,n], right[n,p] -> result[m,p].
  def accelerator_matrix_product(m: Int, n: Int, p: Int, left: Array[Double], right: Array[Double]): Array[Double] = {
    require(!(m <= 0 || n <= 0 || p <= 0 || left.length != m * n || right.length != n * p), "Invalid matrix_product dimensions")
    val result = new Array[Double](m * p)
    var total: Double = 0.0
    for (i <- 0 until m) {
      for (j <- 0 until p) {
        total = 0.0
        for (k <- 0 until n) {
          total = total + (left((i) * n + k) * right((k) * p + j))
        }
        result((i) * p + j) = total
      }
    }
    result
  }

  // Gauss-Jordan inverse with partial pivoting.
  // data[n,n] -> result[n,n].
  def accelerator_matrix_inverse(n: Int, data: Array[Double]): Array[Double] = {
    require(!(n <= 0 || data.length != n * n), "Invalid matrix_inverse dimensions")
    val work = new Array[Double](n * n)
    val result = new Array[Double](n * n)
    var pivot: Int = 0
    var divisor: Double = 0.0
    var swap: Double = 0.0
    var factor: Double = 0.0
    for (i <- 0 until n) {
      for (j <- 0 until n) {
        work((i) * n + j) = data((i) * n + j)
      }
      result((i) * n + i) = 1.0
    }
    for (i <- 0 until n) {
      pivot = i
      for (j <- (i + 1) until n) {
        if (scala.math.abs(work((j) * n + i)) > scala.math.abs(work((pivot) * n + i))) {
          pivot = j
        }
      }
      divisor = work((pivot) * n + i)
      require(divisor != 0.0, "matrix_inverse")
      for (k <- 0 until n) {
        swap = work((i) * n + k)
        work((i) * n + k) = work((pivot) * n + k)
        work((pivot) * n + k) = swap
        swap = result((i) * n + k)
        result((i) * n + k) = result((pivot) * n + k)
        result((pivot) * n + k) = swap
        work((i) * n + k) = work((i) * n + k) / divisor
        result((i) * n + k) = result((i) * n + k) / divisor
      }
      for (j <- 0 until n) {
        if (j != i) {
          factor = work((j) * n + i)
          for (k <- 0 until n) {
            work((j) * n + k) = work((j) * n + k) - (factor * work((i) * n + k))
            result((j) * n + k) = result((j) * n + k) - (factor * result((i) * n + k))
          }
        }
      }
    }
    result
  }

  // Outer product of two vectors.
  // left[m], right[n] -> result[m,n].
  def accelerator_transpose_vector_product(m: Int, n: Int, left: Array[Double], right: Array[Double]): Array[Double] = {
    require(!(m <= 0 || n <= 0 || left.length != m || right.length != n), "Invalid transpose_vector_product dimensions")
    val result = new Array[Double](m * n)
    for (i <- 0 until m) {
      for (j <- 0 until n) {
        result((i) * n + j) = left(i) * right(j)
      }
    }
    result
  }

  // Matrix by column vector.
  // weights[m,n], data[n] -> result[m].
  def accelerator_matrix_vector_product(m: Int, n: Int, weights: Array[Double], data: Array[Double]): Array[Double] = {
    require(!(m <= 0 || n <= 0 || weights.length != m * n || data.length != n), "Invalid matrix_vector_product dimensions")
    val result = new Array[Double](m)
    var total: Double = 0.0
    for (i <- 0 until m) {
      total = 0.0
      for (j <- 0 until n) {
        total = total + (weights((i) * n + j) * data(j))
      }
      result(i) = total
    }
    result
  }

  // Sum causal matrix and vector convolutions over columns.
  // weights[m,n], data[n] -> result[m].
  def accelerator_matrix_vector_convolution(m: Int, n: Int, weights: Array[Double], data: Array[Double]): Array[Double] = {
    require(!(m <= 0 || n <= 0 || weights.length != m * n || data.length != n), "Invalid matrix_vector_convolution dimensions")
    val result = new Array[Double](m)
    var total: Double = 0.0
    for (i <- 0 until m) {
      total = 0.0
      for (j <- 0 until n) {
        for (k <- 0 until (i + 1)) {
          for (l <- 0 until (j + 1)) {
            total = total + (weights((k) * n + l) * data((j - l)))
          }
        }
      }
      result(i) = total
    }
    result
  }
}
