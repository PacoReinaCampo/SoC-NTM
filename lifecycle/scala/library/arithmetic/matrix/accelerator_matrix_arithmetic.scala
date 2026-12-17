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

package ntm.arithmetic.matrix

object accelerator_matrix_arithmetic {
  // Element-wise addition.
  // left[m,n], right[m,n] -> result[m,n].
  def accelerator_matrix_adder(m: Int, n: Int, left: Array[Double], right: Array[Double]): Array[Double] = {
    require(!(m <= 0 || n <= 0 || left.length != m * n || right.length != m * n), "Invalid matrix_adder dimensions")
    val result = new Array[Double](m * n)
    for (i <- 0 until m) {
      for (j <- 0 until n) {
        result((i) * n + j) = left((i) * n + j) + right((i) * n + j)
      }
    }
    result
  }

  // Element-wise subtraction.
  // left[m,n], right[m,n] -> result[m,n].
  def accelerator_matrix_subtractor(m: Int, n: Int, left: Array[Double], right: Array[Double]): Array[Double] = {
    require(!(m <= 0 || n <= 0 || left.length != m * n || right.length != m * n), "Invalid matrix_subtractor dimensions")
    val result = new Array[Double](m * n)
    for (i <- 0 until m) {
      for (j <- 0 until n) {
        result((i) * n + j) = left((i) * n + j) - right((i) * n + j)
      }
    }
    result
  }

  // Element-wise multiplication.
  // left[m,n], right[m,n] -> result[m,n].
  def accelerator_matrix_multiplier(m: Int, n: Int, left: Array[Double], right: Array[Double]): Array[Double] = {
    require(!(m <= 0 || n <= 0 || left.length != m * n || right.length != m * n), "Invalid matrix_multiplier dimensions")
    val result = new Array[Double](m * n)
    for (i <- 0 until m) {
      for (j <- 0 until n) {
        result((i) * n + j) = left((i) * n + j) * right((i) * n + j)
      }
    }
    result
  }

  // Element-wise division.
  // left[m,n], right[m,n] -> result[m,n].
  def accelerator_matrix_divider(m: Int, n: Int, left: Array[Double], right: Array[Double]): Array[Double] = {
    require(!(m <= 0 || n <= 0 || left.length != m * n || right.length != m * n), "Invalid matrix_divider dimensions")
    val result = new Array[Double](m * n)
    for (i <- 0 until m) {
      for (j <- 0 until n) {
        require(right((i) * n + j) != 0.0, "matrix_divider")
        result((i) * n + j) = left((i) * n + j) / right((i) * n + j)
      }
    }
    result
  }
}
