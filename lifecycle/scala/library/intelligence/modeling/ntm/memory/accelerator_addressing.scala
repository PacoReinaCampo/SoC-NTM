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

package ntm.intelligence.modeling.ntm.memory

object accelerator_addressing {
  // Interpolate, apply the causal shift and normalize each head.
  // keys[n], strength, gate, shift[m], gamma, memory[m,n], previous[m] -> result[m].
  def accelerator_addressing(n: Int, m: Int, keys: Array[Double], strength: Double, gate: Double, shift: Array[Double], gamma: Double, memory: Array[Double], previous: Array[Double]): Array[Double] = {
    require(!(n <= 0 || m <= 0 || keys.length != n || shift.length != m || memory.length != m * n || previous.length != m), "Invalid addressing dimensions")
    val scores = new Array[Double](m)
    val lookup = new Array[Double](m)
    val result = new Array[Double](m)
    var peak: Double = 0.0
    var total: Double = 0.0
    var dot: Double = 0.0
    var aa: Double = 0.0
    var bb: Double = 0.0
    var shifted: Double = 0.0
    peak = 0.0
    total = 0.0
    for (i <- 0 until m) {
      dot = 0.0
      aa = 0.0
      bb = 0.0
      for (j <- 0 until n) {
        dot = dot + (keys(j) * memory((i) * n + j))
        aa = aa + (keys(j) * keys(j))
        bb = bb + (memory((i) * n + j) * memory((i) * n + j))
      }
      scores(i) = 0.0
      if ((aa > 0.0 && bb > 0.0)) {
        scores(i) = strength * (dot / (scala.math.sqrt(aa) * scala.math.sqrt(bb)))
      }
    }
    for (i <- 0 until m) {
      if (total == 0.0) {
        peak = scores(i)
      }
      if (scores(i) > peak) {
        total = total * scala.math.exp((peak - scores(i)))
        peak = scores(i)
      }
      scores(i) = scala.math.exp((scores(i) - peak))
      total = total + scores(i)
      lookup(i) = ((gate * scores(i)) / total) + ((1.0 - gate) * previous(i))
    }
    require(gamma >= 0.0, "addressing")
    total = 0.0
    for (i <- 0 until m) {
      shifted = 0.0
      for (j <- 0 until (i + 1)) {
        shifted = shifted + (lookup(j) * shift((i - j)))
      }
      if (gamma == 0.0) {
        result(i) = 1.0
      } else {
        require(shifted >= 0.0, "addressing")
        if (shifted > 0.0) {
          result(i) = scala.math.exp((gamma * scala.math.log(shifted)))
        }
      }
      total = total + result(i)
    }
    if (total > 0.0) {
      for (i <- 0 until m) {
        result(i) = result(i) / total
      }
    }
    result
  }

  // PU-NTM frame. Use flat row-major arrays and extents from 1 to 4.
  // Pass N, W, R sizes. Each head has its own shift and previous weights.
  // Use nonnegative gates, weights, shifts and exponents. Gamma zero resets a head.
  // keys[heads * width], strength[heads], gate[heads], shift[heads * slots], gamma[heads],
  // memory[slots * width], previous[heads * slots] -> result[heads * slots].
  def evaluateFrame(slots: Int, width: Int, heads: Int, keys: Array[Double], strength: Array[Double],
      gate: Array[Double], shift: Array[Double], gamma: Array[Double], memory: Array[Double],
      previous: Array[Double]): Array[Double] = {
    require(!(slots > 4 || slots <= 0 || width > 4 || width <= 0 || heads > 4 || heads <= 0 ||
        keys.length != heads * width || strength.length != heads || gate.length != heads ||
        shift.length != heads * slots || gamma.length != heads || memory.length != slots * width ||
        previous.length != heads * slots), "Invalid frame dimensions")
    val scores = new Array[Double](slots)
    val mixed = new Array[Double](slots)
    val result = new Array[Double](heads * slots)
    // Carry the prefix denominator across heads as in function_matrix_softmax.
    var peak = 0.0
    var total = 0.0
    for (i <- 0 until (heads)) {
      for (j <- 0 until (slots)) {
        var dot = 0.0
        var keyNorm = 0.0
        var rowNorm = 0.0
        for (k <- 0 until (width)) {
          val keyValue = keys(i * width + k)
          val cellValue = memory(j * width + k)
          dot = dot + keyValue * cellValue
          keyNorm = keyNorm + keyValue * keyValue
          rowNorm = rowNorm + cellValue * cellValue
        }
        scores(j) = 0.0
        if (keyNorm > 0.0 && rowNorm > 0.0) {
          scores(j) = strength(i) * (dot / (scala.math.sqrt(keyNorm) * scala.math.sqrt(rowNorm)))
        }
      }
      for (j <- 0 until (slots)) {
        if (total == 0.0) {
          peak = scores(j)
        }
        if (scores(j) > peak) {
          total = total * scala.math.exp(peak - scores(j))
          peak = scores(j)
        }
        scores(j) = scala.math.exp(scores(j) - peak)
        total = total + scores(j)
        mixed(j) = gate(i) * (scores(j) / total) + (1.0 - gate(i)) * previous(i * slots + j)
      }
      // The HDL convolution truncates each sum at the current memory location.
      var weightSum = 0.0
      for (j <- 0 until (slots)) {
        var shifted = 0.0
        for (t <- 0 until (j + 1)) {
          shifted = shifted + mixed(t) * shift(i * slots + j - t)
        }
        result(i * slots + j) = 0.0
        if (gamma(i) == 0.0) {
          result(i * slots + j) = 1.0
        }
        if (gamma(i) > 0.0 && shifted > 0.0) {
          result(i * slots + j) = scala.math.exp(gamma(i) * scala.math.log(shifted))
        }
        weightSum = weightSum + result(i * slots + j)
      }
      if (weightSum > 0.0) {
        for (j <- 0 until (slots)) {
          result(i * slots + j) = result(i * slots + j) / weightSum
        }
      }
    }
    result
  }
}
