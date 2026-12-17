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

package ntm.application.intelligence.modeling.ann.top;

public final class accelerator_controller {
  public static void main(String[] args) {
    {
      double[] actual = ntm.library.intelligence.modeling.ann.top.accelerator_encoder.accelerator_encoder(2, 2,
          2, new double[] {0.5, 0.875, 0.375, 0.75}, new double[] {0.625, 0.125, 0.5, 0.875},
          new double[] {0.75, 0.25}, new double[] {0.875, 0.375, 0.75, 0.25}, new double[] {0.125, 0.5});
      double[] expected =
          new double[] {4.362911282202197, 3.4721621839750583, 4.019231997924101, 3.262026850159308};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("encoder");
    }
    {
      double[] actual = ntm.library.intelligence.modeling.ann.top.accelerator_decoder.accelerator_decoder(2, 2,
          2, 2, new double[] {0.625, 0.125, 0.5, 0.875}, new double[] {0.75, 0.25, 0.625, 0.125},
          new double[] {0.875, 0.375, 0.75, 0.25}, new double[] {0.125, 0.5},
          new double[] {0.25, 0.625, 0.125, 0.5}, new double[] {0.375, 0.75});
      double[] expected =
          new double[] {2.2013160959508995, 2.5448602452282527, 2.2097321960526215, 3.652385891703585};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("decoder");
    }
    {
      double[] actual =
          ntm.library.intelligence.modeling.ann.top.accelerator_controller.accelerator_controller(2, 2, 2, 2,
              2, new double[] {0.75, 0.25, 0.625, 0.125}, new double[] {0.875, 0.375, 0.75, 0.25},
              new double[] {0.125, 0.5, 0.875, 0.375}, new double[] {0.25, 0.625},
              new double[] {0.375, 0.75, 0.25, 0.625}, new double[] {0.5, 0.875},
              new double[] {0.625, 0.125, 0.5, 0.875});
      double[] expected =
          new double[] {3.3430778363759375, 3.1158387566631927, 3.0735327856632733, 2.8381926251914047};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("controller");
    }

    // Two-position PU-NTM frame.
    {
      double[] actual = ntm.library.intelligence.modeling.ann.top.accelerator_controller.evaluateFrame(
          2, 2, 1, 1, 2, 2, new double[]{1.0, 0.5, -0.5, 1.0}, new double[]{1.0, -1.0}, new
          double[]{1.0, 0.0, 0.0, 1.0}, new double[]{0.0, 1.0, 1.0, 0.0}, new double[]{0.5,
          0.0, 0.0, 0.25}, new double[]{1.0, 1.0}, new double[]{0.5, -0.25}, new
          double[]{0.5}, new double[]{1.0, -1.0}, new double[]{1.0, -1.0}, new
          double[]{0.25, -0.5});
      double[] expected = new double[]{0.8914906474564809, 0.5575090141074612};
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10)) throw new AssertionError("controller frame");
    }

    // Two-position PU-NTM frame.
    {
      double[] actual = ntm.library.intelligence.modeling.ann.top.accelerator_decoder.evaluateFrame(
          2, 2, 1, 1, 2, 2, new double[]{1.0, 0.5, -0.5, 1.0}, new double[]{1.0, -1.0}, new
          double[]{1.0, 0.0, 0.0, 1.0}, new double[]{0.0, 1.0, 1.0, 0.0}, new double[]{0.5,
          0.0, 0.0, 0.25}, new double[]{0.5, -0.25}, new double[]{0.5}, new double[]{1.0,
          -1.0}, new double[]{1.0, -1.0}, new double[]{0.25, -0.5}, new double[]{1.0, 1.0});
      double[] expected = new double[]{0.7513935786809519, 0.3167081425530559};
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10)) throw new AssertionError("decoder frame");
    }

    // Two-position PU-NTM frame.
    {
      double[] actual = ntm.library.intelligence.modeling.ann.top.accelerator_encoder.evaluateFrame(
          2, 2, 1, 1, 2, 2, new double[]{1.0, 0.5, -0.5, 1.0}, new double[]{1.0, -1.0}, new
          double[]{1.0, 0.0, 0.0, 1.0}, new double[]{0.0, 1.0, 1.0, 0.0}, new double[]{0.5,
          0.0, 0.0, 0.25}, new double[]{1.0, 1.0}, new double[]{0.5, -0.25}, new
          double[]{0.5}, new double[]{1.0, -1.0}, new double[]{1.0, -1.0}, new
          double[]{0.25, -0.5});
      double[] expected = new double[]{0.9708026193210854, 0.22703260871745434};
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10)) throw new AssertionError("encoder frame");
    }

    // Two-position PU-NTM frame with all positions masked.
    {
      double[] actual = ntm.library.intelligence.modeling.ann.top.accelerator_decoder.evaluateFrame(
          2, 2, 1, 1, 2, 2, new double[]{1.0, 0.5, -0.5, 1.0}, new double[]{1.0, -1.0}, new
          double[]{1.0, 0.0, 0.0, 1.0}, new double[]{0.0, 1.0, 1.0, 0.0}, new double[]{0.5,
          0.0, 0.0, 0.25}, new double[]{0.75, -0.25}, new double[]{0.75}, new double[]{1.0,
          -1.0}, new double[]{1.0, -1.0}, new double[]{0.25, -0.5}, new double[]{0.0, 0.0});
      double[] expected = new double[]{0.6513548646660543, 0.34864513533394575};
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10)) throw new AssertionError("decoder frame");
    }
  }
}
