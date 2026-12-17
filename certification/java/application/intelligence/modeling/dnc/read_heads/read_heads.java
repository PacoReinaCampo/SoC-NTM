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

package ntm.application.intelligence.modeling.dnc.read_heads;

public final class read_heads {
  public static void main(String[] args) {
    {
      double[] actual =
          ntm.library.intelligence.modeling.dnc.read_heads.accelerator_read_content_weighting
              .accelerator_read_content_weighting(2, 2, 2, new double[] {0.5, 0.875, 0.375, 0.75},
                  new double[] {0.625, 0.125}, new double[] {0.75, 0.25, 0.625, 0.125});
      double[] expected =
          new double[] {0.5138184442206989, 0.4861815557793012, 0.5029114098607035, 0.4970885901392965};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("read_content_weighting");
    }
    {
      double[] actual =
          ntm.library.intelligence.modeling.dnc.read_heads.accelerator_read_weighting
              .accelerator_read_weighting(2, 2, new double[] {0.375, 0.75, 0.25, 0.625, 0.125, 0.5},
                  new double[] {0.5, 0.875, 0.375, 0.75}, new double[] {0.625, 0.125, 0.5, 0.875},
                  new double[] {0.75, 0.25, 0.625, 0.125});
      double[] expected = new double[] {0.84375, 0.484375, 0.609375, 0.640625};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("read_weighting");
    }
    {
      double[] actual =
          ntm.library.intelligence.modeling.dnc.read_heads.accelerator_read_vectors.accelerator_read_vectors(
              2, 2, 2, new double[] {0.5, 0.875, 0.375, 0.75}, new double[] {0.625, 0.125, 0.5, 0.875});
      double[] expected = new double[] {0.359375, 0.640625, 0.578125, 1.09375};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("read_vectors");
    }
  }
}
