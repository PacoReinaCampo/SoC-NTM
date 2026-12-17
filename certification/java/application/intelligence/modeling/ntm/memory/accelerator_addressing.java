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

package ntm.application.intelligence.modeling.ntm.memory;

public final class accelerator_addressing {
  public static void main(String[] args) {
    {
      double[] actual =
          ntm.library.intelligence.modeling.ntm.memory.accelerator_vector_content_based_addressing
              .accelerator_vector_content_based_addressing(
                  2, 2, new double[] {0.375, 0.75}, 0.5, new double[] {0.625, 0.125, 0.5, 0.875});
      double[] expected = new double[] {1.0, 0.5479174571414954};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("vector_content_based_addressing");
    }
    {
      double[] actual =
          ntm.library.intelligence.modeling.ntm.memory.accelerator_matrix_content_based_addressing
              .accelerator_matrix_content_based_addressing(2, 2, 2, new double[] {0.5, 0.875, 0.375, 0.75},
                  new double[] {0.625, 0.125}, new double[] {0.75, 0.25, 0.625, 0.125});
      double[] expected =
          new double[] {1.0, 0.48618155591529183, 0.2605190043801861, 0.20477305243769692};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("matrix_content_based_addressing");
    }
    {
      double[] actual =
          ntm.library.intelligence.modeling.ntm.memory.accelerator_addressing.accelerator_addressing(2, 2,
              new double[] {0.375, 0.75}, 0.5, 0.5, new double[] {0.75, 0.25}, 1.25,
              new double[] {0.125, 0.5, 0.875, 0.375}, new double[] {0.25, 0.625});
      double[] expected = new double[] {0.4401839684682953, 0.5598160315317047};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("addressing");
    }

    // PU-NTM reset case.
    {
      double[] actual = ntm.library.intelligence.modeling.ntm.memory.accelerator_addressing.evaluateFrame(
          2, 1, 1, new double[]{0.375}, new double[]{0.0}, new double[]{0.25}, new double[]{0.375,
          0.125}, new double[]{0.0}, new double[]{0.25, 0.125}, new double[]{0.375, 0.375});
      double[] expected = new double[]{0.5, 0.5};
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10)) throw new AssertionError("addressing frame");
    }

    // PU-NTM asymmetric multi-head case.
    {
      double[] actual = ntm.library.intelligence.modeling.ntm.memory.accelerator_addressing.evaluateFrame(
          3, 2, 2, new double[]{0.25, 0.25, 0.375, 0.0}, new double[]{0.25, 0.125}, new
          double[]{0.5, 0.5}, new double[]{0.0, 0.25, 0.5, 0.0, 0.5, 0.0}, new double[]{1.0,
          1.25}, new double[]{0.375, 0.125, 0.375, 0.5, 0.5, 0.0}, new double[]{0.375, 0.0,
          0.0, 0.25, 0.375, 0.25});
      double[] expected = new double[]{0.0, 0.29691404641046865, 0.7030859535895313, 0.0, 0.4551059056587813, 0.5448940943412186};
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10)) throw new AssertionError("addressing frame");
    }
  }
}
