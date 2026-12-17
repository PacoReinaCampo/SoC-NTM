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

package ntm.intelligence.modeling.ntm.trained

object accelerator_trained_top {
  // Read external memory and project controller output with learned bias.
  // keys[h,n], memory[m,n], projection[p,h,n], direct[p,d], hidden[d], bias[p] -> result[p].
  def accelerator_trained_top(h: Int, n: Int, m: Int, p: Int, d: Int, keys: Array[Double], memory: Array[Double], projection: Array[Double], direct: Array[Double], hidden: Array[Double], bias: Array[Double]): Array[Double] = {
    require(!(h <= 0 || n <= 0 || m <= 0 || p <= 0 || d <= 0 || keys.length != h * n || memory.length != m * n || projection.length != p * h * n || direct.length != p * d || hidden.length != d || bias.length != p), "Invalid trained_top dimensions")
    val reads = new Array[Double](h * n)
    val scores = new Array[Double](m)
    val result = new Array[Double](p)
    var peak: Double = 0.0
    var total: Double = 0.0
    var dot: Double = 0.0
    for (i <- 0 until h) {
      for (j <- 0 until m) {
        dot = 0.0
        for (k <- 0 until n) {
          dot = dot + (keys((i) * n + k) * memory((j) * n + k))
        }
        scores(j) = dot / scala.math.sqrt(n.toDouble)
      }
      peak = scores(0)
      for (j <- 0 until m) {
        if (scores(j) > peak) {
          peak = scores(j)
        }
      }
      total = 0.0
      for (j <- 0 until m) {
        scores(j) = scala.math.exp((scores(j) - peak))
        total = total + scores(j)
      }
      for (j <- 0 until m) {
        for (k <- 0 until n) {
          reads((i) * n + k) = reads((i) * n + k) + ((scores(j) / total) * memory((j) * n + k))
        }
      }
    }
    for (i <- 0 until p) {
      for (j <- 0 until h) {
        for (k <- 0 until n) {
          result(i) = result(i) + (projection(((i) * h + j) * n + k) * reads((j) * n + k))
        }
      }
      for (j <- 0 until d) {
        result(i) = result(i) + (direct((i) * d + j) * hidden(j))
      }
    }
    for (i <- 0 until p) {
      result(i) = result(i) + bias(i)
    }
    result
  }
}
