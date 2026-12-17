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

package ntm.library.algebra;

public final class test_tensor_algebra {
  public static void main(String[] args) {
    {
      double[] actual =
          ntm.library.algebra.tensor.accelerator_tensor_algebra.accelerator_tensor_multiplication(2, 2, 3, 2,
              new double[] {0.125, 0.5, 0.875, 0.375, 0.75, 0.25, 0.625, 0.125, 0.5, 0.875, 0.375, 0.75, 0.25,
                  0.625, 0.125, 0.5, 0.875, 0.375, 0.75, 0.25, 0.625, 0.125, 0.5, 0.875});
      double[] expected = new double[] {0.0625, 0.328125, 0.1875, 0.078125, 0.4375, 0.28125, 0.15625, 0.0625,
          0.328125, 0.1875, 0.078125, 0.4375};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("tensor_multiplication");
    }
    {
      double[] actual =
          ntm.library.algebra.tensor.accelerator_tensor_algebra.accelerator_tensor_summation(2, 2, 3, 2,
              new double[] {0.125, 0.5, 0.875, 0.375, 0.75, 0.25, 0.625, 0.125, 0.5, 0.875, 0.375, 0.75, 0.25,
                  0.625, 0.125, 0.5, 0.875, 0.375, 0.75, 0.25, 0.625, 0.125, 0.5, 0.875});
      double[] expected =
          new double[] {0.625, 1.25, 1.0, 0.75, 1.375, 1.125, 0.875, 0.625, 1.25, 1.0, 0.75, 1.375};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("tensor_summation");
    }
    {
      double[] actual = ntm.library.algebra.tensor.accelerator_tensor_algebra.accelerator_tensor_convolution(2,
          2, 3, new double[] {0.875, 0.375, 0.75, 0.25, 0.625, 0.125, 0.5, 0.875, 0.375, 0.75, 0.25, 0.625},
          new double[] {0.125, 0.5, 0.875, 0.375, 0.75, 0.25, 0.625, 0.125, 0.5, 0.875, 0.375, 0.75});
      double[] expected = new double[] {0.109375, 0.484375, 1.046875, 0.359375, 1.0, 1.328125, 0.609375,
          0.703125, 1.875, 1.203125, 2.1875, 3.515625};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("tensor_convolution");
    }
    {
      double[] actual = ntm.library.algebra.tensor.accelerator_tensor_algebra.accelerator_tensor_integration(2,
          2, 3, new double[] {0.875, 0.375, 0.75, 0.25, 0.625, 0.125, 0.5, 0.875, 0.375, 0.75, 0.25, 0.625},
          0.5);
      double[] expected =
          new double[] {0.4375, 0.625, 1.0, 1.125, 1.4375, 1.5, 1.75, 2.1875, 2.375, 2.75, 2.875, 3.1875};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("tensor_integration");
    }
    {
      double[] actual =
          ntm.library.algebra.tensor.accelerator_tensor_algebra.accelerator_tensor_differentiation(2, 2, 3,
              new double[] {0.875, 0.375, 0.75, 0.25, 0.625, 0.125, 0.5, 0.875, 0.375, 0.75, 0.25, 0.625},
              0.5, 0.5, 0.5, 0);
      double[] expected = new double[] {0.0, 0.0, 0.0, 0.0, 0.0, 0.0, -0.75, 1.0, -0.75, 1.0, -0.75, 1.0};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("tensor_differentiation");
    }
    {
      double[] actual = ntm.library.algebra.tensor.accelerator_tensor_algebra.accelerator_tensor_softmax(2, 2,
          3, new double[] {0.875, 0.375, 0.75, 0.25, 0.625, 0.125, 0.5, 0.875, 0.375, 0.75, 0.25, 0.625});
      double[] expected = new double[] {1.0, 0.3775406687981454, 0.3545548936268515,
          0.17698752670277373, 0.20478106733601847, 0.11048330672892029, 0.13848972593727385,
          0.1677079765219378, 0.09232838371129509, 0.11842777319199922, 0.06701629022256282, 0.08884501583384215};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("tensor_softmax");
    }
    {
      double[] actual = ntm.library.algebra.tensor.accelerator_tensor_algebra.accelerator_tensor_transpose(2,
          2, 3, new double[] {0.875, 0.375, 0.75, 0.25, 0.625, 0.125, 0.5, 0.875, 0.375, 0.75, 0.25, 0.625});
      double[] expected =
          new double[] {0.875, 0.25, 0.375, 0.625, 0.75, 0.125, 0.5, 0.75, 0.875, 0.25, 0.375, 0.625};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("tensor_transpose");
    }
    {
      double[] actual = ntm.library.algebra.tensor.accelerator_tensor_algebra.accelerator_tensor_product(2, 2,
          3, 3, new double[] {0.875, 0.375, 0.75, 0.25, 0.625, 0.125, 0.5, 0.875, 0.375, 0.75, 0.25, 0.625},
          new double[] {0.125, 0.5, 0.875, 0.375, 0.75, 0.25, 0.625, 0.125, 0.5, 0.875, 0.375, 0.75, 0.25,
              0.625, 0.125, 0.5, 0.875, 0.375});
      double[] expected = new double[] {0.71875, 0.8125, 1.234375, 0.34375, 0.609375, 0.4375, 0.84375, 1.0625,
          0.625, 1.03125, 0.984375, 0.828125};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("tensor_product");
    }
    {
      double[] actual = ntm.library.algebra.tensor.accelerator_tensor_algebra.accelerator_tensor_inverse(2, 3,
          new double[] {1.75, 0.25, 0.625, 0.125, 1.5, 0.875, 0.375, 0.75, 1.25, 1.625, 0.125, 0.5, 0.875,
              1.375, 0.75, 0.25, 0.625, 1.125});
      double[] expected = new double[] {0.6473029045643153, 0.08298755186721989, -0.38174273858921154,
          0.09128630705394189, 1.0373443983402488, -0.771784232365145, -0.2489626556016597,
          -0.6473029045643152, 1.3775933609958504, 0.6146993318485524, 0.09799554565701553,
          -0.3385300668151447, -0.4543429844097996, 0.9710467706013362, -0.44543429844097987,
          0.11581291759465477, -0.5612472160356345, 1.2115812917594653};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("tensor_inverse");
    }
    {
      double[] actual =
          ntm.library.algebra.tensor.accelerator_tensor_algebra.accelerator_tensor_matrix_product(2, 2, 3,
              new double[] {0.875, 0.375, 0.75, 0.25, 0.625, 0.125, 0.5, 0.875, 0.375, 0.75, 0.25, 0.625},
              new double[] {0.125, 0.5, 0.875, 0.375, 0.75, 0.25});
      double[] expected = new double[] {0.953125, 0.453125, 0.9375, 0.625};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("tensor_matrix_product");
    }
    {
      double[] actual =
          ntm.library.algebra.tensor.accelerator_tensor_algebra.accelerator_tensor_matrix_convolution(2, 2, 3,
              new double[] {0.875, 0.375, 0.75, 0.25, 0.625, 0.125, 0.5, 0.875, 0.375, 0.75, 0.25, 0.625},
              new double[] {0.125, 0.5, 0.875, 0.375});
      double[] expected = new double[] {0.515625, 2.328125, 4.0625, 5.640625};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("tensor_matrix_convolution");
    }
  }
}
