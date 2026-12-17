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

package ntm.math

object test_scalar_math {
  def main(args: Array[String]): Unit = {
    locally {
      val actual = Array(ntm.math.scalar.accelerator_scalar_math.accelerator_scalar_logistic_function(0.5))
      val expected = Array(0.6224593312018546)
      require(actual.length == expected.length)
      require(actual.zip(expected).forall { case (x, y) => scala.math.abs(x - y) < 1e-10 }, "scalar_logistic_function")
    }
    locally {
      val actual = Array(ntm.math.scalar.accelerator_scalar_math.accelerator_scalar_oneplus_function(0.5))
      val expected = Array(1.9740769841801067)
      require(actual.length == expected.length)
      require(actual.zip(expected).forall { case (x, y) => scala.math.abs(x - y) < 1e-10 }, "scalar_oneplus_function")
    }
    locally {
      val actual = Array(ntm.math.scalar.accelerator_scalar_math.accelerator_scalar_cosh_function(0.5))
      val expected = Array(1.1276259652063807)
      require(actual.length == expected.length)
      require(actual.zip(expected).forall { case (x, y) => scala.math.abs(x - y) < 1e-10 }, "scalar_cosh_function")
    }
    locally {
      val actual = Array(ntm.math.scalar.accelerator_scalar_math.accelerator_scalar_sinh_function(0.5))
      val expected = Array(0.5210953054937474)
      require(actual.length == expected.length)
      require(actual.zip(expected).forall { case (x, y) => scala.math.abs(x - y) < 1e-10 }, "scalar_sinh_function")
    }
    locally {
      val actual = Array(ntm.math.scalar.accelerator_scalar_math.accelerator_scalar_tanh_function(0.5))
      val expected = Array(0.46211715726000974)
      require(actual.length == expected.length)
      require(actual.zip(expected).forall { case (x, y) => scala.math.abs(x - y) < 1e-10 }, "scalar_tanh_function")
    }
    locally {
      val actual = Array(ntm.math.scalar.accelerator_scalar_math.accelerator_scalar_exponentiator_function(0.5))
      val expected = Array(1.6487212707001282)
      require(actual.length == expected.length)
      require(actual.zip(expected).forall { case (x, y) => scala.math.abs(x - y) < 1e-10 }, "scalar_exponentiator_function")
    }
    locally {
      val actual = Array(ntm.math.scalar.accelerator_scalar_math.accelerator_scalar_logarithm_function(0.5))
      val expected = Array(-0.6931471805599453)
      require(actual.length == expected.length)
      require(actual.zip(expected).forall { case (x, y) => scala.math.abs(x - y) < 1e-10 }, "scalar_logarithm_function")
    }
    locally {
      val actual = Array(ntm.math.scalar.accelerator_scalar_math.accelerator_scalar_mean_function(2, Array(0.75, 0.25)))
      val expected = Array(0.5)
      require(actual.length == expected.length)
      require(actual.zip(expected).forall { case (x, y) => scala.math.abs(x - y) < 1e-10 }, "scalar_mean_function")
    }
    locally {
      val actual = Array(ntm.math.scalar.accelerator_scalar_math.accelerator_scalar_deviation_function(2, Array(0.75, 0.25), 0.5))
      val expected = Array(0.25)
      require(actual.length == expected.length)
      require(actual.zip(expected).forall { case (x, y) => scala.math.abs(x - y) < 1e-10 }, "scalar_deviation_function")
    }
  }
}
