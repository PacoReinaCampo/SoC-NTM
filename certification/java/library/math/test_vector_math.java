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

package ntm.library.math;

public final class test_vector_math {
  public static void main(String[] args) {
    {
      double[] actual = ntm.library.math.vector.accelerator_vector_math.accelerator_vector_logistic_function(
          3, new double[] {0.625, 0.125, 0.5});
      double[] expected = new double[] {0.6513548646660542, 0.5312093733737563, 0.6224593312018546};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("vector_logistic_function");
    }
    {
      double[] actual = ntm.library.math.vector.accelerator_vector_math.accelerator_vector_oneplus_function(
          3, new double[] {0.625, 0.125, 0.5});
      double[] expected = new double[] {2.0537006782765186, 1.757599035317169, 1.9740769841801067};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("vector_oneplus_function");
    }
    {
      double[] actual = ntm.library.math.vector.accelerator_vector_math.accelerator_vector_cosh_function(
          3, new double[] {0.625, 0.125, 0.5});
      double[] expected = new double[] {1.2017536929756063, 1.0078226778257109, 1.1276259652063807};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("vector_cosh_function");
    }
    {
      double[] actual = ntm.library.math.vector.accelerator_vector_math.accelerator_vector_sinh_function(
          3, new double[] {0.625, 0.125, 0.5});
      double[] expected = new double[] {0.666492264456616, 0.12532577524111546, 0.5210953054937474};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("vector_sinh_function");
    }
    {
      double[] actual = ntm.library.math.vector.accelerator_vector_math.accelerator_vector_tanh_function(
          3, new double[] {0.625, 0.125, 0.5});
      double[] expected = new double[] {0.5545997223493823, 0.1243530017715962, 0.46211715726000974};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("vector_tanh_function");
    }
    {
      double[] actual =
          ntm.library.math.vector.accelerator_vector_math.accelerator_vector_exponentiator_function(
              3, new double[] {0.625, 0.125, 0.5});
      double[] expected = new double[] {1.8682459574322223, 1.1331484530668263, 1.6487212707001282};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("vector_exponentiator_function");
    }
    {
      double[] actual = ntm.library.math.vector.accelerator_vector_math.accelerator_vector_logarithm_function(
          3, new double[] {0.625, 0.125, 0.5});
      double[] expected = new double[] {-0.4700036292457356, -2.0794415416798357, -0.6931471805599453};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("vector_logarithm_function");
    }
    {
      double[] actual = ntm.library.math.vector.accelerator_vector_math.accelerator_vector_mean_function(
          3, 2, new double[] {0.75, 0.25, 0.625, 0.125, 0.5, 0.875});
      double[] expected = new double[] {0.5, 0.375, 0.6875};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("vector_mean_function");
    }
    {
      double[] actual = ntm.library.math.vector.accelerator_vector_math.accelerator_vector_deviation_function(
          3, 2, new double[] {0.75, 0.25, 0.625, 0.125, 0.5, 0.875}, new double[] {0.875, 0.375, 0.75});
      double[] expected = new double[] {0.45069390943299864, 0.25, 0.19764235376052372};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("vector_deviation_function");
    }
  }
}
