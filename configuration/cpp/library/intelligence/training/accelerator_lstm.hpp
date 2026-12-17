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

// Accumulate activation gradients for bias.
// upstream[t,m], inputs[t,m], candidate[t,m] -> result[m].
std::vector<double> ntm_training_lstm_activation_lstm_activation_b_trainer(
    std::size_t t, std::size_t m, const std::vector<double>& upstream, const std::vector<double>& inputs,
    const std::vector<double>& candidate);

// Accumulate activation gradients for memory weights.
// memory[t,h,n], upstream[t,m], inputs[t,m], candidate[t,m] -> result[m,h,n].
std::vector<double> ntm_training_lstm_activation_lstm_activation_d_trainer(
    std::size_t t, std::size_t h, std::size_t n, std::size_t m, const std::vector<double>& memory,
    const std::vector<double>& upstream, const std::vector<double>& inputs,
    const std::vector<double>& candidate);

// Accumulate activation gradients for read-head weights.
// reads[t,h,n], upstream[t,m], inputs[t,m], candidate[t,m] -> result[m,h,n].
std::vector<double> ntm_training_lstm_activation_lstm_activation_k_trainer(
    std::size_t t, std::size_t h, std::size_t n, std::size_t m, const std::vector<double>& reads,
    const std::vector<double>& upstream, const std::vector<double>& inputs,
    const std::vector<double>& candidate);

// Accumulate activation gradients for joint weights using concatenated features and a bias column.
// features[t,n], upstream[t,m], inputs[t,m], candidate[t,m] -> result[m,n].
std::vector<double> ntm_training_lstm_activation_lstm_activation_trainer(std::size_t t, std::size_t n,
                                                                        std::size_t m,
                                                                        const std::vector<double>& features,
                                                                        const std::vector<double>& upstream,
                                                                        const std::vector<double>& inputs,
                                                                        const std::vector<double>& candidate);

// Accumulate activation gradients for recurrent weights.
// hidden[t,m], upstream[t,m], inputs[t,m], candidate[t,m] -> result[m,m].
std::vector<double> ntm_training_lstm_activation_lstm_activation_u_trainer(
    std::size_t t, std::size_t m, const std::vector<double>& hidden, const std::vector<double>& upstream,
    const std::vector<double>& inputs, const std::vector<double>& candidate);

// Accumulate activation gradients for context weights.
// context[t,n], upstream[t,m], inputs[t,m], candidate[t,m] -> result[m,n].
std::vector<double> ntm_training_lstm_activation_lstm_activation_v_trainer(
    std::size_t t, std::size_t n, std::size_t m, const std::vector<double>& context,
    const std::vector<double>& upstream, const std::vector<double>& inputs,
    const std::vector<double>& candidate);

// Accumulate activation gradients for input weights.
// data[t,n], upstream[t,m], inputs[t,m], candidate[t,m] -> result[m,n].
std::vector<double> ntm_training_lstm_activation_lstm_activation_w_trainer(
    std::size_t t, std::size_t n, std::size_t m, const std::vector<double>& data,
    const std::vector<double>& upstream, const std::vector<double>& inputs,
    const std::vector<double>& candidate);

// Accumulate forget gradients for bias.
// upstream[t,m], previous[t,m], forget[t,m] -> result[m].
std::vector<double> ntm_training_lstm_forget_lstm_forget_b_trainer(std::size_t t, std::size_t m,
                                                                  const std::vector<double>& upstream,
                                                                  const std::vector<double>& previous,
                                                                  const std::vector<double>& forget);

// Accumulate forget gradients for memory weights.
// memory[t,h,n], upstream[t,m], previous[t,m], forget[t,m] -> result[m,h,n].
std::vector<double> ntm_training_lstm_forget_lstm_forget_d_trainer(std::size_t t, std::size_t h, std::size_t n,
                                                                  std::size_t m,
                                                                  const std::vector<double>& memory,
                                                                  const std::vector<double>& upstream,
                                                                  const std::vector<double>& previous,
                                                                  const std::vector<double>& forget);

// Accumulate forget gradients for read-head weights.
// reads[t,h,n], upstream[t,m], previous[t,m], forget[t,m] -> result[m,h,n].
std::vector<double> ntm_training_lstm_forget_lstm_forget_k_trainer(std::size_t t, std::size_t h, std::size_t n,
                                                                  std::size_t m,
                                                                  const std::vector<double>& reads,
                                                                  const std::vector<double>& upstream,
                                                                  const std::vector<double>& previous,
                                                                  const std::vector<double>& forget);

// Accumulate forget gradients for joint weights using concatenated features and a bias column.
// features[t,n], upstream[t,m], previous[t,m], forget[t,m] -> result[m,n].
std::vector<double> ntm_training_lstm_forget_lstm_forget_trainer(std::size_t t, std::size_t n, std::size_t m,
                                                                const std::vector<double>& features,
                                                                const std::vector<double>& upstream,
                                                                const std::vector<double>& previous,
                                                                const std::vector<double>& forget);

// Accumulate forget gradients for recurrent weights.
// hidden[t,m], upstream[t,m], previous[t,m], forget[t,m] -> result[m,m].
std::vector<double> ntm_training_lstm_forget_lstm_forget_u_trainer(std::size_t t, std::size_t m,
                                                                  const std::vector<double>& hidden,
                                                                  const std::vector<double>& upstream,
                                                                  const std::vector<double>& previous,
                                                                  const std::vector<double>& forget);

// Accumulate forget gradients for context weights.
// context[t,n], upstream[t,m], previous[t,m], forget[t,m] -> result[m,n].
std::vector<double> ntm_training_lstm_forget_lstm_forget_v_trainer(std::size_t t, std::size_t n, std::size_t m,
                                                                  const std::vector<double>& context,
                                                                  const std::vector<double>& upstream,
                                                                  const std::vector<double>& previous,
                                                                  const std::vector<double>& forget);

// Accumulate forget gradients for input weights.
// data[t,n], upstream[t,m], previous[t,m], forget[t,m] -> result[m,n].
std::vector<double> ntm_training_lstm_forget_lstm_forget_w_trainer(std::size_t t, std::size_t n, std::size_t m,
                                                                  const std::vector<double>& data,
                                                                  const std::vector<double>& upstream,
                                                                  const std::vector<double>& previous,
                                                                  const std::vector<double>& forget);

// Accumulate input gradients for bias.
// upstream[t,m], candidate[t,m], inputs[t,m] -> result[m].
std::vector<double> ntm_training_lstm_input_lstm_input_b_trainer(std::size_t t, std::size_t m,
                                                                const std::vector<double>& upstream,
                                                                const std::vector<double>& candidate,
                                                                const std::vector<double>& inputs);

// Accumulate input gradients for memory weights.
// memory[t,h,n], upstream[t,m], candidate[t,m], inputs[t,m] -> result[m,h,n].
std::vector<double> ntm_training_lstm_input_lstm_input_d_trainer(std::size_t t, std::size_t h, std::size_t n,
                                                                std::size_t m,
                                                                const std::vector<double>& memory,
                                                                const std::vector<double>& upstream,
                                                                const std::vector<double>& candidate,
                                                                const std::vector<double>& inputs);

// Accumulate input gradients for read-head weights.
// reads[t,h,n], upstream[t,m], candidate[t,m], inputs[t,m] -> result[m,h,n].
std::vector<double> ntm_training_lstm_input_lstm_input_k_trainer(std::size_t t, std::size_t h, std::size_t n,
                                                                std::size_t m,
                                                                const std::vector<double>& reads,
                                                                const std::vector<double>& upstream,
                                                                const std::vector<double>& candidate,
                                                                const std::vector<double>& inputs);

// Accumulate input gradients for joint weights using concatenated features and a bias column.
// features[t,n], upstream[t,m], candidate[t,m], inputs[t,m] -> result[m,n].
std::vector<double> ntm_training_lstm_input_lstm_input_trainer(std::size_t t, std::size_t n, std::size_t m,
                                                              const std::vector<double>& features,
                                                              const std::vector<double>& upstream,
                                                              const std::vector<double>& candidate,
                                                              const std::vector<double>& inputs);

// Accumulate input gradients for recurrent weights.
// hidden[t,m], upstream[t,m], candidate[t,m], inputs[t,m] -> result[m,m].
std::vector<double> ntm_training_lstm_input_lstm_input_u_trainer(std::size_t t, std::size_t m,
                                                                const std::vector<double>& hidden,
                                                                const std::vector<double>& upstream,
                                                                const std::vector<double>& candidate,
                                                                const std::vector<double>& inputs);

// Accumulate input gradients for context weights.
// context[t,n], upstream[t,m], candidate[t,m], inputs[t,m] -> result[m,n].
std::vector<double> ntm_training_lstm_input_lstm_input_v_trainer(std::size_t t, std::size_t n, std::size_t m,
                                                                const std::vector<double>& context,
                                                                const std::vector<double>& upstream,
                                                                const std::vector<double>& candidate,
                                                                const std::vector<double>& inputs);

// Accumulate input gradients for input weights.
// data[t,n], upstream[t,m], candidate[t,m], inputs[t,m] -> result[m,n].
std::vector<double> ntm_training_lstm_input_lstm_input_w_trainer(std::size_t t, std::size_t n, std::size_t m,
                                                                const std::vector<double>& data,
                                                                const std::vector<double>& upstream,
                                                                const std::vector<double>& candidate,
                                                                const std::vector<double>& inputs);

// Accumulate output gradients for bias.
// upstream[t,m], cell[t,m], outputs[t,m] -> result[m].
std::vector<double> ntm_training_lstm_output_lstm_output_b_trainer(std::size_t t, std::size_t m,
                                                                  const std::vector<double>& upstream,
                                                                  const std::vector<double>& cell,
                                                                  const std::vector<double>& outputs);

// Accumulate output gradients for memory weights.
// memory[t,h,n], upstream[t,m], cell[t,m], outputs[t,m] -> result[m,h,n].
std::vector<double> ntm_training_lstm_output_lstm_output_d_trainer(
    std::size_t t, std::size_t h, std::size_t n, std::size_t m, const std::vector<double>& memory,
    const std::vector<double>& upstream, const std::vector<double>& cell, const std::vector<double>& outputs);

// Accumulate output gradients for read-head weights.
// reads[t,h,n], upstream[t,m], cell[t,m], outputs[t,m] -> result[m,h,n].
std::vector<double> ntm_training_lstm_output_lstm_output_k_trainer(
    std::size_t t, std::size_t h, std::size_t n, std::size_t m, const std::vector<double>& reads,
    const std::vector<double>& upstream, const std::vector<double>& cell, const std::vector<double>& outputs);

// Accumulate output gradients for joint weights using concatenated features and a bias column.
// features[t,n], upstream[t,m], cell[t,m], outputs[t,m] -> result[m,n].
std::vector<double> ntm_training_lstm_output_lstm_output_trainer(std::size_t t, std::size_t n, std::size_t m,
                                                                const std::vector<double>& features,
                                                                const std::vector<double>& upstream,
                                                                const std::vector<double>& cell,
                                                                const std::vector<double>& outputs);

// Accumulate output gradients for recurrent weights.
// hidden[t,m], upstream[t,m], cell[t,m], outputs[t,m] -> result[m,m].
std::vector<double> ntm_training_lstm_output_lstm_output_u_trainer(std::size_t t, std::size_t m,
                                                                  const std::vector<double>& hidden,
                                                                  const std::vector<double>& upstream,
                                                                  const std::vector<double>& cell,
                                                                  const std::vector<double>& outputs);

// Accumulate output gradients for context weights.
// context[t,n], upstream[t,m], cell[t,m], outputs[t,m] -> result[m,n].
std::vector<double> ntm_training_lstm_output_lstm_output_v_trainer(std::size_t t, std::size_t n, std::size_t m,
                                                                  const std::vector<double>& context,
                                                                  const std::vector<double>& upstream,
                                                                  const std::vector<double>& cell,
                                                                  const std::vector<double>& outputs);

// Accumulate output gradients for input weights.
// data[t,n], upstream[t,m], cell[t,m], outputs[t,m] -> result[m,n].
std::vector<double> ntm_training_lstm_output_lstm_output_w_trainer(std::size_t t, std::size_t n, std::size_t m,
                                                                  const std::vector<double>& data,
                                                                  const std::vector<double>& upstream,
                                                                  const std::vector<double>& cell,
                                                                  const std::vector<double>& outputs);

bool check_intelligence_training_lstm_activation();
