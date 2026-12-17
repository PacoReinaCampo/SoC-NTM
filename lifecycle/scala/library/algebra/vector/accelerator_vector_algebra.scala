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

package ntm.algebra.vector

object accelerator_vector_algebra {
  // Reduce the last axis by product.
  // data[n,q] -> result[n].
  def accelerator_vector_multiplication(n: Int, q: Int, data: Array[Double]): Array[Double] = {
    require(!(n <= 0 || q <= 0 || data.length != n * q), "Invalid vector_multiplication dimensions")
    val result = new Array[Double](n)
    var total: Double = 0.0
    for (i <- 0 until n) {
      total = 1.0
      for (z <- 0 until q) {
        total = total * data((i) * q + z)
      }
      result(i) = total
    }
    result
  }

  // Reduce the last axis by sum.
  // data[n,q] -> result[n].
  def accelerator_vector_summation(n: Int, q: Int, data: Array[Double]): Array[Double] = {
    require(!(n <= 0 || q <= 0 || data.length != n * q), "Invalid vector_summation dimensions")
    val result = new Array[Double](n)
    var total: Double = 0.0
    for (i <- 0 until n) {
      total = 0.0
      for (z <- 0 until q) {
        total = total + data((i) * q + z)
      }
      result(i) = total
    }
    result
  }

  // Causal convolution truncated to the input shape.
  // left[n], right[n] -> result[n].
  def accelerator_vector_convolution(n: Int, left: Array[Double], right: Array[Double]): Array[Double] = {
    require(!(n <= 0 || left.length != n || right.length != n), "Invalid vector_convolution dimensions")
    val result = new Array[Double](n)
    var total: Double = 0.0
    for (i <- 0 until n) {
      total = 0.0
      for (ui <- 0 until (i + 1)) {
        total = total + (left(ui) * right((i - ui)))
      }
      result(i) = total
    }
    result
  }

  // Accumulate rectangular samples in row-major stream order.
  // data[n], step -> result[n].
  def accelerator_vector_integration(n: Int, data: Array[Double], step: Double): Array[Double] = {
    require(!(n <= 0 || data.length != n), "Invalid vector_integration dimensions")
    val result = new Array[Double](n)
    var total: Double = 0.0
    total = 0.0
    for (i <- 0 until n) {
      total = total + (data(i) * step)
      result(i) = total
    }
    result
  }

  // Backward difference with zero initial sample.
  // data[n], step0 -> result[n].
  def accelerator_vector_differentiation(n: Int, data: Array[Double], step0: Double): Array[Double] = {
    require(!(n <= 0 || data.length != n), "Invalid vector_differentiation dimensions")
    val result = new Array[Double](n)
    for (i <- 0 until n) {
      require(step0 != 0.0, "vector_differentiation")
      if (i > 0) {
        result(i) = (data(i) - data((i - 1))) / step0
      }
    }
    result
  }

  // Stable prefix softmax in row-major stream order.
  // data[n] -> result[n].
  def accelerator_vector_softmax(n: Int, data: Array[Double]): Array[Double] = {
    require(!(n <= 0 || data.length != n), "Invalid vector_softmax dimensions")
    val result = new Array[Double](n)
    var peak: Double = 0.0
    var total: Double = 0.0
    peak = data(0)
    total = 0.0
    for (i <- 0 until n) {
      if (data(i) > peak) {
        total = total * scala.math.exp((peak - data(i)))
        peak = data(i)
      }
      result(i) = scala.math.exp((data(i) - peak))
      total = total + result(i)
      result(i) = result(i) / total
    }
    result
  }

  // Inner product.
  // left[n], right[n] -> scalar.
  def accelerator_dot_product(n: Int, left: Array[Double], right: Array[Double]): Double = {
    require(!(n <= 0 || left.length != n || right.length != n), "Invalid dot_product dimensions")
    var result: Double = 0.0
    result = 0.0
    for (i <- 0 until n) {
      result = result + (left(i) * right(i))
    }
    result
  }

  // Euclidean norm.
  // data[n] -> scalar.
  def accelerator_vector_module(n: Int, data: Array[Double]): Double = {
    require(!(n <= 0 || data.length != n), "Invalid vector_module dimensions")
    var result: Double = 0.0
    var total: Double = 0.0
    total = 0.0
    for (i <- 0 until n) {
      total = total + (data(i) * data(i))
    }
    result = scala.math.sqrt(total)
    result
  }

  // Normalized inner product with zero for a zero norm.
  // left[n], right[n] -> scalar.
  def accelerator_vector_cosine_similarity(n: Int, left: Array[Double], right: Array[Double]): Double = {
    require(!(n <= 0 || left.length != n || right.length != n), "Invalid vector_cosine_similarity dimensions")
    var result: Double = 0.0
    var dot: Double = 0.0
    var aa: Double = 0.0
    var bb: Double = 0.0
    dot = 0.0
    aa = 0.0
    bb = 0.0
    for (i <- 0 until n) {
      dot = dot + (left(i) * right(i))
      aa = aa + (left(i) * left(i))
      bb = bb + (right(i) * right(i))
    }
    result = 0.0
    if ((aa > 0.0 && bb > 0.0)) {
      result = (dot / scala.math.sqrt(aa)) / scala.math.sqrt(bb)
    }
    result
  }
}
