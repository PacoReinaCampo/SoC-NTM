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

package ntm.application.intelligence.modeling.ann.controller.fnn;

public final class accelerator_fnn {
  public static void main(String[] args) {
    {
      double[] actual = ntm.library.intelligence.modeling.ann.controller.fnn.accelerator_fnn.accelerator_fnn(2,
          2, 2, 2, new double[] {0.625, 0.125, 0.5, 0.875}, new double[] {0.75, 0.25},
          new double[] {0.875, 0.375, 0.75, 0.25}, new double[] {0.125, 0.5},
          new double[] {0.25, 0.625, 0.125, 0.5});
      double[] expected = new double[] {1.8125, 1.1640625, 1.595703125, 1.080078125};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("fnn");
    }

    // Two-position PU-NTM frame with standard products.
    {
      double[] actual = ntm.library.intelligence.modeling.ann.controller.fnn.accelerator_fnn.evaluateFrame(
          2, 2, 1, 1, 2, 2, 0, new double[]{1.0, 0.5, -0.5, 1.0}, new double[]{1.0, -1.0}, new
          double[]{1.0, 0.0, 0.0, 1.0}, new double[]{0.0, 1.0, 1.0, 0.0}, new double[]{0.5,
          0.0, 0.0, 0.25}, new double[]{1.0, 1.0}, new double[]{0.5, -0.25}, new
          double[]{0.5}, new double[]{1.0, -1.0}, new double[]{1.0, -1.0}, new
          double[]{0.25, -0.5});
      double[] expected = new double[]{0.9465966702001758, 0.2689414213699951};
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10)) throw new AssertionError("fnn frame");
    }

    // Two-position PU-NTM frame with causal convolution.
    {
      double[] actual = ntm.library.intelligence.modeling.ann.controller.fnn.accelerator_fnn.evaluateFrame(
          2, 2, 1, 1, 2, 2, 1, new double[]{1.0, 0.5, -0.5, 1.0}, new double[]{1.0, -1.0}, new
          double[]{1.0, 0.0, 0.0, 1.0}, new double[]{0.0, 1.0, 1.0, 0.0}, new double[]{0.5,
          0.0, 0.0, 0.25}, new double[]{1.0, 1.0}, new double[]{0.5, -0.25}, new
          double[]{0.5}, new double[]{1.0, -1.0}, new double[]{1.0, -1.0}, new
          double[]{0.25, -0.5});
      double[] expected = new double[]{0.9820137900379085, 0.46879062662624377};
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10)) throw new AssertionError("fnn frame");
    }
  }
}
