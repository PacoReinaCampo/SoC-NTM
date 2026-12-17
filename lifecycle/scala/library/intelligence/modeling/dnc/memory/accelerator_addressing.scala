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

package ntm.intelligence.modeling.dnc.memory

object accelerator_addressing {
  // Combine content addressing with usage-based write allocation.
  // keys[n], strength, memory[m,n], usage[m], allocation_gate, write_gate -> result[m].
  def accelerator_addressing(n: Int, m: Int, keys: Array[Double], strength: Double, memory: Array[Double], usage: Array[Double], allocation_gate: Double, write_gate: Double): Array[Double] = {
    require(!(n <= 0 || m <= 0 || keys.length != n || memory.length != m * n || usage.length != m), "Invalid addressing dimensions")
    val scores = new Array[Double](m)
    val lookup = new Array[Double](m)
    val order = new Array[Int](m)
    val result = new Array[Double](m)
    var peak: Double = 0.0
    var total: Double = 0.0
    var prefix: Double = 0.0
    var dot: Double = 0.0
    var aa: Double = 0.0
    var bb: Double = 0.0
    var position: Int = 0
    var slot: Int = 0
    for (i <- 0 until m) {
      dot = 0.0
      aa = 0.0
      bb = 0.0
      for (j <- 0 until n) {
        dot = dot + (keys(j) * memory((i) * n + j))
        aa = aa + (keys(j) * keys(j))
        bb = bb + (memory((i) * n + j) * memory((i) * n + j))
      }
      scores(i) = (strength * dot) / (scala.math.sqrt((aa * bb)) + 1.0e-08)
    }
    peak = scores(0)
    for (i <- 0 until m) {
      if (scores(i) > peak) {
        peak = scores(i)
      }
    }
    total = 0.0
    for (i <- 0 until m) {
      scores(i) = scala.math.exp((scores(i) - peak))
      total = total + scores(i)
    }
    for (i <- 0 until m) {
      lookup(i) = scores(i) / total
    }
    for (i <- 0 until m) {
      position = 0
      for (j <- 0 until m) {
        if ((usage(j) < usage(i) || (usage(j) == usage(i) && j < i))) {
          position = position + 1
        }
      }
      order(position) = i
    }
    prefix = 1.0
    for (i <- 0 until m) {
      slot = order(i)
      result(slot) = (1.0 - usage(slot)) * prefix
      prefix = prefix * usage(slot)
    }
    for (i <- 0 until m) {
      result(i) = write_gate * ((allocation_gate * result(i)) + ((1.0 - allocation_gate) * lookup(i)))
    }
    result
  }
}
