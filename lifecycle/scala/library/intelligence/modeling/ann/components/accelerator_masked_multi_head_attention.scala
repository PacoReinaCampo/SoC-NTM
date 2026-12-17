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

package ntm.intelligence.modeling.ann.components

object accelerator_masked_multi_head_attention {
  // Scaled dot-product attention per head with additive mask.
  // keys[h,p,n], queries[h,m,n], values[h,p,d], mask[m,p] -> result[h,m,d].
  def accelerator_masked_multi_head_attention(h: Int, p: Int, n: Int, m: Int, d: Int, keys: Array[Double], queries: Array[Double], values: Array[Double], mask: Array[Double]): Array[Double] = {
    require(!(h <= 0 || p <= 0 || n <= 0 || m <= 0 || d <= 0 || keys.length != h * p * n || queries.length != h * m * n || values.length != h * p * d || mask.length != m * p), "Invalid masked_multi_head_attention dimensions")
    val scores = new Array[Double](p)
    val result = new Array[Double](h * m * d)
    var peak: Double = 0.0
    var total: Double = 0.0
    var dot: Double = 0.0
    var weighted: Double = 0.0
    for (z <- 0 until h) {
      for (i <- 0 until m) {
        for (j <- 0 until p) {
          dot = 0.0
          for (k <- 0 until n) {
            dot = dot + (queries(((z) * m + i) * n + k) * keys(((z) * p + j) * n + k))
          }
          scores(j) = (dot / scala.math.sqrt(n.toDouble)) + mask((i) * p + j)
        }
        peak = scores(0)
        for (j <- 0 until p) {
          if (scores(j) > peak) {
            peak = scores(j)
          }
        }
        total = 0.0
        for (j <- 0 until p) {
          scores(j) = scala.math.exp((scores(j) - peak))
          total = total + scores(j)
        }
        for (k <- 0 until d) {
          weighted = 0.0
          for (j <- 0 until p) {
            weighted = weighted + (scores(j) * values(((z) * p + j) * d + k))
          }
          result(((z) * m + i) * d + k) = weighted / total
        }
      }
    }
    result
  }

  // PU-NTM frame in row-major order. Dimensions follow SIZE_L, X, R, W, M, S as applicable.
  // weights[length,heads,depth], keys[heads,length,width], values[heads,length,depth],
  // queries[heads,width], mask[length] -> result[length].
  def evaluateFrame(length: Int, heads: Int, width: Int, depth: Int, weights: Array[Double],
      keys: Array[Double], values: Array[Double], queries: Array[Double], mask: Array[Double]): Array[Double] = {
    require(!(length <= 0 || heads <= 0 || width <= 0 || depth <= 0 ||
        weights.length != length * heads * depth || keys.length != heads * length * width ||
        values.length != heads * length * depth || queries.length != heads * width ||
        mask.length != length), "Invalid frame dimensions")
    val scores = new Array[Double](length)
    val attended = new Array[Double](heads * depth)
    val result = new Array[Double](length)
    // Normalize each head over positions. Excluded positions keep zero weight.
    for (i <- 0 until (heads)) {
      var peak = 0.0
      var active = 0.0
      for (j <- 0 until (length)) {
        var score = 0.0
        for (k <- 0 until (width)) {
          score = score + keys((i * length + j) * width + k) * queries(i * width + k)
        }
        scores(j) = score / math.sqrt(width.toDouble)
        if (mask(j) != 0.0) {
          if (active == 0.0 || scores(j) > peak) {
            peak = scores(j)
          }
          active = 1.0
        }
      }
      var total = 0.0
      for (j <- 0 until (length)) {
        if (mask(j) == 0.0) {
          scores(j) = 0.0
        }
        if (mask(j) != 0.0) {
          scores(j) = math.exp(scores(j) - peak)
        }
        total = total + scores(j)
      }
      if (total > 0.0) {
        for (j <- 0 until (length)) {
          scores(j) = scores(j) / total
        }
      }
      for (k <- 0 until (depth)) {
        var weighted = 0.0
        for (j <- 0 until (length)) {
          weighted = weighted + scores(j) * values((i * length + j) * depth + k)
        }
        attended(i * depth + k) = weighted
      }
    }
    for (j <- 0 until (length)) {
      var z = 0.0
      for (k <- 0 until (heads * depth)) {
        z = z + weights(j * heads * depth + k) * attended(k)
      }
      result(j) = z
    }
    result
  }
}
