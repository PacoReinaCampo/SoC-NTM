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

package ntm.application.intelligence.modeling.ann.functions;

public final class accelerator_functions {
  public static void main(String[] args) {
    {
      double[] actual =
          ntm.library.intelligence.modeling.ann.functions.accelerator_layer_norm.accelerator_layer_norm(2, 2,
              new double[] {0.375, 0.75, 0.25, 0.625}, new double[] {0.5, 0.875},
              new double[] {0.625, 0.125});
      double[] expected =
          new double[] {0.12507109594433585, 0.9998755820974122, 0.12507109594433585, 0.9998755820974122};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("layer_norm");
    }
    {
      double[] actual = ntm.library.intelligence.modeling.ann.functions.accelerator_positional_encoding
                            .accelerator_positional_encoding(2, 2, new double[] {0.375, 0.75, 0.25, 0.625},
                                new double[] {0.5, 0.875, 0.375, 0.75});
      double[] expected = new double[] {0.875, 1.625, 0.625, 1.375};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("positional_encoding");
    }

    // Two-position PU-NTM frame.
    {
      double[] actual = ntm.library.intelligence.modeling.ann.functions.accelerator_positional_encoding.evaluateFrame(
          2, new double[]{1.0, 1.0}, new double[]{0.25, -0.5});
      double[] expected = new double[]{1.25, 0.5};
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10)) throw new AssertionError("positional_encoding frame");
    }

    // Two-position PU-NTM frame.
    {
      double[] actual = ntm.library.intelligence.modeling.ann.functions.accelerator_layer_norm.evaluateFrame(
          2, new double[]{1.0, 1.0}, new double[]{1.0, -1.0}, new double[]{0.25, -0.5});
      double[] expected = new double[]{1.9999644463406283, 1.9999644463406283};
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10)) throw new AssertionError("layer_norm frame");
    }
  }
}
