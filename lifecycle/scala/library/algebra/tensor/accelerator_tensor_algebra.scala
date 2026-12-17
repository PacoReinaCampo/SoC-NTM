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

package ntm.algebra.tensor

object accelerator_tensor_algebra {
  // Reduce the last axis by product.
  // data[b,m,n,q] -> result[b,m,n].
  def accelerator_tensor_multiplication(b: Int, m: Int, n: Int, q: Int, data: Array[Double]): Array[Double] = {
    require(!(b <= 0 || m <= 0 || n <= 0 || q <= 0 || data.length != b * m * n * q), "Invalid tensor_multiplication dimensions")
    val result = new Array[Double](b * m * n)
    var total: Double = 0.0
    for (i <- 0 until b) {
      for (j <- 0 until m) {
        for (k <- 0 until n) {
          total = 1.0
          for (z <- 0 until q) {
            total = total * data((((i) * m + j) * n + k) * q + z)
          }
          result(((i) * m + j) * n + k) = total
        }
      }
    }
    result
  }

  // Reduce the last axis by sum.
  // data[b,m,n,q] -> result[b,m,n].
  def accelerator_tensor_summation(b: Int, m: Int, n: Int, q: Int, data: Array[Double]): Array[Double] = {
    require(!(b <= 0 || m <= 0 || n <= 0 || q <= 0 || data.length != b * m * n * q), "Invalid tensor_summation dimensions")
    val result = new Array[Double](b * m * n)
    var total: Double = 0.0
    for (i <- 0 until b) {
      for (j <- 0 until m) {
        for (k <- 0 until n) {
          total = 0.0
          for (z <- 0 until q) {
            total = total + data((((i) * m + j) * n + k) * q + z)
          }
          result(((i) * m + j) * n + k) = total
        }
      }
    }
    result
  }

  // Causal convolution truncated to the input shape.
  // left[b,m,n], right[b,m,n] -> result[b,m,n].
  def accelerator_tensor_convolution(b: Int, m: Int, n: Int, left: Array[Double], right: Array[Double]): Array[Double] = {
    require(!(b <= 0 || m <= 0 || n <= 0 || left.length != b * m * n || right.length != b * m * n), "Invalid tensor_convolution dimensions")
    val result = new Array[Double](b * m * n)
    var total: Double = 0.0
    for (i <- 0 until b) {
      for (j <- 0 until m) {
        for (k <- 0 until n) {
          total = 0.0
          for (ui <- 0 until (i + 1)) {
            for (uj <- 0 until (j + 1)) {
              for (uk <- 0 until (k + 1)) {
                total = total + (left(((ui) * m + uj) * n + uk) * right((((i - ui)) * m + (j - uj)) * n + (k - uk)))
              }
            }
          }
          result(((i) * m + j) * n + k) = total
        }
      }
    }
    result
  }

  // Accumulate rectangular samples in row-major stream order.
  // data[b,m,n], step -> result[b,m,n].
  def accelerator_tensor_integration(b: Int, m: Int, n: Int, data: Array[Double], step: Double): Array[Double] = {
    require(!(b <= 0 || m <= 0 || n <= 0 || data.length != b * m * n), "Invalid tensor_integration dimensions")
    val result = new Array[Double](b * m * n)
    var total: Double = 0.0
    total = 0.0
    for (i <- 0 until b) {
      for (j <- 0 until m) {
        for (k <- 0 until n) {
          total = total + (data(((i) * m + j) * n + k) * step)
          result(((i) * m + j) * n + k) = total
        }
      }
    }
    result
  }

  // Backward difference with zero initial sample.
  // data[b,m,n], step0, step1, step2, axis -> result[b,m,n].
  def accelerator_tensor_differentiation(b: Int, m: Int, n: Int, data: Array[Double], step0: Double, step1: Double, step2: Double, axis: Int): Array[Double] = {
    require(!(b <= 0 || m <= 0 || n <= 0 || data.length != b * m * n || axis < 0), "Invalid tensor_differentiation dimensions")
    val result = new Array[Double](b * m * n)
    require(axis < 3, "tensor_differentiation")
    for (i <- 0 until b) {
      for (j <- 0 until m) {
        for (k <- 0 until n) {
          if (axis == 0) {
            require(step0 != 0.0, "tensor_differentiation")
            if (i > 0) {
              result(((i) * m + j) * n + k) = (data(((i) * m + j) * n + k) - data((((i - 1)) * m + j) * n + k)) / step0
            }
          }
          if (axis == 1) {
            require(step1 != 0.0, "tensor_differentiation")
            if (j > 0) {
              result(((i) * m + j) * n + k) = (data(((i) * m + j) * n + k) - data(((i) * m + (j - 1)) * n + k)) / step1
            }
          }
          if (axis == 2) {
            require(step2 != 0.0, "tensor_differentiation")
            if (k > 0) {
              result(((i) * m + j) * n + k) = (data(((i) * m + j) * n + k) - data(((i) * m + j) * n + (k - 1))) / step2
            }
          }
        }
      }
    }
    result
  }

  // Stable prefix softmax in row-major stream order.
  // data[b,m,n] -> result[b,m,n].
  def accelerator_tensor_softmax(b: Int, m: Int, n: Int, data: Array[Double]): Array[Double] = {
    require(!(b <= 0 || m <= 0 || n <= 0 || data.length != b * m * n), "Invalid tensor_softmax dimensions")
    val result = new Array[Double](b * m * n)
    var peak: Double = 0.0
    var total: Double = 0.0
    peak = data(((0) * m + 0) * n + 0)
    total = 0.0
    for (i <- 0 until b) {
      for (j <- 0 until m) {
        for (k <- 0 until n) {
          if (data(((i) * m + j) * n + k) > peak) {
            total = total * scala.math.exp((peak - data(((i) * m + j) * n + k)))
            peak = data(((i) * m + j) * n + k)
          }
          result(((i) * m + j) * n + k) = scala.math.exp((data(((i) * m + j) * n + k) - peak))
          total = total + result(((i) * m + j) * n + k)
          result(((i) * m + j) * n + k) = result(((i) * m + j) * n + k) / total
        }
      }
    }
    result
  }

  // Swap the final two axes.
  // data[b,m,n] -> result[b,n,m].
  def accelerator_tensor_transpose(b: Int, m: Int, n: Int, data: Array[Double]): Array[Double] = {
    require(!(b <= 0 || m <= 0 || n <= 0 || data.length != b * m * n), "Invalid tensor_transpose dimensions")
    val result = new Array[Double](b * n * m)
    for (z <- 0 until b) {
      for (i <- 0 until m) {
        for (j <- 0 until n) {
          result(((z) * n + j) * m + i) = data(((z) * m + i) * n + j)
        }
      }
    }
    result
  }

  // Contract the inner matrix dimensions.
  // left[b,m,n], right[b,n,p] -> result[b,m,p].
  def accelerator_tensor_product(b: Int, m: Int, n: Int, p: Int, left: Array[Double], right: Array[Double]): Array[Double] = {
    require(!(b <= 0 || m <= 0 || n <= 0 || p <= 0 || left.length != b * m * n || right.length != b * n * p), "Invalid tensor_product dimensions")
    val result = new Array[Double](b * m * p)
    var total: Double = 0.0
    for (z <- 0 until b) {
      for (i <- 0 until m) {
        for (j <- 0 until p) {
          total = 0.0
          for (k <- 0 until n) {
            total = total + (left(((z) * m + i) * n + k) * right(((z) * n + k) * p + j))
          }
          result(((z) * m + i) * p + j) = total
        }
      }
    }
    result
  }

  // Gauss-Jordan inverse with partial pivoting.
  // data[b,n,n] -> result[b,n,n].
  def accelerator_tensor_inverse(b: Int, n: Int, data: Array[Double]): Array[Double] = {
    require(!(b <= 0 || n <= 0 || data.length != b * n * n), "Invalid tensor_inverse dimensions")
    val work = new Array[Double](n * n)
    val result = new Array[Double](b * n * n)
    var pivot: Int = 0
    var divisor: Double = 0.0
    var swap: Double = 0.0
    var factor: Double = 0.0
    for (z <- 0 until b) {
      for (i <- 0 until n) {
        for (j <- 0 until n) {
          work((i) * n + j) = data(((z) * n + i) * n + j)
        }
        result(((z) * n + i) * n + i) = 1.0
      }
      for (i <- 0 until n) {
        pivot = i
        for (j <- (i + 1) until n) {
          if (scala.math.abs(work((j) * n + i)) > scala.math.abs(work((pivot) * n + i))) {
            pivot = j
          }
        }
        divisor = work((pivot) * n + i)
        require(divisor != 0.0, "tensor_inverse")
        for (k <- 0 until n) {
          swap = work((i) * n + k)
          work((i) * n + k) = work((pivot) * n + k)
          work((pivot) * n + k) = swap
          swap = result(((z) * n + i) * n + k)
          result(((z) * n + i) * n + k) = result(((z) * n + pivot) * n + k)
          result(((z) * n + pivot) * n + k) = swap
          work((i) * n + k) = work((i) * n + k) / divisor
          result(((z) * n + i) * n + k) = result(((z) * n + i) * n + k) / divisor
        }
        for (j <- 0 until n) {
          if (j != i) {
            factor = work((j) * n + i)
            for (k <- 0 until n) {
              work((j) * n + k) = work((j) * n + k) - (factor * work((i) * n + k))
              result(((z) * n + j) * n + k) = result(((z) * n + j) * n + k) - (factor * result(((z) * n + i) * n + k))
            }
          }
        }
      }
    }
    result
  }

  // Apply one matrix per batch to one vector per batch.
  // weights[b,m,n], data[b,n] -> result[b,m].
  def accelerator_tensor_matrix_product(b: Int, m: Int, n: Int, weights: Array[Double], data: Array[Double]): Array[Double] = {
    require(!(b <= 0 || m <= 0 || n <= 0 || weights.length != b * m * n || data.length != b * n), "Invalid tensor_matrix_product dimensions")
    val result = new Array[Double](b * m)
    var total: Double = 0.0
    for (i <- 0 until b) {
      for (j <- 0 until m) {
        total = 0.0
        for (k <- 0 until n) {
          total = total + (weights(((i) * m + j) * n + k) * data((i) * n + k))
        }
        result((i) * m + j) = total
      }
    }
    result
  }

  // Sum causal tensor and matrix convolutions over depth.
  // weights[b,m,n], data[b,m] -> result[b,m].
  def accelerator_tensor_matrix_convolution(b: Int, m: Int, n: Int, weights: Array[Double], data: Array[Double]): Array[Double] = {
    require(!(b <= 0 || m <= 0 || n <= 0 || weights.length != b * m * n || data.length != b * m), "Invalid tensor_matrix_convolution dimensions")
    val result = new Array[Double](b * m)
    var total: Double = 0.0
    for (i <- 0 until b) {
      for (j <- 0 until m) {
        total = 0.0
        for (k <- 0 until n) {
          for (l <- 0 until (i + 1)) {
            for (u <- 0 until (j + 1)) {
              for (v <- 0 until (k + 1)) {
                total = total + (weights(((l) * m + u) * n + v) * data(((i - l)) * m + (j - u)))
              }
            }
          }
        }
        result((i) * m + j) = total
      }
    }
    result
  }
}
