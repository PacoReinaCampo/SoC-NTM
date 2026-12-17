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

package ntm.intelligence.modeling.ann.top

object accelerator_controller {
  // Cross attention with residual feed-forward block and output projection.
  // data[m,n], context[p,n], first[n,h], bias1[h], second[h,n], bias2[n], projection[n,d] -> result[m,d].
  def accelerator_controller(m: Int, n: Int, p: Int, h: Int, d: Int, data: Array[Double], context: Array[Double], first: Array[Double], bias1: Array[Double], second: Array[Double], bias2: Array[Double], projection: Array[Double]): Array[Double] = {
    require(!(m <= 0 || n <= 0 || p <= 0 || h <= 0 || d <= 0 || data.length != m * n || context.length != p * n || first.length != n * h || bias1.length != h || second.length != h * n || bias2.length != n || projection.length != n * d), "Invalid controller dimensions")
    val scores = new Array[Double](p)
    val attended = new Array[Double](m * n)
    val hidden = new Array[Double](h)
    val layer = new Array[Double](m * n)
    val result = new Array[Double](m * d)
    var peak: Double = 0.0
    var total: Double = 0.0
    var dot: Double = 0.0
    var weighted: Double = 0.0
    for (i <- 0 until m) {
      for (j <- 0 until p) {
        dot = 0.0
        for (k <- 0 until n) {
          dot = dot + (data((i) * n + k) * context((j) * n + k))
        }
        scores(j) = dot / scala.math.sqrt(n.toDouble)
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
      for (k <- 0 until n) {
        weighted = 0.0
        for (j <- 0 until p) {
          weighted = weighted + (scores(j) * context((j) * n + k))
        }
        attended((i) * n + k) = data((i) * n + k) + (weighted / total)
      }
    }
    for (i <- 0 until m) {
      for (j <- 0 until h) {
        hidden(j) = bias1(j)
        for (k <- 0 until n) {
          hidden(j) = hidden(j) + (attended((i) * n + k) * first((k) * h + j))
        }
        if (hidden(j) < 0.0) {
          hidden(j) = 0.0
        }
      }
      for (j <- 0 until n) {
        layer((i) * n + j) = attended((i) * n + j) + bias2(j)
        for (k <- 0 until h) {
          layer((i) * n + j) = layer((i) * n + j) + (hidden(k) * second((k) * n + j))
        }
      }
    }
    for (i <- 0 until m) {
      for (j <- 0 until d) {
        for (k <- 0 until n) {
          result((i) * d + j) = result((i) * d + j) + (layer((i) * n + k) * projection((k) * d + j))
        }
      }
    }
    result
  }

  // PU-NTM frame in row-major order. Dimensions follow SIZE_L, X, R, W, M, S as applicable.
  // weights[length,inputs], keys[heads,length,width], values[heads,length,depth],
  // recurrent[length,length], projection[length,channels], bias[length], data[inputs],
  // queries[heads,width], rho[heads,depth], xi[channels], hidden[length] -> result[length].
  def evaluateFrame(length: Int, inputs: Int, heads: Int, width: Int, depth: Int, channels: Int,
      weights: Array[Double], keys: Array[Double], values: Array[Double], recurrent: Array[Double],
      projection: Array[Double], bias: Array[Double], data: Array[Double], queries: Array[Double],
      rho: Array[Double], xi: Array[Double], hidden: Array[Double]): Array[Double] = {
    require(!(length <= 0 || inputs <= 0 || heads <= 0 || width <= 0 || depth <= 0 || channels <= 0 ||
        weights.length != length * inputs || keys.length != heads * length * width ||
        values.length != heads * length * depth || recurrent.length != length * length ||
        projection.length != length * channels || bias.length != length || data.length != inputs ||
        queries.length != heads * width || rho.length != heads * depth || xi.length != channels ||
        hidden.length != length), "Invalid frame dimensions")
    val scores = new Array[Double](length)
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
        if (active == 0.0 || scores(j) > peak) {
          peak = scores(j)
        }
        active = 1.0
      }
      var total = 0.0
      for (j <- 0 until (length)) {
        scores(j) = math.exp(scores(j) - peak)
        total = total + scores(j)
      }
      if (total > 0.0) {
        for (j <- 0 until (length)) {
          scores(j) = scores(j) / total
        }
      }
      for (j <- 0 until (length)) {
        for (k <- 0 until (depth)) {
          result(j) = result(j) + scores(j) * (values((i * length + j) * depth + k) * rho(i * depth + k))
        }
      }
    }
    for (j <- 0 until (length)) {
      var z = bias(j)
      for (k <- 0 until (inputs)) {
        z = z + weights(j * inputs + k) * data(k)
      }
      for (k <- 0 until (length)) {
        z = z + recurrent(j * length + k) * hidden(k)
      }
      for (k <- 0 until (channels)) {
        z = z + projection(j * channels + k) * xi(k)
      }
      z = z + result(j)
      var gate = 0.0
      if (z >= 0.0) {
        gate = 1.0 / (1.0 + math.exp(-z))
      }
      if (z < 0.0) {
        gate = math.exp(z) / (1.0 + math.exp(z))
      }
      result(j) = gate
    }
    result
  }
}
