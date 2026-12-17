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

package ntm.algebra

object test_vector_algebra {
  def main(args: Array[String]): Unit = {
    locally {
      val actual = ntm.algebra.vector.accelerator_vector_algebra.accelerator_vector_multiplication(3, 2, Array(0.75, 0.25, 0.625, 0.125, 0.5, 0.875))
      val expected = Array(0.1875, 0.078125, 0.4375)
      require(actual.length == expected.length)
      require(actual.zip(expected).forall { case (x, y) => scala.math.abs(x - y) < 1e-10 }, "vector_multiplication")
    }
    locally {
      val actual = ntm.algebra.vector.accelerator_vector_algebra.accelerator_vector_summation(3, 2, Array(0.75, 0.25, 0.625, 0.125, 0.5, 0.875))
      val expected = Array(1.0, 0.75, 1.375)
      require(actual.length == expected.length)
      require(actual.zip(expected).forall { case (x, y) => scala.math.abs(x - y) < 1e-10 }, "vector_summation")
    }
    locally {
      val actual = ntm.algebra.vector.accelerator_vector_algebra.accelerator_vector_convolution(3, Array(0.625, 0.125, 0.5), Array(0.75, 0.25, 0.625))
      val expected = Array(0.46875, 0.25, 0.796875)
      require(actual.length == expected.length)
      require(actual.zip(expected).forall { case (x, y) => scala.math.abs(x - y) < 1e-10 }, "vector_convolution")
    }
    locally {
      val actual = ntm.algebra.vector.accelerator_vector_algebra.accelerator_vector_integration(3, Array(0.625, 0.125, 0.5), 0.5)
      val expected = Array(0.3125, 0.375, 0.625)
      require(actual.length == expected.length)
      require(actual.zip(expected).forall { case (x, y) => scala.math.abs(x - y) < 1e-10 }, "vector_integration")
    }
    locally {
      val actual = ntm.algebra.vector.accelerator_vector_algebra.accelerator_vector_differentiation(3, Array(0.625, 0.125, 0.5), 0.5)
      val expected = Array(0.0, -1.0, 0.75)
      require(actual.length == expected.length)
      require(actual.zip(expected).forall { case (x, y) => scala.math.abs(x - y) < 1e-10 }, "vector_differentiation")
    }
    locally {
      val actual = ntm.algebra.vector.accelerator_vector_algebra.accelerator_vector_softmax(3, Array(0.625, 0.125, 0.5))
      val expected = Array(1.0, 0.37754066879814546, 0.3545548936268515)
      require(actual.length == expected.length)
      require(actual.zip(expected).forall { case (x, y) => scala.math.abs(x - y) < 1e-10 }, "vector_softmax")
    }
    locally {
      val actual = Array(ntm.algebra.vector.accelerator_vector_algebra.accelerator_dot_product(3, Array(0.625, 0.125, 0.5), Array(0.75, 0.25, 0.625)))
      val expected = Array(0.8125)
      require(actual.length == expected.length)
      require(actual.zip(expected).forall { case (x, y) => scala.math.abs(x - y) < 1e-10 }, "dot_product")
    }
    locally {
      val actual = Array(ntm.algebra.vector.accelerator_vector_algebra.accelerator_vector_module(3, Array(0.625, 0.125, 0.5)))
      val expected = Array(0.8100925873009825)
      require(actual.length == expected.length)
      require(actual.zip(expected).forall { case (x, y) => scala.math.abs(x - y) < 1e-10 }, "vector_module")
    }
    locally {
      val actual = Array(ntm.algebra.vector.accelerator_vector_algebra.accelerator_vector_cosine_similarity(3, Array(0.625, 0.125, 0.5), Array(0.75, 0.25, 0.625)))
      val expected = Array(0.9952267030562385)
      require(actual.length == expected.length)
      require(actual.zip(expected).forall { case (x, y) => scala.math.abs(x - y) < 1e-10 }, "vector_cosine_similarity")
    }
  }
}
