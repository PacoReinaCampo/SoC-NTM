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

package ntm.library.arithmetic;

public final class test_tensor_arithmetic {
  public static void main(String[] args) {
    {
      double[] actual = ntm.library.arithmetic.tensor.accelerator_tensor_arithmetic.accelerator_tensor_adder(2,
          2, 3, new double[] {0.875, 0.375, 0.75, 0.25, 0.625, 0.125, 0.5, 0.875, 0.375, 0.75, 0.25, 0.625},
          new double[] {0.125, 0.5, 0.875, 0.375, 0.75, 0.25, 0.625, 0.125, 0.5, 0.875, 0.375, 0.75});
      double[] expected =
          new double[] {1.0, 0.875, 1.625, 0.625, 1.375, 0.375, 1.125, 1.0, 0.875, 1.625, 0.625, 1.375};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("tensor_adder");
    }
    {
      double[] actual =
          ntm.library.arithmetic.tensor.accelerator_tensor_arithmetic.accelerator_tensor_subtractor(2, 2, 3,
              new double[] {0.875, 0.375, 0.75, 0.25, 0.625, 0.125, 0.5, 0.875, 0.375, 0.75, 0.25, 0.625},
              new double[] {0.125, 0.5, 0.875, 0.375, 0.75, 0.25, 0.625, 0.125, 0.5, 0.875, 0.375, 0.75});
      double[] expected = new double[] {
          0.75, -0.125, -0.125, -0.125, -0.125, -0.125, -0.125, 0.75, -0.125, -0.125, -0.125, -0.125};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("tensor_subtractor");
    }
    {
      double[] actual =
          ntm.library.arithmetic.tensor.accelerator_tensor_arithmetic.accelerator_tensor_multiplier(2, 2, 3,
              new double[] {0.875, 0.375, 0.75, 0.25, 0.625, 0.125, 0.5, 0.875, 0.375, 0.75, 0.25, 0.625},
              new double[] {0.125, 0.5, 0.875, 0.375, 0.75, 0.25, 0.625, 0.125, 0.5, 0.875, 0.375, 0.75});
      double[] expected = new double[] {0.109375, 0.1875, 0.65625, 0.09375, 0.46875, 0.03125, 0.3125,
          0.109375, 0.1875, 0.65625, 0.09375, 0.46875};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("tensor_multiplier");
    }
    {
      double[] actual =
          ntm.library.arithmetic.tensor.accelerator_tensor_arithmetic.accelerator_tensor_divider(2, 2, 3,
              new double[] {0.875, 0.375, 0.75, 0.25, 0.625, 0.125, 0.5, 0.875, 0.375, 0.75, 0.25, 0.625},
              new double[] {0.125, 0.5, 0.875, 0.375, 0.75, 0.25, 0.625, 0.125, 0.5, 0.875, 0.375, 0.75});
      double[] expected = new double[] {7.0, 0.75, 0.8571428571428571, 0.6666666666666666, 0.8333333333333334,
          0.5, 0.8, 7.0, 0.75, 0.8571428571428571, 0.6666666666666666, 0.8333333333333334};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("tensor_divider");
    }
  }
}
