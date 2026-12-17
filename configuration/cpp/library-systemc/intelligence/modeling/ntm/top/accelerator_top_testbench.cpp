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

#include "accelerator_top_design.cpp"
#include <cmath>

int sc_main(int, char**) {
  using namespace sc_core;
  sc_clock clk("clk", 10, SC_NS);
  sc_signal<bool> rst_n, start, ready, error;
  ntm_modeling_ntm_top_top_design dut("dut");
  dut.clk(clk);
  dut.rst_n(rst_n);
  dut.start(start);
  dut.ready(ready);
  dut.error(error);
  sc_start(5, SC_NS);
  if (ready.read() || error.read()) return 1;
  dut.h = 2;
  dut.n = 3;
  dut.m = 2;
  dut.p = 3;
  dut.d = 2;
  dut.keys = std::vector<double>{0.125, 0.5, 0.875, 0.375, 0.75, 0.25};
  dut.memory = std::vector<double>{0.25, 0.625, 0.125, 0.5, 0.875, 0.375};
  dut.projection = std::vector<double>{0.375, 0.75,  0.25,  0.625, 0.125, 0.5,   0.875, 0.375, 0.75,
                                       0.25,  0.625, 0.125, 0.5,   0.875, 0.375, 0.75,  0.25,  0.625};
  dut.direct = std::vector<double>{0.5, 0.875, 0.375, 0.75, 0.25, 0.625};
  dut.hidden = std::vector<double>{0.625, 0.125};
  rst_n.write(true);
  start.write(true);
  sc_start(10, SC_NS);
  if (!ready.read() || error.read()) return 1;
  const auto actual = dut.result;
  const auto expected = std::vector<double>{1.6746129929954108, 1.758071526382732, 1.8405539270612667};
  if (actual.size() != expected.size()) return 1;
  for (std::size_t i = 0; i < expected.size(); ++i)
    if (!(std::abs(actual[i] - expected[i]) < 1e-10)) return 1;
  start.write(false);
  sc_start(10, SC_NS);
  if (ready.read() || error.read()) return 1;
  // An invalid dimension must complete with an error and clear the previous result.
  dut.h = 0;
  start.write(true);
  sc_start(10, SC_NS);
  if (!ready.read() || !error.read() || !dut.result.empty()) return 1;
  start.write(false);
  sc_start(10, SC_NS);
  if (ready.read() || error.read()) return 1;
  dut.use_frame = true;
  dut.frame.inputs = 1;
  dut.frame.outputs = 1;
  dut.frame.slots = 1;
  dut.frame.width = 1;
  dut.frame.neurons = 1;
  dut.frame.heads = 1;
  dut.frame.weights = {0.0};
  dut.frame.keys = {0.0};
  dut.frame.recurrent = {0.0};
  dut.frame.projection = {1.0, 1.0};
  dut.frame.decoder = {0.0, 0.0, 0.0, 0.0, 0.0};
  dut.frame.bias = {0.0};
  dut.frame.data = {0.0};
  dut.frame.readout = {1.0};
  dut.frame.direct = {0.0};
  {
    start.write(true);
    sc_start(10, SC_NS);
    const std::vector<double> expected = {0.5};
    if (!ready.read() || error.read() || dut.result.size() != expected.size()) return 1;
    for (std::size_t i = 0; i < expected.size(); ++i)
      if (!(std::abs(dut.result[i] - expected[i]) < 1e-10)) return 1;
    start.write(false);
    sc_start(10, SC_NS);
    if (ready.read() || error.read()) return 1;
  }
  dut.frame.inputs = 2;
  dut.frame.outputs = 1;
  dut.frame.slots = 2;
  dut.frame.width = 1;
  dut.frame.neurons = 2;
  dut.frame.heads = 2;
  dut.frame.weights = {0.25, 0.375, -0.125, 0.5};
  dut.frame.keys = {-0.25, -0.25, -0.5, 0.25};
  dut.frame.recurrent = {-0.375, 0.125, 0.25, 0.25};
  dut.frame.projection = {0.25, 0.5, -0.375, -0.125};
  dut.frame.decoder = {-0.25, -0.125, -0.125, 0.0, 0.125, 0.0, -0.375, -0.125, 0.0, -0.5, 0.375, 0.0, 0.5, 0.5, -0.125, -0.25, 0.25, 0.25, -0.25, 0.125, 0.0, -0.125, -0.125, -0.125};
  dut.frame.bias = {-0.25, -0.25};
  dut.frame.data = {0.125, -0.25};
  dut.frame.readout = {0.125, 0.375};
  dut.frame.direct = {0.125, 0.0};
  {
    start.write(true);
    sc_start(10, SC_NS);
    const std::vector<double> expected = {0.04124624017575229};
    if (!ready.read() || error.read() || dut.result.size() != expected.size()) return 1;
    for (std::size_t i = 0; i < expected.size(); ++i)
      if (!(std::abs(dut.result[i] - expected[i]) < 1e-10)) return 1;
    start.write(false);
    sc_start(10, SC_NS);
    if (ready.read() || error.read()) return 1;
  }
  dut.frame.inputs = 2;
  dut.frame.outputs = 2;
  dut.frame.slots = 2;
  dut.frame.width = 2;
  dut.frame.neurons = 2;
  dut.frame.heads = 2;
  dut.frame.weights = {0.0, 0.0, 0.0, 0.0};
  dut.frame.keys = {0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0};
  dut.frame.recurrent = {0.0, 0.0, 0.0, 0.0};
  dut.frame.projection = {0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0};
  dut.frame.decoder = {0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0};
  dut.frame.bias = {0.0, 0.0};
  dut.frame.data = {0.0, 0.0};
  dut.frame.readout = {0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0};
  dut.frame.direct = {1.0, 1.0, 1.0, 1.0};
  {
    start.write(true);
    sc_start(10, SC_NS);
    const std::vector<double> expected = {1.0, 1.0};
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
  {
    start.write(true);
    sc_start(10, SC_NS);
    const std::vector<double> expected = {1.0, 1.0};
    if (!ready.read() || error.read() || dut.result.size() != expected.size()) return 1;
    for (std::size_t i = 0; i < expected.size(); ++i)
      if (!(std::abs(dut.result[i] - expected[i]) < 1e-10)) return 1;
    start.write(false);
    sc_start(10, SC_NS);
    if (ready.read() || error.read()) return 1;
  }
  return 0;
}
