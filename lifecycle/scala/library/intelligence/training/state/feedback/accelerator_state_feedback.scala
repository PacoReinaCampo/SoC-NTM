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

package feedback

object accelerator_state_feedback {
  type Matrix = Array[Array[Double]]

  def shape(a: Matrix, n: Int, m: Int): Unit = {
    require(n > 0 && m > 0 && a.length == n &&
      a.forall(row => row.length == m && row.forall(java.lang.Double.isFinite)),
      "Expected a finite rectangular matrix")
  }

  private def solve(k: Matrix, d: Matrix, rhs: Matrix): Matrix = {
    val p = d.length
    val m = k.length
    shape(d, p, m)
    shape(k, m, p)
    require(rhs.length == p)
    shape(rhs, p, rhs.head.length)

    // Form [I + D K | rhs] and eliminate one pivot column at a time.
    val h = Array.tabulate(p) { i =>
      Array.tabulate(p)(j => (if (i == j) 1.0 else 0.0) +
        k.indices.map(r => d(i)(r) * k(r)(j)).sum) ++ rhs(i)
    }
    for (i <- h.indices) {
      val pivot = (i until p).maxBy(r => math.abs(h(r)(i)))
      val swap = h(pivot)
      h(pivot) = h(i)
      h(i) = swap
      val div = h(i)(i)
      require(div != 0, "Singular feedback loop")
      for (j <- i until h(i).length) h(i)(j) /= div
      for (r <- h.indices if r != i) {
        val scale = h(r)(i)
        for (j <- i until h(i).length) h(r)(j) -= scale * h(i)(j)
      }
    }
    h.map(_.drop(p))
  }

  def correct(base: Matrix, b: Matrix, k: Matrix, z: Matrix): Matrix = {
    shape(b, b.length, k.length)
    shape(base, b.length, z.head.length)
    shape(k, k.length, z.length)
    shape(z, z.length, z.head.length)
    val out = base.map(_.clone())
    for (i <- b.indices; q <- z.indices) {
      val bk = k.indices.map(j => b(i)(j) * k(j)(q)).sum
      for (j <- z(q).indices) out(i)(j) -= bk * z(q)(j)
    }
    out
  }

  def accelerator_state_matrix_state(k: Matrix, a: Matrix, b: Matrix, c: Matrix, d: Matrix): Matrix = {
    shape(a, b.length, b.length)
    correct(a, b, k, solve(k, d, c))
  }
  def accelerator_state_matrix_input(k: Matrix, b: Matrix, d: Matrix): Matrix =
    correct(b, b, k, solve(k, d, d))
  def accelerator_state_matrix_output(k: Matrix, c: Matrix, d: Matrix): Matrix = solve(k, d, c)
  def accelerator_state_matrix_feedforward(k: Matrix, d: Matrix): Matrix = solve(k, d, d)
}
