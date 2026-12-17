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

#pragma once

#include <cstddef>
#include <vector>

// Row-major arrays. Invalid inputs throw std::invalid_argument.

// Convolutional LSTM activation gate.
// weights[m,n], recurrent[m,m], bias[m], hidden[m], data[n] -> result[m].
std::vector<double> ntm_modeling_lstm_convolutional_activation_gate_vector(
    std::size_t m, std::size_t n, const std::vector<double>& weights, const std::vector<double>& recurrent,
    const std::vector<double>& bias, const std::vector<double>& hidden, const std::vector<double>& data);

// Convolutional LSTM step with candidate, input, forget and output rows.
// weights[4,m,n], recurrent[4,m,m], bias[4,m], previous[m], hidden[m], data[n] -> result[m].
std::vector<double> ntm_modeling_lstm_convolutional_controller(
    std::size_t m, std::size_t n, const std::vector<double>& weights, const std::vector<double>& recurrent,
    const std::vector<double>& bias, const std::vector<double>& previous, const std::vector<double>& hidden,
    const std::vector<double>& data);

// Convolutional LSTM forget gate.
// weights[m,n], recurrent[m,m], bias[m], hidden[m], data[n] -> result[m].
std::vector<double> ntm_modeling_lstm_convolutional_forget_gate_vector(
    std::size_t m, std::size_t n, const std::vector<double>& weights, const std::vector<double>& recurrent,
    const std::vector<double>& bias, const std::vector<double>& hidden, const std::vector<double>& data);

// Expose gated cell state.
// cell[m], outputs[m] -> result[m].
std::vector<double> ntm_modeling_lstm_convolutional_hidden_gate_vector(std::size_t m,
                                                                      const std::vector<double>& cell,
                                                                      const std::vector<double>& outputs);

// Convolutional LSTM input gate.
// weights[m,n], recurrent[m,m], bias[m], hidden[m], data[n] -> result[m].
std::vector<double> ntm_modeling_lstm_convolutional_input_gate_vector(
    std::size_t m, std::size_t n, const std::vector<double>& weights, const std::vector<double>& recurrent,
    const std::vector<double>& bias, const std::vector<double>& hidden, const std::vector<double>& data);

// Convolutional LSTM output gate.
// weights[m,n], recurrent[m,m], bias[m], hidden[m], data[n] -> result[m].
std::vector<double> ntm_modeling_lstm_convolutional_output_gate_vector(
    std::size_t m, std::size_t n, const std::vector<double>& weights, const std::vector<double>& recurrent,
    const std::vector<double>& bias, const std::vector<double>& hidden, const std::vector<double>& data);

// Update cell state from the candidate and retained memory.
// previous[m], inputs[m], forget[m], candidate[m] -> result[m].
std::vector<double> ntm_modeling_lstm_convolutional_state_gate_vector(std::size_t m,
                                                                     const std::vector<double>& previous,
                                                                     const std::vector<double>& inputs,
                                                                     const std::vector<double>& forget,
                                                                     const std::vector<double>& candidate);

// Standard LSTM activation gate.
// weights[m,n], recurrent[m,m], bias[m], hidden[m], data[n] -> result[m].
std::vector<double> ntm_modeling_lstm_standard_activation_gate_vector(
    std::size_t m, std::size_t n, const std::vector<double>& weights, const std::vector<double>& recurrent,
    const std::vector<double>& bias, const std::vector<double>& hidden, const std::vector<double>& data);

// Standard LSTM step with candidate, input, forget and output rows.
// weights[4,m,n], recurrent[4,m,m], bias[4,m], previous[m], hidden[m], data[n] -> result[m].
std::vector<double> ntm_modeling_lstm_standard_controller(
    std::size_t m, std::size_t n, const std::vector<double>& weights, const std::vector<double>& recurrent,
    const std::vector<double>& bias, const std::vector<double>& previous, const std::vector<double>& hidden,
    const std::vector<double>& data);

// Standard LSTM forget gate.
// weights[m,n], recurrent[m,m], bias[m], hidden[m], data[n] -> result[m].
std::vector<double> ntm_modeling_lstm_standard_forget_gate_vector(
    std::size_t m, std::size_t n, const std::vector<double>& weights, const std::vector<double>& recurrent,
    const std::vector<double>& bias, const std::vector<double>& hidden, const std::vector<double>& data);

// Expose gated cell state.
// cell[m], outputs[m] -> result[m].
std::vector<double> ntm_modeling_lstm_standard_hidden_gate_vector(std::size_t m,
                                                                 const std::vector<double>& cell,
                                                                 const std::vector<double>& outputs);

// Standard LSTM input gate.
// weights[m,n], recurrent[m,m], bias[m], hidden[m], data[n] -> result[m].
std::vector<double> ntm_modeling_lstm_standard_input_gate_vector(
    std::size_t m, std::size_t n, const std::vector<double>& weights, const std::vector<double>& recurrent,
    const std::vector<double>& bias, const std::vector<double>& hidden, const std::vector<double>& data);

// Standard LSTM output gate.
// weights[m,n], recurrent[m,m], bias[m], hidden[m], data[n] -> result[m].
std::vector<double> ntm_modeling_lstm_standard_output_gate_vector(
    std::size_t m, std::size_t n, const std::vector<double>& weights, const std::vector<double>& recurrent,
    const std::vector<double>& bias, const std::vector<double>& hidden, const std::vector<double>& data);

// Update cell state from the candidate and retained memory.
// previous[m], inputs[m], forget[m], candidate[m] -> result[m].
std::vector<double> ntm_modeling_lstm_standard_state_gate_vector(std::size_t m,
                                                                const std::vector<double>& previous,
                                                                const std::vector<double>& inputs,
                                                                const std::vector<double>& forget,
                                                                const std::vector<double>& candidate);

bool check_intelligence_modeling_lstm_standard();
