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

package ntm.arithmetic

object test_vector_arithmetic {
  def main(args: Array[String]): Unit = {
    locally {
      val actual = ntm.arithmetic.vector.accelerator_vector_arithmetic.accelerator_vector_adder(3, Array(0.625, 0.125, 0.5), Array(0.75, 0.25, 0.625))
      val expected = Array(1.375, 0.375, 1.125)
      require(actual.length == expected.length)
      require(actual.zip(expected).forall { case (x, y) => scala.math.abs(x - y) < 1e-10 }, "vector_adder")
    }
    locally {
      val actual = ntm.arithmetic.vector.accelerator_vector_arithmetic.accelerator_vector_subtractor(3, Array(0.625, 0.125, 0.5), Array(0.75, 0.25, 0.625))
      val expected = Array(-0.125, -0.125, -0.125)
      require(actual.length == expected.length)
      require(actual.zip(expected).forall { case (x, y) => scala.math.abs(x - y) < 1e-10 }, "vector_subtractor")
    }
    locally {
      val actual = ntm.arithmetic.vector.accelerator_vector_arithmetic.accelerator_vector_multiplier(3, Array(0.625, 0.125, 0.5), Array(0.75, 0.25, 0.625))
      val expected = Array(0.46875, 0.03125, 0.3125)
      require(actual.length == expected.length)
      require(actual.zip(expected).forall { case (x, y) => scala.math.abs(x - y) < 1e-10 }, "vector_multiplier")
    }
    locally {
      val actual = ntm.arithmetic.vector.accelerator_vector_arithmetic.accelerator_vector_divider(3, Array(0.625, 0.125, 0.5), Array(0.75, 0.25, 0.625))
      val expected = Array(0.8333333333333334, 0.5, 0.8)
      require(actual.length == expected.length)
      require(actual.zip(expected).forall { case (x, y) => scala.math.abs(x - y) < 1e-10 }, "vector_divider")
    }
  }
}
