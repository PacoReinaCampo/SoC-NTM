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

// Accumulate fnn gradients for bias.
// upstream[t,m], activation[t,m] -> result[m].
std::vector<double> ntm_training_fnn_fnn_b_trainer(std::size_t t, std::size_t m,
                                                  const std::vector<double>& upstream,
                                                  const std::vector<double>& activation);

// Accumulate fnn gradients for memory weights.
// memory[t,h,n], upstream[t,m], activation[t,m] -> result[m,h,n].
std::vector<double> ntm_training_fnn_fnn_d_trainer(std::size_t t, std::size_t h, std::size_t n, std::size_t m,
                                                  const std::vector<double>& memory,
                                                  const std::vector<double>& upstream,
                                                  const std::vector<double>& activation);

// Accumulate fnn gradients for read-head weights.
// reads[t,h,n], upstream[t,m], activation[t,m] -> result[m,h,n].
std::vector<double> ntm_training_fnn_fnn_k_trainer(std::size_t t, std::size_t h, std::size_t n, std::size_t m,
                                                  const std::vector<double>& reads,
                                                  const std::vector<double>& upstream,
                                                  const std::vector<double>& activation);

// Accumulate fnn gradients for joint weights using concatenated features and a bias column.
// features[t,n], upstream[t,m], activation[t,m] -> result[m,n].
std::vector<double> ntm_training_fnn_fnn_trainer(std::size_t t, std::size_t n, std::size_t m,
                                                const std::vector<double>& features,
                                                const std::vector<double>& upstream,
                                                const std::vector<double>& activation);

// Accumulate fnn gradients for recurrent weights.
// hidden[t,m], upstream[t,m], activation[t,m] -> result[m,m].
std::vector<double> ntm_training_fnn_fnn_u_trainer(std::size_t t, std::size_t m,
                                                  const std::vector<double>& hidden,
                                                  const std::vector<double>& upstream,
                                                  const std::vector<double>& activation);

// Accumulate fnn gradients for context weights.
// context[t,n], upstream[t,m], activation[t,m] -> result[m,n].
std::vector<double> ntm_training_fnn_fnn_v_trainer(std::size_t t, std::size_t n, std::size_t m,
                                                  const std::vector<double>& context,
                                                  const std::vector<double>& upstream,
                                                  const std::vector<double>& activation);

// Accumulate fnn gradients for input weights.
// data[t,n], upstream[t,m], activation[t,m] -> result[m,n].
std::vector<double> ntm_training_fnn_fnn_w_trainer(std::size_t t, std::size_t n, std::size_t m,
                                                  const std::vector<double>& data,
                                                  const std::vector<double>& upstream,
                                                  const std::vector<double>& activation);

bool check_intelligence_training_fnn();
