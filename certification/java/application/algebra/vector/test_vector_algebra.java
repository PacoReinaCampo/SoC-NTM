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

package ntm.application.algebra.vector;

public final class test_vector_algebra {
  public static void main(String[] args) {
    {
      double[] actual =
          ntm.library.algebra.vector.accelerator_vector_algebra.accelerator_vector_multiplication(
              2, 2, new double[] {0.375, 0.75, 0.25, 0.625});
      double[] expected = new double[] {0.28125, 0.15625};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("vector_multiplication");
    }
    {
      double[] actual = ntm.library.algebra.vector.accelerator_vector_algebra.accelerator_vector_summation(
          2, 2, new double[] {0.375, 0.75, 0.25, 0.625});
      double[] expected = new double[] {1.125, 0.875};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("vector_summation");
    }
    {
      double[] actual = ntm.library.algebra.vector.accelerator_vector_algebra.accelerator_vector_convolution(
          2, new double[] {0.25, 0.625}, new double[] {0.375, 0.75});
      double[] expected = new double[] {0.09375, 0.421875};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("vector_convolution");
    }
    {
      double[] actual = ntm.library.algebra.vector.accelerator_vector_algebra.accelerator_vector_integration(
          2, new double[] {0.25, 0.625}, 0.5);
      double[] expected = new double[] {0.125, 0.4375};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("vector_integration");
    }
    {
      double[] actual =
          ntm.library.algebra.vector.accelerator_vector_algebra.accelerator_vector_differentiation(
              2, new double[] {0.25, 0.625}, 0.5);
      double[] expected = new double[] {0.0, 0.75};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("vector_differentiation");
    }
    {
      double[] actual = ntm.library.algebra.vector.accelerator_vector_algebra.accelerator_vector_softmax(
          2, new double[] {0.25, 0.625});
      double[] expected = new double[] {1.0, 0.5926665999540698};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("vector_softmax");
    }
    {
      double[] actual =
          new double[] {ntm.library.algebra.vector.accelerator_vector_algebra.accelerator_dot_product(
              2, new double[] {0.25, 0.625}, new double[] {0.375, 0.75})};
      double[] expected = new double[] {0.5625};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("dot_product");
    }
    {
      double[] actual =
          new double[] {ntm.library.algebra.vector.accelerator_vector_algebra.accelerator_vector_module(
              2, new double[] {0.25, 0.625})};
      double[] expected = new double[] {0.673145600891813};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("vector_module");
    }
    {
      double[] actual = new double[] {
          ntm.library.algebra.vector.accelerator_vector_algebra.accelerator_vector_cosine_similarity(
              2, new double[] {0.25, 0.625}, new double[] {0.375, 0.75})};
      double[] expected = new double[] {0.9965457582448797};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("vector_cosine_similarity");
    }
  }
}
