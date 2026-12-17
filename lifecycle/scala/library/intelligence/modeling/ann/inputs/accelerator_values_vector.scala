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

package ntm.intelligence.modeling.ann.inputs

object accelerator_values_vector {
  // Project tokens into values.
  // weights[n,d], data[m,n] -> result[m,d].
  def accelerator_values_vector(n: Int, d: Int, m: Int, weights: Array[Double], data: Array[Double]): Array[Double] = {
    require(!(n <= 0 || d <= 0 || m <= 0 || weights.length != n * d || data.length != m * n), "Invalid values_vector dimensions")
    val result = new Array[Double](m * d)
    for (i <- 0 until m) {
      for (j <- 0 until d) {
        for (k <- 0 until n) {
          result((i) * d + j) = result((i) * d + j) + (data((i) * n + k) * weights((k) * d + j))
        }
      }
    }
    result
  }

  // PU-NTM frame in row-major order. Dimensions follow SIZE_L, X, R, W, M, S as applicable.
  // projection[length,channels], xi[channels] -> result[length].
  def evaluateFrame(length: Int, channels: Int, projection: Array[Double], xi: Array[Double]): Array[Double] = {
    require(!(length <= 0 || channels <= 0 || projection.length != length * channels ||
        xi.length != channels), "Invalid frame dimensions")
    val result = new Array[Double](length)
    for (j <- 0 until (length)) {
      var z = 0.0
      for (k <- 0 until (channels)) {
        z = z + projection(j * channels + k) * xi(k)
      }
      result(j) = z
    }
    result
  }
}
