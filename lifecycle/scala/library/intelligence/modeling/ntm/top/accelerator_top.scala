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

package ntm.intelligence.modeling.ntm.top

object accelerator_top {
  // Read external memory and project controller output.
  // keys[h,n], memory[m,n], projection[p,h,n], direct[p,d], hidden[d] -> result[p].
  def accelerator_top(h: Int, n: Int, m: Int, p: Int, d: Int, keys: Array[Double], memory: Array[Double], projection: Array[Double], direct: Array[Double], hidden: Array[Double]): Array[Double] = {
    require(!(h <= 0 || n <= 0 || m <= 0 || p <= 0 || d <= 0 || keys.length != h * n || memory.length != m * n || projection.length != p * h * n || direct.length != p * d || hidden.length != d), "Invalid top dimensions")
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
    result
  }

  // PU-NTM frame. Use flat row-major arrays and extents from 1 to 4.
  // Pass X, Y, N, W, L, R sizes and the W, K, U, V, D, B, X, P, Q input streams.
  // Return Y after the two updates of model_top. Each call starts from reset.
  // weights[neurons * inputs], keys[heads * neurons * width], recurrent[neurons * neurons],
  // projection[neurons * 2 * width], decoder[heads * neurons * (slots + width + 3)],
  // bias[neurons], data[inputs], readout[heads * outputs * width], direct[outputs * neurons] ->
  // result[outputs].
  def evaluateFrame(inputs: Int, outputs: Int, slots: Int, width: Int, neurons: Int, heads: Int,
      weights: Array[Double], keys: Array[Double], recurrent: Array[Double],
      projection: Array[Double], decoder: Array[Double], bias: Array[Double], data: Array[Double],
      readout: Array[Double], direct: Array[Double]): Array[Double] = {
    require(!(inputs > 4 || inputs <= 0 || outputs > 4 || outputs <= 0 || slots > 4 || slots <= 0 ||
        width > 4 || width <= 0 || neurons > 4 || neurons <= 0 || heads > 4 || heads <= 0 ||
        weights.length != neurons * inputs || keys.length != heads * neurons * width ||
        recurrent.length != neurons * neurons || projection.length != neurons * 2 * width ||
        decoder.length != heads * neurons * (slots + width + 3) || bias.length != neurons ||
        data.length != inputs || readout.length != heads * outputs * width ||
        direct.length != outputs * neurons), "Invalid frame dimensions")
    val hidden = new Array[Double](neurons)
    val following = new Array[Double](neurons)
    val xi = new Array[Double](2 * width)
    val rho = new Array[Double](heads * (slots + width + 3))
    val memory = new Array[Double](slots * width)
    val reads = new Array[Double](heads * width)
    val attention = new Array[Double](heads * slots)
    val result = new Array[Double](outputs)
    // SIZE_T_IN = 3. Reset is followed by two controller steps on the same input.
    for (l <- 0 until (neurons)) {
      hidden(l) = 0.0
    }
    for (j <- 0 until (slots * width)) {
      memory(j) = 0.0
    }
    for (j <- 0 until (heads * slots)) {
      attention(j) = 0.0
    }
    for (step <- 0 until (2)) {
      // XI packs the add vector followed by the erase vector. RHO is head-major.
      for (s <- 0 until (2 * width)) {
        var xiSum = 0.0
        for (l <- 0 until (neurons)) {
          xiSum = xiSum + projection(l * 2 * width + s) * hidden(l)
        }
        xi(s) = xiSum
      }
      for (i <- 0 until (heads)) {
        for (t <- 0 until (slots + width + 3)) {
          var rhoSum = 0.0
          for (l <- 0 until (neurons)) {
            rhoSum = rhoSum + decoder((i * neurons + l) * (slots + width + 3) + t) * hidden(l)
          }
          rho(i * (slots + width + 3) + t) = rhoSum
        }
      }
      // All heads use the previous weights. Apply every erase term before adding.
      for (j <- 0 until (slots)) {
        for (k <- 0 until (width)) {
          var mask = 1.0
          var addition = 0.0
          for (i <- 0 until (heads)) {
            mask = mask - attention(i * slots + j) * xi(width + k)
            addition = addition + attention(i * slots + j) * xi(k)
          }
          memory(j * width + k) = memory(j * width + k) * mask + addition
        }
      }
      for (i <- 0 until (heads)) {
        for (k <- 0 until (width)) {
          var readSum = 0.0
          for (j <- 0 until (slots)) {
            readSum = readSum + attention(i * slots + j) * memory(j * width + k)
          }
          reads(i * width + k) = readSum
        }
      }
      // Only the first address is consumed. At reset RHO is zero, so gamma is zero
      // and the normalized weights are uniform regardless of the initial memory.
      if (step == 0) {
        for (j <- 0 until (heads * slots)) {
          attention(j) = 1.0 / slots.toDouble
        }
      }
      // Compute every row from the same previous hidden vector.
      for (l <- 0 until (neurons)) {
        var activation = bias(l)
        for (x <- 0 until (inputs)) {
          activation = activation + weights(l * inputs + x) * data(x)
        }
        for (i <- 0 until (heads)) {
          for (k <- 0 until (width)) {
            activation = activation + keys((i * neurons + l) * width + k) * reads(i * width + k)
          }
          for (t <- 0 until (slots + width + 3)) {
            activation = activation + decoder((i * neurons + l) * (slots + width + 3) + t) * rho(i * (slots + width + 3) + t)
          }
        }
        for (s <- 0 until (2 * width)) {
          activation = activation + projection(l * 2 * width + s) * xi(s)
        }
        for (t <- 0 until (neurons)) {
          activation = activation + recurrent(l * neurons + t) * hidden(t)
        }
        val decay = scala.math.exp(-scala.math.abs(activation))
        following(l) = 1.0 / (1.0 + decay)
        if (activation < 0.0) {
          following(l) = decay / (1.0 + decay)
        }
      }
      for (l <- 0 until (neurons)) {
        hidden(l) = following(l)
      }
    }
    // P has axes R,Y,W. Q has axes Y,L.
    for (y <- 0 until (outputs)) {
      var projected = 0.0
      for (l <- 0 until (neurons)) {
        projected = projected + direct(y * neurons + l) * hidden(l)
      }
      for (i <- 0 until (heads)) {
        for (k <- 0 until (width)) {
          projected = projected + readout((i * outputs + y) * width + k) * reads(i * width + k)
        }
      }
      result(y) = projected
    }
    result
  }
}
