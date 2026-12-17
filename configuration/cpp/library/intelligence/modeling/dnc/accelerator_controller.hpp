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

// Combine content addressing with usage-based write allocation.
// keys[n], strength, memory[m,n], usage[m], allocation_gate, write_gate -> result[m].
std::vector<double> ntm_modeling_dnc_memory_addressing(std::size_t n, std::size_t m,
                                                      const std::vector<double>& keys, double strength,
                                                      const std::vector<double>& memory,
                                                      const std::vector<double>& usage,
                                                      double allocation_gate, double write_gate);

// Allocate free locations in ascending usage order.
// usage[m] -> result[m].
std::vector<double> ntm_modeling_dnc_memory_allocation_weighting(std::size_t m,
                                                                const std::vector<double>& usage);

// Follow temporal links in the backward direction.
// links[m,m], weights[h,m] -> result[h,m].
std::vector<double> ntm_modeling_dnc_memory_backward_weighting(std::size_t m, std::size_t h,
                                                              const std::vector<double>& links,
                                                              const std::vector<double>& weights);

// Follow temporal links in the forward direction.
// links[m,m], weights[h,m] -> result[h,m].
std::vector<double> ntm_modeling_dnc_memory_forward_weighting(std::size_t m, std::size_t h,
                                                             const std::vector<double>& links,
                                                             const std::vector<double>& weights);

// Softmax of strength-scaled cosine similarities.
// keys[h,n], strength[h], memory[m,n] -> result[h,m].
std::vector<double> ntm_modeling_dnc_memory_matrix_content_based_addressing(
    std::size_t h, std::size_t n, std::size_t m, const std::vector<double>& keys,
    const std::vector<double>& strength, const std::vector<double>& memory);

// Erase and add a single write head.
// memory[m,n], weights[m], value[n], erase[n] -> result[m,n].
std::vector<double> ntm_modeling_dnc_memory_memory_matrix(std::size_t m, std::size_t n,
                                                         const std::vector<double>& memory,
                                                         const std::vector<double>& weights,
                                                         const std::vector<double>& value,
                                                         const std::vector<double>& erase);

// Combine all read-head free gates.
// weights[h,m], free[h] -> result[m].
std::vector<double> ntm_modeling_dnc_memory_memory_retention_vector(std::size_t h, std::size_t m,
                                                                   const std::vector<double>& weights,
                                                                   const std::vector<double>& free);

// Update temporal precedence after a write.
// weights[m], previous[m] -> result[m].
std::vector<double> ntm_modeling_dnc_memory_precedence_weighting(std::size_t m,
                                                                const std::vector<double>& weights,
                                                                const std::vector<double>& previous);

// Stable ascending usage permutation with zero-based indices.
// usage[m] -> result[m].
std::vector<double> ntm_modeling_dnc_memory_sort_vector(std::size_t m, const std::vector<double>& usage);

// Update directed write links and clear self-links.
// links[m,m], weights[m], previous[m] -> result[m,m].
std::vector<double> ntm_modeling_dnc_memory_temporal_link_matrix(std::size_t m,
                                                                const std::vector<double>& links,
                                                                const std::vector<double>& weights,
                                                                const std::vector<double>& previous);

// Update usage after writes and frees.
// usage[m], weights[m], retention[m] -> result[m].
std::vector<double> ntm_modeling_dnc_memory_usage_vector(std::size_t m, const std::vector<double>& usage,
                                                        const std::vector<double>& weights,
                                                        const std::vector<double>& retention);

// Softmax of strength-scaled cosine similarities.
// keys[n], strength, memory[m,n] -> result[m].
std::vector<double> ntm_modeling_dnc_memory_vector_content_based_addressing(std::size_t n, std::size_t m,
                                                                           const std::vector<double>& keys,
                                                                           double strength,
                                                                           const std::vector<double>& memory);

// Softmax of strength-scaled cosine similarities.
// keys[h,n], strength[h], memory[m,n] -> result[h,m].
std::vector<double> ntm_modeling_dnc_read_heads_read_content_weighting(std::size_t h, std::size_t n,
                                                                      std::size_t m,
                                                                      const std::vector<double>& keys,
                                                                      const std::vector<double>& strength,
                                                                      const std::vector<double>& memory);

// Weighted read from each memory head.
// memory[m,n], weights[h,m] -> result[h,n].
std::vector<double> ntm_modeling_dnc_read_heads_read_vectors(std::size_t m, std::size_t n, std::size_t h,
                                                            const std::vector<double>& memory,
                                                            const std::vector<double>& weights);

// Mix backward, content and forward read modes.
// modes[h,3], backward[h,m], content[h,m], forward[h,m] -> result[h,m].
std::vector<double> ntm_modeling_dnc_read_heads_read_weighting(std::size_t h, std::size_t m,
                                                              const std::vector<double>& modes,
                                                              const std::vector<double>& backward,
                                                              const std::vector<double>& content,
                                                              const std::vector<double>& forward);

// Project controller state to interface parameters.
// weights[h,m,n], hidden[n] -> result[h,m].
std::vector<double> ntm_modeling_dnc_top_interface_matrix(std::size_t h, std::size_t m, std::size_t n,
                                                         const std::vector<double>& weights,
                                                         const std::vector<double>& hidden);

// Decode read keys into soft memory reads.
// keys[h,n], memory[m,n] -> result[h,n].
std::vector<double> ntm_modeling_dnc_top_interface_top(std::size_t h, std::size_t n, std::size_t m,
                                                      const std::vector<double>& keys,
                                                      const std::vector<double>& memory);

// Project controller state to interface parameters.
// weights[m,n], hidden[n] -> result[m].
std::vector<double> ntm_modeling_dnc_top_interface_vector(std::size_t m, std::size_t n,
                                                         const std::vector<double>& weights,
                                                         const std::vector<double>& hidden);

// Combine read vectors and direct controller output.
// projection[p,h,n], reads[h,n], direct[p,d], hidden[d] -> result[p].
std::vector<double> ntm_modeling_dnc_top_output_vector(std::size_t p, std::size_t h, std::size_t n,
                                                      std::size_t d, const std::vector<double>& projection,
                                                      const std::vector<double>& reads,
                                                      const std::vector<double>& direct,
                                                      const std::vector<double>& hidden);

// Read external memory and project controller output.
// keys[h,n], memory[m,n], projection[p,h,n], direct[p,d], hidden[d] -> result[p].
std::vector<double> ntm_modeling_dnc_top_top(std::size_t h, std::size_t n, std::size_t m, std::size_t p,
                                            std::size_t d, const std::vector<double>& keys,
                                            const std::vector<double>& memory,
                                            const std::vector<double>& projection,
                                            const std::vector<double>& direct,
                                            const std::vector<double>& hidden);

// Read external memory and project controller output with learned bias.
// keys[h,n], memory[m,n], projection[p,h,n], direct[p,d], hidden[d], bias[p] -> result[p].
std::vector<double> ntm_modeling_dnc_trained_trained_top(
    std::size_t h, std::size_t n, std::size_t m, std::size_t p, std::size_t d,
    const std::vector<double>& keys, const std::vector<double>& memory, const std::vector<double>& projection,
    const std::vector<double>& direct, const std::vector<double>& hidden, const std::vector<double>& bias);

// Softmax of strength-scaled cosine similarities.
// keys[n], strength, memory[m,n] -> result[m].
std::vector<double> ntm_modeling_dnc_write_heads_write_content_weighting(std::size_t n, std::size_t m,
                                                                        const std::vector<double>& keys,
                                                                        double strength,
                                                                        const std::vector<double>& memory);

// Gate the mixture of allocation and content weights.
// allocation[m], content[m], allocation_gate, write_gate -> result[m].
std::vector<double> ntm_modeling_dnc_write_heads_write_weighting(std::size_t m,
                                                                const std::vector<double>& allocation,
                                                                const std::vector<double>& content,
                                                                double allocation_gate, double write_gate);

bool check_intelligence_modeling_dnc_memory();
