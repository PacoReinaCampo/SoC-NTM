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

#include "../../../../../../library/intelligence/modeling/ann/ann_controller.hpp"
#include <array>
#include <systemc>
#include <exception>

// Transaction model. Load row-major operands before the rising edge of start.
SC_MODULE(ntm_modeling_ann_controller_lstm_lstm_design) {
  sc_core::sc_in<bool> clk, rst_n, start;
  sc_core::sc_out<bool> ready, error;
  std::size_t m{};
  std::size_t n{};
  std::vector<double> weights{};
  std::vector<double> recurrent{};
  std::vector<double> bias{};
  std::vector<double> previous{};
  std::vector<double> hidden{};
  std::vector<double> data{};
  std::vector<double> result{};

  // Select the row-major PU-NTM frame interface before asserting start.
  bool use_frame{};
  struct Frame {
    std::size_t length{};
    std::size_t inputs{};
    std::size_t heads{};
    std::size_t width{};
    std::size_t depth{};
    std::size_t channels{};
    std::size_t mode{};
    std::vector<double> weights;
    std::vector<double> keys;
    std::vector<double> values;
    std::vector<double> recurrent;
    std::vector<double> projection;
    std::vector<double> bias;
    std::vector<double> data;
    std::vector<double> queries;
    std::vector<double> rho;
    std::vector<double> xi;
    std::vector<double> hidden;
  } frame;
  // The hardware retains the cell until reset or a change in size.
  std::array<std::size_t, 7> cell_shape{};
  std::vector<double> cells;

  void tick() {
    ready.write(false);
    error.write(false);
    if (!rst_n.read()) {
      cells.clear();
      result = {};
      return;
    }
    if (!start.read()) return;
    try {
      if (use_frame) {
        const std::array<std::size_t, 7> shape = {
            frame.length, frame.inputs, frame.heads, frame.width, frame.depth, frame.channels, frame.mode};
        if (shape != cell_shape || cells.empty()) {
          cells.assign(frame.length, 0.0);
          cell_shape = shape;
        }
        result = accelerator_lstm_frame(
            frame.length, frame.inputs, frame.heads, frame.width, frame.depth, frame.channels,
            frame.mode, frame.weights, frame.keys, frame.values, frame.recurrent,
            frame.projection, frame.bias, frame.data, frame.queries, frame.rho,
            frame.xi, frame.hidden, cells);
        cells.assign(result.begin() + frame.length, result.end());
        result.resize(frame.length);
      } else {
        result = ntm_modeling_ann_controller_lstm_lstm(m, n, weights, recurrent, bias, previous, hidden, data);
      }
    } catch (const std::exception&) {
      error.write(true);
      result = {};
    }
    ready.write(true);
  }

  SC_CTOR(ntm_modeling_ann_controller_lstm_lstm_design) {
    SC_METHOD(tick);
    sensitive << clk.pos();
    dont_initialize();
  }
};
