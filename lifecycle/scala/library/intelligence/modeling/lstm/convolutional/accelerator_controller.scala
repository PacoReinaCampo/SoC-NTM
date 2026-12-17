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

package ntm.intelligence.modeling.lstm.convolutional

object accelerator_controller {
  // Convolutional LSTM step with candidate, input, forget and output rows.
  // weights[4,m,n], recurrent[4,m,m], bias[4,m], previous[m], hidden[m], data[n] -> result[m].
  def accelerator_controller(m: Int, n: Int, weights: Array[Double], recurrent: Array[Double], bias: Array[Double], previous: Array[Double], hidden: Array[Double], data: Array[Double]): Array[Double] = {
    require(!(m <= 0 || n <= 0 || weights.length != 4 * m * n || recurrent.length != 4 * m * m || bias.length != 4 * m || previous.length != m || hidden.length != m || data.length != n), "Invalid controller dimensions")
    val gates = new Array[Double](4)
    val result = new Array[Double](m)
    var cell: Double = 0.0
    var value: Double = 0.0
    for (i <- 0 until m) {
      for (z <- 0 until 4) {
        value = bias((z) * m + i)
        for (j <- 0 until n) {
          value = value + (weights(((z) * m + i) * n + j) * data((((i + n) - j) % n)))
        }
        for (j <- 0 until m) {
          value = value + (recurrent(((z) * m + i) * m + j) * hidden((((i + m) - j) % m)))
        }
        if (z == 0) {
          gates(z) = scala.math.tanh(value)
        } else {
          gates(z) = 0.5 + (0.5 * scala.math.tanh((value * 0.5)))
        }
      }
      cell = (gates(2) * previous(i)) + (gates(1) * gates(0))
      result(i) = gates(3) * scala.math.tanh(cell)
    }
    result
  }
}
