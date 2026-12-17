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

package ntm.application.algebra.matrix;

public final class test_matrix_algebra {
  public static void main(String[] args) {
    {
      double[] actual =
          ntm.library.algebra.matrix.accelerator_matrix_algebra.accelerator_matrix_multiplication(
              2, 2, 2, new double[] {0.5, 0.875, 0.375, 0.75, 0.25, 0.625, 0.125, 0.5});
      double[] expected = new double[] {0.4375, 0.28125, 0.15625, 0.0625};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("matrix_multiplication");
    }
    {
      double[] actual = ntm.library.algebra.matrix.accelerator_matrix_algebra.accelerator_matrix_summation(
          2, 2, 2, new double[] {0.5, 0.875, 0.375, 0.75, 0.25, 0.625, 0.125, 0.5});
      double[] expected = new double[] {1.375, 1.125, 0.875, 0.625};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("matrix_summation");
    }
    {
      double[] actual = ntm.library.algebra.matrix.accelerator_matrix_algebra.accelerator_matrix_convolution(
          2, 2, new double[] {0.375, 0.75, 0.25, 0.625}, new double[] {0.5, 0.875, 0.375, 0.75});
      double[] expected = new double[] {0.1875, 0.703125, 0.265625, 1.09375};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("matrix_convolution");
    }
    {
      double[] actual = ntm.library.algebra.matrix.accelerator_matrix_algebra.accelerator_matrix_integration(
          2, 2, new double[] {0.375, 0.75, 0.25, 0.625}, 0.5);
      double[] expected = new double[] {0.1875, 0.5625, 0.6875, 1.0};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("matrix_integration");
    }
    {
      double[] actual =
          ntm.library.algebra.matrix.accelerator_matrix_algebra.accelerator_matrix_differentiation(
              2, 2, new double[] {0.375, 0.75, 0.25, 0.625}, 0.5, 0.5, 0);
      double[] expected = new double[] {0.0, 0.0, -0.25, -0.25};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("matrix_differentiation");
    }
    {
      double[] actual = ntm.library.algebra.matrix.accelerator_matrix_algebra.accelerator_matrix_softmax(
          2, 2, new double[] {0.375, 0.75, 0.25, 0.625});
      double[] expected =
          new double[] {1.0, 0.5926665999540698, 0.2644194731816261, 0.2778365467729137};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("matrix_softmax");
    }
    {
      double[] actual = ntm.library.algebra.matrix.accelerator_matrix_algebra.accelerator_matrix_transpose(
          2, 2, new double[] {0.375, 0.75, 0.25, 0.625});
      double[] expected = new double[] {0.375, 0.25, 0.75, 0.625};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("matrix_transpose");
    }
    {
      double[] actual = ntm.library.algebra.matrix.accelerator_matrix_algebra.accelerator_matrix_product(
          2, 2, 2, new double[] {0.5, 0.875, 0.375, 0.75}, new double[] {0.625, 0.125, 0.5, 0.875});
      double[] expected = new double[] {0.75, 0.828125, 0.609375, 0.703125};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("matrix_product");
    }
    {
      double[] actual = ntm.library.algebra.matrix.accelerator_matrix_algebra.accelerator_matrix_inverse(
          2, new double[] {0.0, 0.625, 0.125, 1.5});
      double[] expected = new double[] {-19.200000000000003, 8.0, 1.6, 0.0};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("matrix_inverse");
    }
    {
      double[] actual =
          ntm.library.algebra.matrix.accelerator_matrix_algebra.accelerator_transpose_vector_product(
              2, 2, new double[] {0.375, 0.75}, new double[] {0.5, 0.875});
      double[] expected = new double[] {0.1875, 0.328125, 0.375, 0.65625};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("transpose_vector_product");
    }
    {
      double[] actual =
          ntm.library.algebra.matrix.accelerator_matrix_algebra.accelerator_matrix_vector_product(
              2, 2, new double[] {0.375, 0.75, 0.25, 0.625}, new double[] {0.5, 0.875});
      double[] expected = new double[] {0.84375, 0.671875};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("matrix_vector_product");
    }
    {
      double[] actual =
          ntm.library.algebra.matrix.accelerator_matrix_algebra.accelerator_matrix_vector_convolution(
              2, 2, new double[] {0.375, 0.75, 0.25, 0.625}, new double[] {0.5, 0.875});
      double[] expected = new double[] {0.890625, 1.546875};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("matrix_vector_convolution");
    }
  }
}
