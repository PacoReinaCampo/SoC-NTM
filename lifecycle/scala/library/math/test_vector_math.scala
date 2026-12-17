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

object test_vector_math {
  def main(args: Array[String]): Unit = {
    locally {
      val actual = ntm.math.vector.accelerator_vector_math.accelerator_vector_logistic_function(3, Array(0.625, 0.125, 0.5))
      val expected = Array(0.6513548646660542, 0.5312093733737563, 0.6224593312018546)
      require(actual.length == expected.length)
      require(actual.zip(expected).forall { case (x, y) => scala.math.abs(x - y) < 1e-10 }, "vector_logistic_function")
    }
    locally {
      val actual = ntm.math.vector.accelerator_vector_math.accelerator_vector_oneplus_function(3, Array(0.625, 0.125, 0.5))
      val expected = Array(2.0537006782765186, 1.757599035317169, 1.9740769841801067)
      require(actual.length == expected.length)
      require(actual.zip(expected).forall { case (x, y) => scala.math.abs(x - y) < 1e-10 }, "vector_oneplus_function")
    }
    locally {
      val actual = ntm.math.vector.accelerator_vector_math.accelerator_vector_cosh_function(3, Array(0.625, 0.125, 0.5))
      val expected = Array(1.2017536929756063, 1.0078226778257109, 1.1276259652063807)
      require(actual.length == expected.length)
      require(actual.zip(expected).forall { case (x, y) => scala.math.abs(x - y) < 1e-10 }, "vector_cosh_function")
    }
    locally {
      val actual = ntm.math.vector.accelerator_vector_math.accelerator_vector_sinh_function(3, Array(0.625, 0.125, 0.5))
      val expected = Array(0.666492264456616, 0.12532577524111546, 0.5210953054937474)
      require(actual.length == expected.length)
      require(actual.zip(expected).forall { case (x, y) => scala.math.abs(x - y) < 1e-10 }, "vector_sinh_function")
    }
    locally {
      val actual = ntm.math.vector.accelerator_vector_math.accelerator_vector_tanh_function(3, Array(0.625, 0.125, 0.5))
      val expected = Array(0.5545997223493823, 0.1243530017715962, 0.46211715726000974)
      require(actual.length == expected.length)
      require(actual.zip(expected).forall { case (x, y) => scala.math.abs(x - y) < 1e-10 }, "vector_tanh_function")
    }
    locally {
      val actual = ntm.math.vector.accelerator_vector_math.accelerator_vector_exponentiator_function(3, Array(0.625, 0.125, 0.5))
      val expected = Array(1.8682459574322223, 1.1331484530668263, 1.6487212707001282)
      require(actual.length == expected.length)
      require(actual.zip(expected).forall { case (x, y) => scala.math.abs(x - y) < 1e-10 }, "vector_exponentiator_function")
    }
    locally {
      val actual = ntm.math.vector.accelerator_vector_math.accelerator_vector_logarithm_function(3, Array(0.625, 0.125, 0.5))
      val expected = Array(-0.4700036292457356, -2.0794415416798357, -0.6931471805599453)
      require(actual.length == expected.length)
      require(actual.zip(expected).forall { case (x, y) => scala.math.abs(x - y) < 1e-10 }, "vector_logarithm_function")
    }
    locally {
      val actual = ntm.math.vector.accelerator_vector_math.accelerator_vector_mean_function(3, 2, Array(0.75, 0.25, 0.625, 0.125, 0.5, 0.875))
      val expected = Array(0.5, 0.375, 0.6875)
      require(actual.length == expected.length)
      require(actual.zip(expected).forall { case (x, y) => scala.math.abs(x - y) < 1e-10 }, "vector_mean_function")
    }
    locally {
      val actual = ntm.math.vector.accelerator_vector_math.accelerator_vector_deviation_function(3, 2, Array(0.75, 0.25, 0.625, 0.125, 0.5, 0.875), Array(0.875, 0.375, 0.75))
      val expected = Array(0.45069390943299864, 0.25, 0.19764235376052372)
      require(actual.length == expected.length)
      require(actual.zip(expected).forall { case (x, y) => scala.math.abs(x - y) < 1e-10 }, "vector_deviation_function")
    }
  }
}
