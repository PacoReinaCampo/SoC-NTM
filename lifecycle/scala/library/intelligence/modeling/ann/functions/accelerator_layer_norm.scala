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

package ntm.intelligence.modeling.ann.functions

object accelerator_layer_norm {
  // Normalize each token and apply learned scale and bias.
  // data[m,n], gain[n], bias[n] -> result[m,n].
  def accelerator_layer_norm(m: Int, n: Int, data: Array[Double], gain: Array[Double], bias: Array[Double]): Array[Double] = {
    require(!(m <= 0 || n <= 0 || data.length != m * n || gain.length != n || bias.length != n), "Invalid layer_norm dimensions")
    val result = new Array[Double](m * n)
    var total: Double = 0.0
    var mean: Double = 0.0
    var variance: Double = 0.0
    var scale: Double = 0.0
    var diff: Double = 0.0
    for (i <- 0 until m) {
      total = 0.0
      for (j <- 0 until n) {
        total = total + data((i) * n + j)
      }
      mean = total / n.toDouble
      variance = 0.0
      for (j <- 0 until n) {
        diff = data((i) * n + j) - mean
        variance = variance + (diff * diff)
      }
      scale = scala.math.sqrt(((variance / n.toDouble) + 1.0e-05))
      for (j <- 0 until n) {
        result((i) * n + j) = (((data((i) * n + j) - mean) / scale) * gain(j)) + bias(j)
      }
    }
    result
  }

  // PU-NTM frame in row-major order. Dimensions follow SIZE_L, X, R, W, M, S as applicable.
  // bias[length], xi[length], hidden[length] -> result[length].
  def evaluateFrame(length: Int, bias: Array[Double], xi: Array[Double], hidden: Array[Double]): Array[Double] = {
    require(!(length <= 0 || bias.length != length || xi.length != length || hidden.length != length), "Invalid frame dimensions")
    val result = new Array[Double](length)
    var mean = 0.0
    for (j <- 0 until (length)) {
      mean = mean + hidden(j)
    }
    mean = mean / length.toDouble
    var variance = 0.0
    for (j <- 0 until (length)) {
      val diff = hidden(j) - mean
      variance = variance + diff * diff
    }
    val scale = 1.0 / math.sqrt(variance / length.toDouble + 0.00001)
    for (j <- 0 until (length)) {
      result(j) = (hidden(j) - mean) * scale * xi(j) + bias(j)
    }
    result
  }
}
