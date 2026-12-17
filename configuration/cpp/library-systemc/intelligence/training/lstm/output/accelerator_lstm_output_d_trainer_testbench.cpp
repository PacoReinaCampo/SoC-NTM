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

#include "accelerator_lstm_output_d_trainer_design.cpp"
#include <cmath>

int sc_main(int, char**) {
  using namespace sc_core;
  sc_clock clk("clk", 10, SC_NS);
  sc_signal<bool> rst_n, start, ready, error;
  ntm_training_lstm_output_lstm_output_d_trainer_design dut("dut");
  dut.clk(clk);
  dut.rst_n(rst_n);
  dut.start(start);
  dut.ready(ready);
  dut.error(error);
  sc_start(5, SC_NS);
  if (ready.read() || error.read()) return 1;
  dut.t = 3;
  dut.h = 2;
  dut.n = 3;
  dut.m = 2;
  dut.memory = std::vector<double>{0.875, 0.375, 0.75,  0.25,  0.625, 0.125, 0.5,   0.875, 0.375,
                                   0.75,  0.25,  0.625, 0.125, 0.5,   0.875, 0.375, 0.75,  0.25};
  dut.upstream = std::vector<double>{0.125, 0.5, 0.875, 0.375, 0.75, 0.25};
  dut.cell = std::vector<double>{0.25, 0.625, 0.125, 0.5, 0.875, 0.375};
  dut.outputs = std::vector<double>{0.375, 0.75, 0.25, 0.625, 0.125, 0.5};
  rst_n.write(true);
  start.write(true);
  sc_start(10, SC_NS);
  if (!ready.read() || error.read()) return 1;
  const auto actual = dut.result;
  const auto expected = std::vector<double>{0.023697046756099575, 0.04941334138457466, 0.06355661221194889,
                                            0.03874843233911377,  0.052891703166488,   0.028083523293652882,
                                            0.06860205853599105,  0.06623511024026238, 0.07382387536555163,
                                            0.05185925684751435,  0.0594480219728036,  0.03748340345476632};
  if (actual.size() != expected.size()) return 1;
  for (std::size_t i = 0; i < expected.size(); ++i)
    if (!(std::abs(actual[i] - expected[i]) < 1e-10)) return 1;
  start.write(false);
  sc_start(10, SC_NS);
  if (ready.read() || error.read()) return 1;
  // An invalid dimension must complete with an error and clear the previous result.
  dut.t = 0;
  start.write(true);
  sc_start(10, SC_NS);
  if (!ready.read() || !error.read() || !dut.result.empty()) return 1;
  start.write(false);
  sc_start(10, SC_NS);
  if (ready.read() || error.read()) return 1;
  return 0;
}
