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

#include "accelerator_lstm_design.cpp"
#include <cmath>

int sc_main(int, char**) {
  using namespace sc_core;
  sc_clock clk("clk", 10, SC_NS);
  sc_signal<bool> rst_n, start, ready, error;
  ntm_modeling_ann_controller_lstm_lstm_design dut("dut");
  dut.clk(clk);
  dut.rst_n(rst_n);
  dut.start(start);
  dut.ready(ready);
  dut.error(error);
  sc_start(5, SC_NS);
  if (ready.read() || error.read()) return 1;
  dut.m = 2;
  dut.n = 3;
  dut.weights =
      std::vector<double>{0.75,  0.25,  0.625, 0.125, 0.5,   0.875, 0.375, 0.75,  0.25,  0.625, 0.125, 0.5,
                          0.875, 0.375, 0.75,  0.25,  0.625, 0.125, 0.5,   0.875, 0.375, 0.75,  0.25,  0.625};
  dut.recurrent = std::vector<double>{0.875, 0.375, 0.75, 0.25,  0.625, 0.125, 0.5,   0.875,
                                      0.375, 0.75,  0.25, 0.625, 0.125, 0.5,   0.875, 0.375};
  dut.bias = std::vector<double>{0.125, 0.5, 0.875, 0.375, 0.75, 0.25, 0.625, 0.125};
  dut.previous = std::vector<double>{0.25, 0.625};
  dut.hidden = std::vector<double>{0.375, 0.75};
  dut.data = std::vector<double>{0.5, 0.875, 0.375};
  rst_n.write(true);
  start.write(true);
  sc_start(10, SC_NS);
  if (!ready.read() || error.read()) return 1;
  const auto actual = dut.result;
  const auto expected = std::vector<double>{0.704216858667112, 0.7184767734438722};
  if (actual.size() != expected.size()) return 1;
  for (std::size_t i = 0; i < expected.size(); ++i)
    if (!(std::abs(actual[i] - expected[i]) < 1e-10)) return 1;
  start.write(false);
  sc_start(10, SC_NS);
  if (ready.read() || error.read()) return 1;
  // An invalid dimension must complete with an error and clear the previous result.
  dut.m = 0;
  start.write(true);
  sc_start(10, SC_NS);
  if (!ready.read() || !error.read() || !dut.result.empty()) return 1;
  start.write(false);
  sc_start(10, SC_NS);
  if (ready.read() || error.read()) return 1;
  dut.use_frame = true;

  dut.frame.length = 2;
  dut.frame.inputs = 2;
  dut.frame.heads = 1;
  dut.frame.width = 1;
  dut.frame.depth = 2;
  dut.frame.channels = 2;
  dut.frame.mode = 0;
  dut.frame.weights = {1.0, 0.5, -0.5, 1.0};
  dut.frame.keys = {1.0, -1.0};
  dut.frame.values = {1.0, 0.0, 0.0, 1.0};
  dut.frame.recurrent = {0.0, 1.0, 1.0, 0.0};
  dut.frame.projection = {0.5, 0.0, 0.0, 0.25};
  dut.frame.bias = {1.0, 1.0};
  dut.frame.data = {0.5, -0.25};
  dut.frame.queries = {0.5};
  dut.frame.rho = {1.0, -1.0};
  dut.frame.xi = {1.0, -1.0};
  dut.frame.hidden = {0.25, -0.5};
  {
    start.write(true);
    sc_start(10, SC_NS);
    const std::vector<double> expected = {0.6962154964367854, -0.05432809051647356};
    if (!ready.read() || error.read() || dut.result.size() != expected.size()) return 1;
    for (std::size_t i = 0; i < expected.size(); ++i)
      if (!(std::abs(dut.result[i] - expected[i]) < 1e-10)) return 1;
    start.write(false);
    sc_start(10, SC_NS);
    if (ready.read() || error.read()) return 1;
  }
  // A second frame uses the cell committed by the first.
  {
    start.write(true);
    sc_start(10, SC_NS);
    const std::vector<double> expected = {0.8991900681267815, -0.06836794443383845};
    if (!ready.read() || error.read() || dut.result.size() != expected.size()) return 1;
    for (std::size_t i = 0; i < expected.size(); ++i)
      if (!(std::abs(dut.result[i] - expected[i]) < 1e-10)) return 1;
    start.write(false);
    sc_start(10, SC_NS);
    if (ready.read() || error.read()) return 1;
  }
  // Changing only SIZE_X must invalidate the cell, even with the same output length.
  dut.frame.inputs = 3;
  dut.frame.weights = {1.0, 0.5, 0.0, -0.5, 1.0, 0.0};
  dut.frame.data = {0.5, -0.25, 0.0};
  {
    start.write(true);
    sc_start(10, SC_NS);
    const std::vector<double> expected = {0.6962154964367854, -0.05432809051647356};
    if (!ready.read() || error.read() || dut.result.size() != expected.size()) return 1;
    for (std::size_t i = 0; i < expected.size(); ++i)
      if (!(std::abs(dut.result[i] - expected[i]) < 1e-10)) return 1;
    start.write(false);
    sc_start(10, SC_NS);
    if (ready.read() || error.read()) return 1;
  }
  rst_n.write(false);
  sc_start(10, SC_NS);
  rst_n.write(true);

  dut.frame.length = 2;
  dut.frame.inputs = 2;
  dut.frame.heads = 1;
  dut.frame.width = 1;
  dut.frame.depth = 2;
  dut.frame.channels = 2;
  dut.frame.mode = 1;
  dut.frame.weights = {1.0, 0.5, -0.5, 1.0};
  dut.frame.keys = {1.0, -1.0};
  dut.frame.values = {1.0, 0.0, 0.0, 1.0};
  dut.frame.recurrent = {0.0, 1.0, 1.0, 0.0};
  dut.frame.projection = {0.5, 0.0, 0.0, 0.25};
  dut.frame.bias = {1.0, 1.0};
  dut.frame.data = {0.5, -0.25};
  dut.frame.queries = {0.5};
  dut.frame.rho = {1.0, -1.0};
  dut.frame.xi = {1.0, -1.0};
  dut.frame.hidden = {0.25, -0.5};
  {
    start.write(true);
    sc_start(10, SC_NS);
    const std::vector<double> expected = {0.7400965990008489, -0.02729747882334623};
    if (!ready.read() || error.read() || dut.result.size() != expected.size()) return 1;
    for (std::size_t i = 0; i < expected.size(); ++i)
      if (!(std::abs(dut.result[i] - expected[i]) < 1e-10)) return 1;
    start.write(false);
    sc_start(10, SC_NS);
    if (ready.read() || error.read()) return 1;
  }
  return 0;
}
