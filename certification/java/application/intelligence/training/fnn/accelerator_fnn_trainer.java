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

package ntm.application.intelligence.training.fnn;

public final class accelerator_fnn_trainer {
  public static void main(String[] args) {
    {
      double[] actual =
          ntm.library.intelligence.training.fnn.accelerator_fnn_w_trainer.accelerator_fnn_w_trainer(2, 2, 2,
              new double[] {0.5, 0.875, 0.375, 0.75}, new double[] {0.625, 0.125, 0.5, 0.875},
              new double[] {0.75, 0.25, 0.625, 0.125});
      double[] expected = new double[] {0.1025390625, 0.1904296875, 0.047607421875, 0.09228515625};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("fnn_w_trainer");
    }
    {
      double[] actual =
          ntm.library.intelligence.training.fnn.accelerator_fnn_k_trainer.accelerator_fnn_k_trainer(2, 2, 2, 2,
              new double[] {0.625, 0.125, 0.5, 0.875, 0.375, 0.75, 0.25, 0.625},
              new double[] {0.75, 0.25, 0.625, 0.125}, new double[] {0.875, 0.375, 0.75, 0.25});
      double[] expected = new double[] {0.09521484375, 0.09814453125, 0.0703125, 0.14501953125, 0.04541015625,
          0.02490234375, 0.03515625, 0.06591796875};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("fnn_k_trainer");
    }
    {
      double[] actual =
          ntm.library.intelligence.training.fnn.accelerator_fnn_d_trainer.accelerator_fnn_d_trainer(2, 2, 2, 2,
              new double[] {0.625, 0.125, 0.5, 0.875, 0.375, 0.75, 0.25, 0.625},
              new double[] {0.75, 0.25, 0.625, 0.125}, new double[] {0.875, 0.375, 0.75, 0.25});
      double[] expected = new double[] {0.09521484375, 0.09814453125, 0.0703125, 0.14501953125, 0.04541015625,
          0.02490234375, 0.03515625, 0.06591796875};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("fnn_d_trainer");
    }
    {
      double[] actual =
          ntm.library.intelligence.training.fnn.accelerator_fnn_v_trainer.accelerator_fnn_v_trainer(2, 2, 2,
              new double[] {0.5, 0.875, 0.375, 0.75}, new double[] {0.625, 0.125, 0.5, 0.875},
              new double[] {0.75, 0.25, 0.625, 0.125});
      double[] expected = new double[] {0.1025390625, 0.1904296875, 0.047607421875, 0.09228515625};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("fnn_v_trainer");
    }
    {
      double[] actual =
          ntm.library.intelligence.training.fnn.accelerator_fnn_u_trainer.accelerator_fnn_u_trainer(2, 2,
              new double[] {0.375, 0.75, 0.25, 0.625}, new double[] {0.5, 0.875, 0.375, 0.75},
              new double[] {0.625, 0.125, 0.5, 0.875});
      double[] expected = new double[] {0.0673828125, 0.146484375, 0.056396484375, 0.123046875};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("fnn_u_trainer");
    }
    {
      double[] actual =
          ntm.library.intelligence.training.fnn.accelerator_fnn_b_trainer.accelerator_fnn_b_trainer(
              2, 2, new double[] {0.375, 0.75, 0.25, 0.625}, new double[] {0.5, 0.875, 0.375, 0.75});
      double[] expected = new double[] {0.15234375, 0.19921875};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("fnn_b_trainer");
    }
    {
      double[] actual = ntm.library.intelligence.training.fnn.accelerator_fnn_trainer.accelerator_fnn_trainer(
          2, 2, 2, new double[] {0.5, 0.875, 0.375, 0.75}, new double[] {0.625, 0.125, 0.5, 0.875},
          new double[] {0.75, 0.25, 0.625, 0.125});
      double[] expected = new double[] {0.1025390625, 0.1904296875, 0.047607421875, 0.09228515625};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("fnn_trainer");
    }
  }
}
