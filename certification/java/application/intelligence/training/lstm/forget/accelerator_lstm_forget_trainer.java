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

package ntm.application.intelligence.training.lstm.forget;

public final class accelerator_lstm_forget_trainer {
  public static void main(String[] args) {
    {
      double[] actual =
          ntm.library.intelligence.training.lstm.forget.accelerator_lstm_forget_w_trainer
              .accelerator_lstm_forget_w_trainer(2, 2, 2, new double[] {0.5, 0.875, 0.375, 0.75},
                  new double[] {0.625, 0.125, 0.5, 0.875}, new double[] {0.75, 0.25, 0.625, 0.125},
                  new double[] {0.875, 0.375, 0.75, 0.25});
      double[] expected = new double[] {0.047607421875, 0.08880615234375, 0.0113525390625, 0.02178955078125};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("lstm_forget_w_trainer");
    }
    {
      double[] actual =
          ntm.library.intelligence.training.lstm.forget.accelerator_lstm_forget_k_trainer
              .accelerator_lstm_forget_k_trainer(2, 2, 2, 2,
                  new double[] {0.625, 0.125, 0.5, 0.875, 0.375, 0.75, 0.25, 0.625},
                  new double[] {0.75, 0.25, 0.625, 0.125}, new double[] {0.875, 0.375, 0.75, 0.25},
                  new double[] {0.125, 0.5, 0.875, 0.375});
      double[] expected = new double[] {0.0640869140625, 0.04742431640625, 0.0487060546875, 0.0948486328125,
          0.01739501953125, 0.0084228515625, 0.0135498046875, 0.02508544921875};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("lstm_forget_k_trainer");
    }
    {
      double[] actual =
          ntm.library.intelligence.training.lstm.forget.accelerator_lstm_forget_d_trainer
              .accelerator_lstm_forget_d_trainer(2, 2, 2, 2,
                  new double[] {0.625, 0.125, 0.5, 0.875, 0.375, 0.75, 0.25, 0.625},
                  new double[] {0.75, 0.25, 0.625, 0.125}, new double[] {0.875, 0.375, 0.75, 0.25},
                  new double[] {0.125, 0.5, 0.875, 0.375});
      double[] expected = new double[] {0.0640869140625, 0.04742431640625, 0.0487060546875, 0.0948486328125,
          0.01739501953125, 0.0084228515625, 0.0135498046875, 0.02508544921875};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("lstm_forget_d_trainer");
    }
    {
      double[] actual =
          ntm.library.intelligence.training.lstm.forget.accelerator_lstm_forget_v_trainer
              .accelerator_lstm_forget_v_trainer(2, 2, 2, new double[] {0.5, 0.875, 0.375, 0.75},
                  new double[] {0.625, 0.125, 0.5, 0.875}, new double[] {0.75, 0.25, 0.625, 0.125},
                  new double[] {0.875, 0.375, 0.75, 0.25});
      double[] expected = new double[] {0.047607421875, 0.08880615234375, 0.0113525390625, 0.02178955078125};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("lstm_forget_v_trainer");
    }
    {
      double[] actual =
          ntm.library.intelligence.training.lstm.forget.accelerator_lstm_forget_u_trainer
              .accelerator_lstm_forget_u_trainer(2, 2, new double[] {0.375, 0.75, 0.25, 0.625},
                  new double[] {0.5, 0.875, 0.375, 0.75}, new double[] {0.625, 0.125, 0.5, 0.875},
                  new double[] {0.75, 0.25, 0.625, 0.125});
      double[] expected = new double[] {0.032958984375, 0.0714111328125, 0.025634765625, 0.06024169921875};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("lstm_forget_u_trainer");
    }
    {
      double[] actual =
          ntm.library.intelligence.training.lstm.forget.accelerator_lstm_forget_b_trainer
              .accelerator_lstm_forget_b_trainer(2, 2, new double[] {0.375, 0.75, 0.25, 0.625},
                  new double[] {0.5, 0.875, 0.375, 0.75}, new double[] {0.625, 0.125, 0.5, 0.875});
      double[] expected = new double[] {0.0673828125, 0.123046875};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("lstm_forget_b_trainer");
    }
    {
      double[] actual =
          ntm.library.intelligence.training.lstm.forget.accelerator_lstm_forget_trainer
              .accelerator_lstm_forget_trainer(2, 2, 2, new double[] {0.5, 0.875, 0.375, 0.75},
                  new double[] {0.625, 0.125, 0.5, 0.875}, new double[] {0.75, 0.25, 0.625, 0.125},
                  new double[] {0.875, 0.375, 0.75, 0.25});
      double[] expected = new double[] {0.047607421875, 0.08880615234375, 0.0113525390625, 0.02178955078125};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("lstm_forget_trainer");
    }
  }
}
