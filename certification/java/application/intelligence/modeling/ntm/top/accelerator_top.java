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

package ntm.application.intelligence.modeling.ntm.top;

public final class accelerator_top {
  public static void main(String[] args) {
    {
      double[] actual =
          ntm.library.intelligence.modeling.ntm.top.accelerator_interface_vector.accelerator_interface_vector(
              2, 2, new double[] {0.375, 0.75, 0.25, 0.625}, new double[] {0.5, 0.875});
      double[] expected = new double[] {0.84375, 0.671875};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("interface_vector");
    }
    {
      double[] actual =
          ntm.library.intelligence.modeling.ntm.top.accelerator_interface_matrix.accelerator_interface_matrix(
              2, 2, 2, new double[] {0.5, 0.875, 0.375, 0.75, 0.25, 0.625, 0.125, 0.5},
              new double[] {0.625, 0.125});
      double[] expected = new double[] {0.421875, 0.328125, 0.234375, 0.140625};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("interface_matrix");
    }
    {
      double[] actual =
          ntm.library.intelligence.modeling.ntm.top.accelerator_output_vector.accelerator_output_vector(2, 2,
              2, 2, new double[] {0.625, 0.125, 0.5, 0.875, 0.375, 0.75, 0.25, 0.625},
              new double[] {0.75, 0.25, 0.625, 0.125}, new double[] {0.875, 0.375, 0.75, 0.25},
              new double[] {0.125, 0.5});
      double[] expected = new double[] {1.21875, 0.921875};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("output_vector");
    }
    {
      double[] actual =
          ntm.library.intelligence.modeling.ntm.top.accelerator_interface_top.accelerator_interface_top(
              2, 2, 2, new double[] {0.5, 0.875, 0.375, 0.75}, new double[] {0.625, 0.125, 0.5, 0.875});
      double[] expected =
          new double[] {0.5495692405381538, 0.5775845567710773, 0.551230753215612, 0.5676154807063281};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("interface_top");
    }
    {
      double[] actual = ntm.library.intelligence.modeling.ntm.top.accelerator_top.accelerator_top(2, 2, 2, 2,
          2, new double[] {0.75, 0.25, 0.625, 0.125}, new double[] {0.875, 0.375, 0.75, 0.25},
          new double[] {0.125, 0.5, 0.875, 0.375, 0.75, 0.25, 0.625, 0.125},
          new double[] {0.25, 0.625, 0.125, 0.5}, new double[] {0.375, 0.75});
      double[] expected = new double[] {1.6527512663613795, 1.6605634716932394};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("top");
    }

    // PU-NTM reset case.
    {
      double[] actual = ntm.library.intelligence.modeling.ntm.top.accelerator_top.evaluateFrame(
          1, 1, 1, 1, 1, 1, new double[]{0.0}, new double[]{0.0}, new double[]{0.0}, new
          double[]{1.0, 1.0}, new double[]{0.0, 0.0, 0.0, 0.0, 0.0}, new double[]{0.0}, new
          double[]{0.0}, new double[]{1.0}, new double[]{0.0});
      double[] expected = new double[]{0.5};
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10)) throw new AssertionError("top frame");
    }

    // PU-NTM asymmetric multi-head case.
    {
      double[] actual = ntm.library.intelligence.modeling.ntm.top.accelerator_top.evaluateFrame(
          2, 1, 2, 1, 2, 2, new double[]{0.25, 0.375, -0.125, 0.5}, new double[]{-0.25, -0.25,
          -0.5, 0.25}, new double[]{-0.375, 0.125, 0.25, 0.25}, new double[]{0.25, 0.5,
          -0.375, -0.125}, new double[]{-0.25, -0.125, -0.125, 0.0, 0.125, 0.0, -0.375,
          -0.125, 0.0, -0.5, 0.375, 0.0, 0.5, 0.5, -0.125, -0.25, 0.25, 0.25, -0.25, 0.125,
          0.0, -0.125, -0.125, -0.125}, new double[]{-0.25, -0.25}, new double[]{0.125,
          -0.25}, new double[]{0.125, 0.375}, new double[]{0.125, 0.0});
      double[] expected = new double[]{0.04124624017575229};
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10)) throw new AssertionError("top frame");
    }
  }
}
