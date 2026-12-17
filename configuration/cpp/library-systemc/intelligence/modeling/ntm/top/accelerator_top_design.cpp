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

#include "../../../../../library/intelligence/modeling/ntm/accelerator_controller.hpp"
#include <systemc>
#include <stdexcept>
#include <exception>

// Transaction model. Load row-major operands before the rising edge of start.
SC_MODULE(ntm_modeling_ntm_top_top_design) {
  sc_core::sc_in<bool> clk, rst_n, start;
  sc_core::sc_out<bool> ready, error;
  std::size_t h{};
  std::size_t n{};
  std::size_t m{};
  std::size_t p{};
  std::size_t d{};
  std::vector<double> keys{};
  std::vector<double> memory{};
  std::vector<double> projection{};
  std::vector<double> direct{};
  std::vector<double> hidden{};
  std::vector<double> result{};

  // Sample a complete NTM frame on start.
  bool use_frame{};
  struct Frame {
    std::size_t inputs{};
    std::size_t outputs{};
    std::size_t slots{};
    std::size_t width{};
    std::size_t neurons{};
    std::size_t heads{};
    std::vector<double> weights;
    std::vector<double> keys;
    std::vector<double> recurrent;
    std::vector<double> projection;
    std::vector<double> decoder;
    std::vector<double> bias;
    std::vector<double> data;
    std::vector<double> readout;
    std::vector<double> direct;
  } frame;

  void tick() {
    ready.write(false);
    error.write(false);
    if (!rst_n.read()) {
      result = {};
      return;
    }
    if (!start.read()) return;
    try {
      if (use_frame) {
        result = accelerator_top_frame(
            frame.inputs, frame.outputs, frame.slots, frame.width, frame.neurons, frame.heads,
            frame.weights, frame.keys, frame.recurrent, frame.projection, frame.decoder,
            frame.bias, frame.data, frame.readout, frame.direct);
      } else {
        result = ntm_modeling_ntm_top_top(h, n, m, p, d, keys, memory, projection, direct, hidden);
      }
    } catch (const std::exception&) {
      error.write(true);
      result = {};
    }
    ready.write(true);
  }

  SC_CTOR(ntm_modeling_ntm_top_top_design) {
    SC_METHOD(tick);
    sensitive << clk.pos();
    dont_initialize();
  }
};
