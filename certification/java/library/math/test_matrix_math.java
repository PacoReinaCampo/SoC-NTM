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

public final class test_matrix_math {
  public static void main(String[] args) {
    {
      double[] actual = ntm.library.math.matrix.accelerator_matrix_math.accelerator_matrix_logistic_function(
          2, 3, new double[] {0.75, 0.25, 0.625, 0.125, 0.5, 0.875});
      double[] expected = new double[] {0.679178699175393, 0.5621765008857981, 0.6513548646660542,
          0.5312093733737563, 0.6224593312018546, 0.7057850278370112};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("matrix_logistic_function");
    }
    {
      double[] actual = ntm.library.math.matrix.accelerator_matrix_math.accelerator_matrix_oneplus_function(
          2, 3, new double[] {0.75, 0.25, 0.625, 0.125, 0.5, 0.875});
      double[] expected = new double[] {2.1368710061149, 1.8259394198788437, 2.0537006782765186,
          1.757599035317169, 1.9740769841801067, 2.223444581005056};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("matrix_oneplus_function");
    }
    {
      double[] actual = ntm.library.math.matrix.accelerator_matrix_math.accelerator_matrix_cosh_function(
          2, 3, new double[] {0.75, 0.25, 0.625, 0.125, 0.5, 0.875});
      double[] expected = new double[] {1.2946832846768448, 1.0314130998795732, 1.2017536929756063,
          1.0078226778257109, 1.1276259652063807, 1.4078686568228032};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("matrix_cosh_function");
    }
    {
      double[] actual = ntm.library.math.matrix.accelerator_matrix_math.accelerator_matrix_sinh_function(
          2, 3, new double[] {0.75, 0.25, 0.625, 0.125, 0.5, 0.875});
      double[] expected = new double[] {0.82231673193583, 0.2526123168081683, 0.666492264456616,
          0.12532577524111546, 0.5210953054937474, 0.9910066371442947};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("matrix_sinh_function");
    }
    {
      double[] actual = ntm.library.math.matrix.accelerator_matrix_math.accelerator_matrix_tanh_function(
          2, 3, new double[] {0.75, 0.25, 0.625, 0.125, 0.5, 0.875});
      double[] expected = new double[] {0.6351489523872873, 0.24491866240370913, 0.5545997223493823,
          0.1243530017715962, 0.46211715726000974, 0.7039056039366212};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("matrix_tanh_function");
    }
    {
      double[] actual =
          ntm.library.math.matrix.accelerator_matrix_math.accelerator_matrix_exponentiator_function(
              2, 3, new double[] {0.75, 0.25, 0.625, 0.125, 0.5, 0.875});
      double[] expected = new double[] {2.117000016612675, 1.2840254166877414, 1.8682459574322223,
          1.1331484530668263, 1.6487212707001282, 2.398875293967098};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("matrix_exponentiator_function");
    }
    {
      double[] actual = ntm.library.math.matrix.accelerator_matrix_math.accelerator_matrix_logarithm_function(
          2, 3, new double[] {0.75, 0.25, 0.625, 0.125, 0.5, 0.875});
      double[] expected = new double[] {-0.2876820724517809, -1.3862943611198906, -0.4700036292457356,
          -2.0794415416798357, -0.6931471805599453, -0.13353139262452263};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("matrix_logarithm_function");
    }
    {
      double[] actual = ntm.library.math.matrix.accelerator_matrix_math.accelerator_matrix_mean_function(2, 3,
          2, new double[] {0.875, 0.375, 0.75, 0.25, 0.625, 0.125, 0.5, 0.875, 0.375, 0.75, 0.25, 0.625});
      double[] expected = new double[] {0.625, 0.5, 0.375, 0.6875, 0.5625, 0.4375};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("matrix_mean_function");
    }
    {
      double[] actual =
          ntm.library.math.matrix.accelerator_matrix_math.accelerator_matrix_deviation_function(2, 3, 2,
              new double[] {0.875, 0.375, 0.75, 0.25, 0.625, 0.125, 0.5, 0.875, 0.375, 0.75, 0.25, 0.625},
              new double[] {0.125, 0.5, 0.875, 0.375, 0.75, 0.25});
      double[] expected = new double[] {0.5590169943749475, 0.25, 0.5590169943749475, 0.3644344934278313,
          0.2651650429449553, 0.2651650429449553};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("matrix_deviation_function");
    }
  }
}
