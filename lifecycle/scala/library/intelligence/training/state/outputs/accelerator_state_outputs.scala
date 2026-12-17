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

package outputs

import feedback.accelerator_state_feedback._

object accelerator_state_outputs {
  def evaluate(k: Matrix, a: Matrix, b: Matrix, c: Matrix, d: Matrix,
      u: Matrix, initial: Array[Double], steps: Int): (Array[Double], Array[Double]) = {
    val n = a.length
    shape(a, n, n)
    shape(b, n, k.length)
    shape(c, d.length, n)
    shape(d, d.length, k.length)
    shape(Array(initial), 1, n)
    require(steps >= 0 && u.length == k.length && (u.head.length == 1 || u.head.length > steps))
    shape(u, k.length, u.head.length)
    val cy = accelerator_state_matrix_output(k, c, d)
    val dy = accelerator_state_matrix_feedforward(k, d)
    val ax = correct(a, b, k, cy)
    val bx = correct(b, b, k, dy)
    def sample(l: Matrix, r: Matrix, x: Array[Double], step: Int): Array[Double] = {
      val t = if (u.head.length == 1) 0 else step
      Array.tabulate(l.length) { i =>
        x.indices.map(j => l(i)(j) * x(j)).sum + u.indices.map(j => r(i)(j) * u(j)(t)).sum
      }
    }
    val x = (0 until steps).foldLeft(initial.clone())((v, t) => sample(ax, bx, v, t))
    (x, sample(cy, dy, x, steps))
  }

  def accelerator_state_vector_state(k: Matrix, a: Matrix, b: Matrix, c: Matrix, d: Matrix,
      u: Matrix, initial: Array[Double], steps: Int): Array[Double] =
    evaluate(k, a, b, c, d, u, initial, steps)._1
  def accelerator_state_vector_output(k: Matrix, a: Matrix, b: Matrix, c: Matrix, d: Matrix,
      u: Matrix, initial: Array[Double], steps: Int): Array[Double] =
    evaluate(k, a, b, c, d, u, initial, steps)._2
}
