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

package ntm.intelligence.training.lstm.activation

object accelerator_lstm_activation_d_trainer {
  // Accumulate activation gradients for memory weights.
  // memory[t,h,n], upstream[t,m], inputs[t,m], candidate[t,m] -> result[m,h,n].
  def accelerator_lstm_activation_d_trainer(t: Int, h: Int, n: Int, m: Int, memory: Array[Double], upstream: Array[Double], inputs: Array[Double], candidate: Array[Double]): Array[Double] = {
    require(!(t <= 0 || h <= 0 || n <= 0 || m <= 0 || memory.length != t * h * n || upstream.length != t * m || inputs.length != t * m || candidate.length != t * m), "Invalid lstm_activation_d_trainer dimensions")
    val result = new Array[Double](m * h * n)
    var total: Double = 0.0
    var delta: Double = 0.0
    for (i <- 0 until m) {
      for (j <- 0 until h) {
        for (k <- 0 until n) {
          total = 0.0
          for (z <- 0 until t) {
            delta = (upstream((z) * m + i) * inputs((z) * m + i)) * (1.0 - (candidate((z) * m + i) * candidate((z) * m + i)))
            total = total + (delta * memory(((z) * h + j) * n + k))
          }
          result(((i) * h + j) * n + k) = total
        }
      }
    }
    result
  }
}
