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

package ntm.application.intelligence.training.lstm.activation;

public final class accelerator_lstm_activation_trainer {
  public static void main(String[] args) {
    {
      double[] actual =
          ntm.library.intelligence.training.lstm.activation.accelerator_lstm_activation_w_trainer
              .accelerator_lstm_activation_w_trainer(2, 2, 2, new double[] {0.5, 0.875, 0.375, 0.75},
                  new double[] {0.625, 0.125, 0.5, 0.875}, new double[] {0.75, 0.25, 0.625, 0.125},
                  new double[] {0.875, 0.375, 0.75, 0.25});
      double[] expected = new double[] {0.106201171875, 0.19866943359375, 0.0518798828125, 0.10040283203125};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("lstm_activation_w_trainer");
    }
    {
      double[] actual =
          ntm.library.intelligence.training.lstm.activation.accelerator_lstm_activation_k_trainer
              .accelerator_lstm_activation_k_trainer(2, 2, 2, 2,
                  new double[] {0.625, 0.125, 0.5, 0.875, 0.375, 0.75, 0.25, 0.625},
                  new double[] {0.75, 0.25, 0.625, 0.125}, new double[] {0.875, 0.375, 0.75, 0.25},
                  new double[] {0.125, 0.5, 0.875, 0.375});
      double[] expected = new double[] {0.4449462890625, 0.16314697265625, 0.3504638671875, 0.6339111328125,
          0.05401611328125, 0.0289306640625, 0.0418701171875, 0.07830810546875};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("lstm_activation_k_trainer");
    }
    {
      double[] actual =
          ntm.library.intelligence.training.lstm.activation.accelerator_lstm_activation_d_trainer
              .accelerator_lstm_activation_d_trainer(2, 2, 2, 2,
                  new double[] {0.625, 0.125, 0.5, 0.875, 0.375, 0.75, 0.25, 0.625},
                  new double[] {0.75, 0.25, 0.625, 0.125}, new double[] {0.875, 0.375, 0.75, 0.25},
                  new double[] {0.125, 0.5, 0.875, 0.375});
      double[] expected = new double[] {0.4449462890625, 0.16314697265625, 0.3504638671875, 0.6339111328125,
          0.05401611328125, 0.0289306640625, 0.0418701171875, 0.07830810546875};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("lstm_activation_d_trainer");
    }
    {
      double[] actual =
          ntm.library.intelligence.training.lstm.activation.accelerator_lstm_activation_v_trainer
              .accelerator_lstm_activation_v_trainer(2, 2, 2, new double[] {0.5, 0.875, 0.375, 0.75},
                  new double[] {0.625, 0.125, 0.5, 0.875}, new double[] {0.75, 0.25, 0.625, 0.125},
                  new double[] {0.875, 0.375, 0.75, 0.25});
      double[] expected = new double[] {0.106201171875, 0.19866943359375, 0.0518798828125, 0.10040283203125};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("lstm_activation_v_trainer");
    }
    {
      double[] actual =
          ntm.library.intelligence.training.lstm.activation.accelerator_lstm_activation_u_trainer
              .accelerator_lstm_activation_u_trainer(2, 2, new double[] {0.375, 0.75, 0.25, 0.625},
                  new double[] {0.5, 0.875, 0.375, 0.75}, new double[] {0.625, 0.125, 0.5, 0.875},
                  new double[] {0.75, 0.25, 0.625, 0.125});
      double[] expected = new double[] {0.079833984375, 0.1739501953125, 0.199951171875, 0.48065185546875};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("lstm_activation_u_trainer");
    }
    {
      double[] actual =
          ntm.library.intelligence.training.lstm.activation.accelerator_lstm_activation_b_trainer
              .accelerator_lstm_activation_b_trainer(2, 2, new double[] {0.375, 0.75, 0.25, 0.625},
                  new double[] {0.5, 0.875, 0.375, 0.75}, new double[] {0.625, 0.125, 0.5, 0.875});
      double[] expected = new double[] {0.1845703125, 0.755859375};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("lstm_activation_b_trainer");
    }
    {
      double[] actual =
          ntm.library.intelligence.training.lstm.activation.accelerator_lstm_activation_trainer
              .accelerator_lstm_activation_trainer(2, 2, 2, new double[] {0.5, 0.875, 0.375, 0.75},
                  new double[] {0.625, 0.125, 0.5, 0.875}, new double[] {0.75, 0.25, 0.625, 0.125},
                  new double[] {0.875, 0.375, 0.75, 0.25});
      double[] expected = new double[] {0.106201171875, 0.19866943359375, 0.0518798828125, 0.10040283203125};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("lstm_activation_trainer");
    }
  }
}
