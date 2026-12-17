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

package ntm.arithmetic.vector

object accelerator_vector_arithmetic {
  // Element-wise addition.
  // left[n], right[n] -> result[n].
  def accelerator_vector_adder(n: Int, left: Array[Double], right: Array[Double]): Array[Double] = {
    require(!(n <= 0 || left.length != n || right.length != n), "Invalid vector_adder dimensions")
    val result = new Array[Double](n)
    for (i <- 0 until n) {
      result(i) = left(i) + right(i)
    }
    result
  }

  // Element-wise subtraction.
  // left[n], right[n] -> result[n].
  def accelerator_vector_subtractor(n: Int, left: Array[Double], right: Array[Double]): Array[Double] = {
    require(!(n <= 0 || left.length != n || right.length != n), "Invalid vector_subtractor dimensions")
    val result = new Array[Double](n)
    for (i <- 0 until n) {
      result(i) = left(i) - right(i)
    }
    result
  }

  // Element-wise multiplication.
  // left[n], right[n] -> result[n].
  def accelerator_vector_multiplier(n: Int, left: Array[Double], right: Array[Double]): Array[Double] = {
    require(!(n <= 0 || left.length != n || right.length != n), "Invalid vector_multiplier dimensions")
    val result = new Array[Double](n)
    for (i <- 0 until n) {
      result(i) = left(i) * right(i)
    }
    result
  }

  // Element-wise division.
  // left[n], right[n] -> result[n].
  def accelerator_vector_divider(n: Int, left: Array[Double], right: Array[Double]): Array[Double] = {
    require(!(n <= 0 || left.length != n || right.length != n), "Invalid vector_divider dimensions")
    val result = new Array[Double](n)
    for (i <- 0 until n) {
      require(right(i) != 0.0, "vector_divider")
      result(i) = left(i) / right(i)
    }
    result
  }
}
