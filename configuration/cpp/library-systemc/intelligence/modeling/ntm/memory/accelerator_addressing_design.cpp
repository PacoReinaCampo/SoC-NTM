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
SC_MODULE(ntm_modeling_ntm_memory_addressing_design) {
  sc_core::sc_in<bool> clk, rst_n, start;
  sc_core::sc_out<bool> ready, error;
  std::size_t n{};
  std::size_t m{};
  std::vector<double> keys{};
  double strength{};
  double gate{};
  std::vector<double> shift{};
  double gamma{};
  std::vector<double> memory{};
  std::vector<double> previous{};
  std::vector<double> result{};

  // Sample a complete NTM frame on start.
  bool use_frame{};
  struct Frame {
    std::size_t slots{};
    std::size_t width{};
    std::size_t heads{};
    std::vector<double> keys;
    std::vector<double> strength;
    std::vector<double> gate;
    std::vector<double> shift;
    std::vector<double> gamma;
    std::vector<double> memory;
    std::vector<double> previous;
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
        result = accelerator_addressing_frame(
            frame.slots, frame.width, frame.heads, frame.keys, frame.strength, frame.gate,
            frame.shift, frame.gamma, frame.memory, frame.previous);
      } else {
        result = ntm_modeling_ntm_memory_addressing(n, m, keys, strength, gate, shift, gamma, memory, previous);
      }
    } catch (const std::exception&) {
      error.write(true);
      result = {};
    }
    ready.write(true);
  }

  SC_CTOR(ntm_modeling_ntm_memory_addressing_design) {
    SC_METHOD(tick);
    sensitive << clk.pos();
    dont_initialize();
  }
};
