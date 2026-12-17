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

package ntm.application.math.scalar;

public final class test_scalar_math {
  public static void main(String[] args) {
    {
      double[] actual = new double[] {
          ntm.library.math.scalar.accelerator_scalar_math.accelerator_scalar_logistic_function(0.5)};
      double[] expected = new double[] {0.6224593312018546};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("scalar_logistic_function");
    }
    {
      double[] actual = new double[] {
          ntm.library.math.scalar.accelerator_scalar_math.accelerator_scalar_oneplus_function(0.5)};
      double[] expected = new double[] {1.9740769841801067};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("scalar_oneplus_function");
    }
    {
      double[] actual =
          new double[] {ntm.library.math.scalar.accelerator_scalar_math.accelerator_scalar_cosh_function(0.5)};
      double[] expected = new double[] {1.1276259652063807};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("scalar_cosh_function");
    }
    {
      double[] actual =
          new double[] {ntm.library.math.scalar.accelerator_scalar_math.accelerator_scalar_sinh_function(0.5)};
      double[] expected = new double[] {0.5210953054937474};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("scalar_sinh_function");
    }
    {
      double[] actual =
          new double[] {ntm.library.math.scalar.accelerator_scalar_math.accelerator_scalar_tanh_function(0.5)};
      double[] expected = new double[] {0.46211715726000974};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("scalar_tanh_function");
    }
    {
      double[] actual = new double[] {
          ntm.library.math.scalar.accelerator_scalar_math.accelerator_scalar_exponentiator_function(0.5)};
      double[] expected = new double[] {1.6487212707001282};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("scalar_exponentiator_function");
    }
    {
      double[] actual = new double[] {
          ntm.library.math.scalar.accelerator_scalar_math.accelerator_scalar_logarithm_function(0.5)};
      double[] expected = new double[] {-0.6931471805599453};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("scalar_logarithm_function");
    }
    {
      double[] actual =
          new double[] {ntm.library.math.scalar.accelerator_scalar_math.accelerator_scalar_mean_function(
              2, new double[] {0.25, 0.625})};
      double[] expected = new double[] {0.4375};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("scalar_mean_function");
    }
    {
      double[] actual =
          new double[] {ntm.library.math.scalar.accelerator_scalar_math.accelerator_scalar_deviation_function(
              2, new double[] {0.25, 0.625}, 0.5)};
      double[] expected = new double[] {0.19764235376052372};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("scalar_deviation_function");
    }
  }
}
