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
//              Discrete-time state-space model                                  //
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

package top

import feedback.accelerator_state_feedback.Matrix
import outputs.accelerator_state_outputs.evaluate

object accelerator_state_top {
  def accelerator_state_top(k: Matrix, a: Matrix, b: Matrix, c: Matrix, d: Matrix,
      u: Matrix, initial: Array[Double], steps: Int): (Array[Double], Array[Double]) =
    evaluate(k, a, b, c, d, u, initial, steps)

  def main(args: Array[String]): Unit = {
    def cell(x: Double): Matrix = Array(Array(x))
    val k = Array(Array(1.0), Array(-1.0))
    val a = Array(Array(1.0, 2.0), Array(0.0, 1.0))
    val b = Array(Array(1.0, 2.0), Array(3.0, 1.0))
    val c = Array(Array(2.0, -1.0))
    val d = Array(Array(2.0, 1.0))
    val u = Array(Array(1.0, -2.0, 3.0), Array(2.0, 1.0, 0.0))
    val (x, y) = accelerator_state_top(k, a, b, c, d, u, Array(1.0, -1.0), 2)
    require(x.sameElements(Array(9.0, -23.0)) && y(0) == 23.5)
    require(evaluate(k, a, b, c, d, u, Array(1.0, -1.0), 0)._2(0) == 3.5)
    for ((gain, state, output) <- Seq((0.0, 18.0, 74.0), (1.0, -9.0, -17.0))) {
      val (sx, sy) = evaluate(cell(gain), cell(2), cell(3), cell(4), cell(1), cell(2), Array(0.0), 2)
      require(sx(0) == state && sy(0) == output)
    }
    val (px, py) = evaluate(Array(Array(1.0, 1.0)), cell(1), cell(2),
      Array(Array(1.0), Array(3.0)), Array(Array(-1.0), Array(1.0)),
      Array(Array(1.0, 2.0, 3.0)), Array(2.0), 2)
    require(px(0) == 88 && py.sameElements(Array(437.0, -85.0)))
    println("PASS state top")
  }
}
