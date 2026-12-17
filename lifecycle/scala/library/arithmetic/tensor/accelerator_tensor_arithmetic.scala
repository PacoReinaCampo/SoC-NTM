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

package ntm.arithmetic.tensor

object accelerator_tensor_arithmetic {
  // Element-wise addition.
  // left[b,m,n], right[b,m,n] -> result[b,m,n].
  def accelerator_tensor_adder(b: Int, m: Int, n: Int, left: Array[Double], right: Array[Double]): Array[Double] = {
    require(!(b <= 0 || m <= 0 || n <= 0 || left.length != b * m * n || right.length != b * m * n), "Invalid tensor_adder dimensions")
    val result = new Array[Double](b * m * n)
    for (i <- 0 until b) {
      for (j <- 0 until m) {
        for (k <- 0 until n) {
          result(((i) * m + j) * n + k) = left(((i) * m + j) * n + k) + right(((i) * m + j) * n + k)
        }
      }
    }
    result
  }

  // Element-wise subtraction.
  // left[b,m,n], right[b,m,n] -> result[b,m,n].
  def accelerator_tensor_subtractor(b: Int, m: Int, n: Int, left: Array[Double], right: Array[Double]): Array[Double] = {
    require(!(b <= 0 || m <= 0 || n <= 0 || left.length != b * m * n || right.length != b * m * n), "Invalid tensor_subtractor dimensions")
    val result = new Array[Double](b * m * n)
    for (i <- 0 until b) {
      for (j <- 0 until m) {
        for (k <- 0 until n) {
          result(((i) * m + j) * n + k) = left(((i) * m + j) * n + k) - right(((i) * m + j) * n + k)
        }
      }
    }
    result
  }

  // Element-wise multiplication.
  // left[b,m,n], right[b,m,n] -> result[b,m,n].
  def accelerator_tensor_multiplier(b: Int, m: Int, n: Int, left: Array[Double], right: Array[Double]): Array[Double] = {
    require(!(b <= 0 || m <= 0 || n <= 0 || left.length != b * m * n || right.length != b * m * n), "Invalid tensor_multiplier dimensions")
    val result = new Array[Double](b * m * n)
    for (i <- 0 until b) {
      for (j <- 0 until m) {
        for (k <- 0 until n) {
          result(((i) * m + j) * n + k) = left(((i) * m + j) * n + k) * right(((i) * m + j) * n + k)
        }
      }
    }
    result
  }

  // Element-wise division.
  // left[b,m,n], right[b,m,n] -> result[b,m,n].
  def accelerator_tensor_divider(b: Int, m: Int, n: Int, left: Array[Double], right: Array[Double]): Array[Double] = {
    require(!(b <= 0 || m <= 0 || n <= 0 || left.length != b * m * n || right.length != b * m * n), "Invalid tensor_divider dimensions")
    val result = new Array[Double](b * m * n)
    for (i <- 0 until b) {
      for (j <- 0 until m) {
        for (k <- 0 until n) {
          require(right(((i) * m + j) * n + k) != 0.0, "tensor_divider")
          result(((i) * m + j) * n + k) = left(((i) * m + j) * n + k) / right(((i) * m + j) * n + k)
        }
      }
    }
    result
  }
}
