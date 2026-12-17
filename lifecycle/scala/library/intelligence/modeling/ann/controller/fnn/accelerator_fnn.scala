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

package ntm.intelligence.modeling.ann.controller.fnn

object accelerator_fnn {
  // Two affine layers with a rectified hidden layer.
  // first[n,p], bias1[p], second[p,d], bias2[d], data[m,n] -> result[m,d].
  def accelerator_fnn(n: Int, p: Int, d: Int, m: Int, first: Array[Double], bias1: Array[Double], second: Array[Double], bias2: Array[Double], data: Array[Double]): Array[Double] = {
    require(!(n <= 0 || p <= 0 || d <= 0 || m <= 0 || first.length != n * p || bias1.length != p || second.length != p * d || bias2.length != d || data.length != m * n), "Invalid fnn dimensions")
    val hidden = new Array[Double](p)
    val result = new Array[Double](m * d)
    for (i <- 0 until m) {
      for (j <- 0 until p) {
        hidden(j) = bias1(j)
        for (k <- 0 until n) {
          hidden(j) = hidden(j) + (data((i) * n + k) * first((k) * p + j))
        }
        if (hidden(j) < 0.0) {
          hidden(j) = 0.0
        }
      }
      for (j <- 0 until d) {
        result((i) * d + j) = bias2(j)
        for (k <- 0 until p) {
          result((i) * d + j) = result((i) * d + j) + (hidden(k) * second((k) * d + j))
        }
      }
    }
    result
  }

  // PU-NTM frame in row-major order. Dimensions follow SIZE_L, X, R, W, M, S as applicable.
  // weights[length,inputs], keys[heads,length,width], values[heads,length,depth],
  // recurrent[length,length], projection[length,channels], bias[length], data[inputs],
  // queries[heads,width], rho[heads,depth], xi[channels], hidden[length] -> result[length].
  // Mode 0 selects standard products and mode 1 selects causal convolution.
  def evaluateFrame(length: Int, inputs: Int, heads: Int, width: Int, depth: Int, channels: Int,
      mode: Int, weights: Array[Double], keys: Array[Double], values: Array[Double],
      recurrent: Array[Double], projection: Array[Double], bias: Array[Double], data: Array[Double],
      queries: Array[Double], rho: Array[Double], xi: Array[Double], hidden: Array[Double]): Array[Double] = {
    require(!(length <= 0 || inputs <= 0 || heads <= 0 || width <= 0 || depth <= 0 || channels <= 0 ||
        mode < 0 || mode > 1 || weights.length != length * inputs ||
        keys.length != heads * length * width || values.length != heads * length * depth ||
        recurrent.length != length * length || projection.length != length * channels ||
        bias.length != length || data.length != inputs || queries.length != heads * width ||
        rho.length != heads * depth || xi.length != channels || hidden.length != length), "Invalid frame dimensions")
    val result = new Array[Double](length)
    for (j <- 0 until (length)) {
      var z = bias(j)
      if (mode == 0) {
        for (k <- 0 until (inputs)) {
          z = z + weights(j * inputs + k) * data(k)
        }
        for (i <- 0 until (heads)) {
          for (k <- 0 until (width)) {
            z = z + keys((i * length + j) * width + k) * queries(i * width + k)
          }
        }
        for (i <- 0 until (heads)) {
          for (k <- 0 until (depth)) {
            z = z + values((i * length + j) * depth + k) * rho(i * depth + k)
          }
        }
        for (k <- 0 until (channels)) {
          z = z + projection(j * channels + k) * xi(k)
        }
        for (k <- 0 until (length)) {
          z = z + recurrent(j * length + k) * hidden(k)
        }
      }
      if (mode == 1) {
        // Causal convolution along the position and head axes.
        for (t <- 0 until (j + 1)) {
          if (j - t < inputs) {
            for (k <- 0 until (inputs)) {
              z = z + weights(t * inputs + k) * data(j - t)
            }
          }
        }
        for (i <- 0 until (heads)) {
          for (g <- 0 until (i + 1)) {
            for (t <- 0 until (j + 1)) {
              if (j - t < width) {
                for (k <- 0 until (width)) {
                  z = z + keys((g * length + t) * width + k) * queries((i - g) * width + j - t)
                }
              }
            }
          }
        }
        for (i <- 0 until (heads)) {
          for (g <- 0 until (i + 1)) {
            for (t <- 0 until (j + 1)) {
              if (j - t < depth) {
                for (k <- 0 until (depth)) {
                  z = z + values((g * length + t) * depth + k) * rho((i - g) * depth + j - t)
                }
              }
            }
          }
        }
        for (t <- 0 until (j + 1)) {
          if (j - t < channels) {
            for (k <- 0 until (channels)) {
              z = z + projection(t * channels + k) * xi(j - t)
            }
          }
        }
        for (t <- 0 until (j + 1)) {
          for (k <- 0 until (length)) {
            z = z + recurrent(t * length + k) * hidden(j - t)
          }
        }
      }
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
