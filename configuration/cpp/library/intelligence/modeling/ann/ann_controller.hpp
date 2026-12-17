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

// Scaled dot-product attention per head with additive mask.
// keys[h,p,n], queries[h,m,n], values[h,p,d], mask[m,p] -> result[h,m,d].
std::vector<double> ntm_modeling_ann_components_masked_multi_head_attention(
    std::size_t h, std::size_t p, std::size_t n, std::size_t m, std::size_t d,
    const std::vector<double>& keys, const std::vector<double>& queries, const std::vector<double>& values,
    const std::vector<double>& mask);

// Scaled dot-product attention with additive mask.
// keys[p,n], queries[m,n], values[p,d], mask[m,p] -> result[m,d].
std::vector<double> ntm_modeling_ann_components_masked_scaled_dot_product_attention(
    std::size_t p, std::size_t n, std::size_t m, std::size_t d, const std::vector<double>& keys,
    const std::vector<double>& queries, const std::vector<double>& values, const std::vector<double>& mask);

// Scaled dot-product attention per head.
// keys[h,p,n], queries[h,m,n], values[h,p,d] -> result[h,m,d].
std::vector<double> ntm_modeling_ann_components_multi_head_attention(
    std::size_t h, std::size_t p, std::size_t n, std::size_t m, std::size_t d,
    const std::vector<double>& keys, const std::vector<double>& queries, const std::vector<double>& values);

// Scaled dot-product attention.
// keys[p,n], queries[m,n], values[p,d] -> result[m,d].
std::vector<double> ntm_modeling_ann_components_scaled_dot_product_attention(
    std::size_t p, std::size_t n, std::size_t m, std::size_t d, const std::vector<double>& keys,
    const std::vector<double>& queries, const std::vector<double>& values);

// Two affine layers with a rectified hidden layer.
// first[n,p], bias1[p], second[p,d], bias2[d], data[m,n] -> result[m,d].
std::vector<double> ntm_modeling_ann_controller_fnn_fnn(std::size_t n, std::size_t p, std::size_t d,
                                                       std::size_t m, const std::vector<double>& first,
                                                       const std::vector<double>& bias1,
                                                       const std::vector<double>& second,
                                                       const std::vector<double>& bias2,
                                                       const std::vector<double>& data);

// Standard LSTM step with candidate, input, forget and output rows.
// weights[4,m,n], recurrent[4,m,m], bias[4,m], previous[m], hidden[m], data[n] -> result[m].
std::vector<double> ntm_modeling_ann_controller_lstm_lstm(
    std::size_t m, std::size_t n, const std::vector<double>& weights, const std::vector<double>& recurrent,
    const std::vector<double>& bias, const std::vector<double>& previous, const std::vector<double>& hidden,
    const std::vector<double>& data);

// Normalize each token and apply learned scale and bias.
// data[m,n], gain[n], bias[n] -> result[m,n].
std::vector<double> ntm_modeling_ann_functions_layer_norm(std::size_t m, std::size_t n,
                                                         const std::vector<double>& data,
                                                         const std::vector<double>& gain,
                                                         const std::vector<double>& bias);

// Add positional embeddings to tokens.
// data[m,n], encoding[m,n] -> result[m,n].
std::vector<double> ntm_modeling_ann_functions_positional_encoding(std::size_t m, std::size_t n,
                                                                  const std::vector<double>& data,
                                                                  const std::vector<double>& encoding);

// Embed input tokens with bias.
// weights[n,d], data[m,n], bias[d] -> result[m,d].
std::vector<double> ntm_modeling_ann_inputs_inputs_vector(std::size_t n, std::size_t d, std::size_t m,
                                                         const std::vector<double>& weights,
                                                         const std::vector<double>& data,
                                                         const std::vector<double>& bias);

// Project tokens into keys.
// weights[n,d], data[m,n] -> result[m,d].
std::vector<double> ntm_modeling_ann_inputs_keys_vector(std::size_t n, std::size_t d, std::size_t m,
                                                       const std::vector<double>& weights,
                                                       const std::vector<double>& data);

// Project tokens into queries.
// weights[n,d], data[m,n] -> result[m,d].
std::vector<double> ntm_modeling_ann_inputs_queries_vector(std::size_t n, std::size_t d, std::size_t m,
                                                          const std::vector<double>& weights,
                                                          const std::vector<double>& data);

// Project tokens into values.
// weights[n,d], data[m,n] -> result[m,d].
std::vector<double> ntm_modeling_ann_inputs_values_vector(std::size_t n, std::size_t d, std::size_t m,
                                                         const std::vector<double>& weights,
                                                         const std::vector<double>& data);

// Cross attention with residual feed-forward block and output projection.
// data[m,n], context[p,n], first[n,h], bias1[h], second[h,n], bias2[n], projection[n,d] -> result[m,d].
std::vector<double> ntm_modeling_ann_top_controller(
    std::size_t m, std::size_t n, std::size_t p, std::size_t h, std::size_t d,
    const std::vector<double>& data, const std::vector<double>& context, const std::vector<double>& first,
    const std::vector<double>& bias1, const std::vector<double>& second, const std::vector<double>& bias2,
    const std::vector<double>& projection);

// Cross attention with residual feed-forward block.
// data[m,n], context[p,n], first[n,h], bias1[h], second[h,n], bias2[n] -> result[m,n].
std::vector<double> ntm_modeling_ann_top_decoder(
    std::size_t m, std::size_t n, std::size_t p, std::size_t h, const std::vector<double>& data,
    const std::vector<double>& context, const std::vector<double>& first, const std::vector<double>& bias1,
    const std::vector<double>& second, const std::vector<double>& bias2);

// Self attention with residual feed-forward block.
// data[m,n], first[n,h], bias1[h], second[h,n], bias2[n] -> result[m,n].
std::vector<double> ntm_modeling_ann_top_encoder(std::size_t m, std::size_t n, std::size_t h,
                                                const std::vector<double>& data,
                                                const std::vector<double>& first,
                                                const std::vector<double>& bias1,
                                                const std::vector<double>& second,
                                                const std::vector<double>& bias2);

bool check_intelligence_modeling_ann_components();

// PU-NTM frame in row-major order. Dimensions follow SIZE_L, X, R, W, M, S as applicable.
// bias[length], hidden[length] -> result[length].
std::vector<double> accelerator_positional_encoding_frame(std::size_t length,
    const std::vector<double>& bias, const std::vector<double>& hidden);

// PU-NTM frame in row-major order. Dimensions follow SIZE_L, X, R, W, M, S as applicable.
// bias[length], xi[length], hidden[length] -> result[length].
std::vector<double> accelerator_layer_norm_frame(std::size_t length,
    const std::vector<double>& bias, const std::vector<double>& xi,
    const std::vector<double>& hidden);

// PU-NTM frame in row-major order. Dimensions follow SIZE_L, X, R, W, M, S as applicable.
// weights[length,inputs], keys[heads,length,width], values[heads,length,depth],
// recurrent[length,length], projection[length,channels], bias[length], data[inputs],
// queries[heads,width], rho[heads,depth], xi[channels], hidden[length] -> result[length].
std::vector<double> accelerator_controller_frame(std::size_t length, std::size_t inputs,
    std::size_t heads, std::size_t width, std::size_t depth, std::size_t channels,
    const std::vector<double>& weights, const std::vector<double>& keys,
    const std::vector<double>& values, const std::vector<double>& recurrent,
    const std::vector<double>& projection, const std::vector<double>& bias,
    const std::vector<double>& data, const std::vector<double>& queries,
    const std::vector<double>& rho, const std::vector<double>& xi,
    const std::vector<double>& hidden);

// PU-NTM frame in row-major order. Dimensions follow SIZE_L, X, R, W, M, S as applicable.
// weights[length,inputs], keys[heads,length,width], values[heads,length,depth],
// recurrent[length,length], projection[length,channels], data[inputs], queries[heads,width],
// rho[heads,depth], xi[channels], hidden[length], mask[length] -> result[length].
std::vector<double> accelerator_decoder_frame(std::size_t length, std::size_t inputs,
    std::size_t heads, std::size_t width, std::size_t depth, std::size_t channels,
    const std::vector<double>& weights, const std::vector<double>& keys,
    const std::vector<double>& values, const std::vector<double>& recurrent,
    const std::vector<double>& projection, const std::vector<double>& data,
    const std::vector<double>& queries, const std::vector<double>& rho,
    const std::vector<double>& xi, const std::vector<double>& hidden,
    const std::vector<double>& mask);

// PU-NTM frame in row-major order. Dimensions follow SIZE_L, X, R, W, M, S as applicable.
// weights[length,inputs], keys[heads,length,width], values[heads,length,depth],
// recurrent[length,length], projection[length,channels], bias[length], data[inputs],
// queries[heads,width], rho[heads,depth], xi[channels], hidden[length] -> result[length].
std::vector<double> accelerator_encoder_frame(std::size_t length, std::size_t inputs,
    std::size_t heads, std::size_t width, std::size_t depth, std::size_t channels,
    const std::vector<double>& weights, const std::vector<double>& keys,
    const std::vector<double>& values, const std::vector<double>& recurrent,
    const std::vector<double>& projection, const std::vector<double>& bias,
    const std::vector<double>& data, const std::vector<double>& queries,
    const std::vector<double>& rho, const std::vector<double>& xi,
    const std::vector<double>& hidden);

// PU-NTM frame in row-major order. Dimensions follow SIZE_L, X, R, W, M, S as applicable.
// keys[heads,length,width], values[heads,length,depth], queries[heads,width] -> result[heads *
// depth].
std::vector<double> accelerator_scaled_dot_product_attention_frame(std::size_t length,
    std::size_t heads, std::size_t width, std::size_t depth, const std::vector<double>& keys,
    const std::vector<double>& values, const std::vector<double>& queries);

// PU-NTM frame in row-major order. Dimensions follow SIZE_L, X, R, W, M, S as applicable.
// weights[length,heads,depth], keys[heads,length,width], values[heads,length,depth],
// queries[heads,width], mask[length] -> result[length].
std::vector<double> accelerator_masked_multi_head_attention_frame(std::size_t length,
    std::size_t heads, std::size_t width, std::size_t depth, const std::vector<double>& weights,
    const std::vector<double>& keys, const std::vector<double>& values,
    const std::vector<double>& queries, const std::vector<double>& mask);

// PU-NTM frame in row-major order. Dimensions follow SIZE_L, X, R, W, M, S as applicable.
// weights[length,heads,depth], keys[heads,length,width], values[heads,length,depth],
// queries[heads,width] -> result[length].
std::vector<double> accelerator_multi_head_attention_frame(std::size_t length, std::size_t heads,
    std::size_t width, std::size_t depth, const std::vector<double>& weights,
    const std::vector<double>& keys, const std::vector<double>& values,
    const std::vector<double>& queries);

// PU-NTM frame in row-major order. Dimensions follow SIZE_L, X, R, W, M, S as applicable.
// keys[heads,length,width], values[heads,length,depth], queries[heads,width], mask[length] ->
// result[heads * depth].
std::vector<double> accelerator_masked_scaled_dot_product_attention_frame(std::size_t length,
    std::size_t heads, std::size_t width, std::size_t depth, const std::vector<double>& keys,
    const std::vector<double>& values, const std::vector<double>& queries,
    const std::vector<double>& mask);

// PU-NTM frame in row-major order. Dimensions follow SIZE_L, X, R, W, M, S as applicable.
// weights[length,inputs], keys[heads,length,width], values[heads,length,depth],
// recurrent[length,length], projection[length,channels], bias[length], data[inputs],
// queries[heads,width], rho[heads,depth], xi[channels], hidden[length], previous[length] ->
// result[2 * length].
// Mode 0 selects standard products and mode 1 selects causal convolution.
// Pass zero previous cells after reset or resize. The result contains H followed by the new cells.
std::vector<double> accelerator_lstm_frame(std::size_t length, std::size_t inputs,
    std::size_t heads, std::size_t width, std::size_t depth, std::size_t channels,
    std::size_t mode, const std::vector<double>& weights, const std::vector<double>& keys,
    const std::vector<double>& values, const std::vector<double>& recurrent,
    const std::vector<double>& projection, const std::vector<double>& bias,
    const std::vector<double>& data, const std::vector<double>& queries,
    const std::vector<double>& rho, const std::vector<double>& xi,
    const std::vector<double>& hidden, const std::vector<double>& previous);

// PU-NTM frame in row-major order. Dimensions follow SIZE_L, X, R, W, M, S as applicable.
// weights[length,inputs], keys[heads,length,width], values[heads,length,depth],
// recurrent[length,length], projection[length,channels], bias[length], data[inputs],
// queries[heads,width], rho[heads,depth], xi[channels], hidden[length] -> result[length].
// Mode 0 selects standard products and mode 1 selects causal convolution.
std::vector<double> accelerator_fnn_frame(std::size_t length, std::size_t inputs,
    std::size_t heads, std::size_t width, std::size_t depth, std::size_t channels,
    std::size_t mode, const std::vector<double>& weights, const std::vector<double>& keys,
    const std::vector<double>& values, const std::vector<double>& recurrent,
    const std::vector<double>& projection, const std::vector<double>& bias,
    const std::vector<double>& data, const std::vector<double>& queries,
    const std::vector<double>& rho, const std::vector<double>& xi,
    const std::vector<double>& hidden);

// PU-NTM frame in row-major order. Dimensions follow SIZE_L, X, R, W, M, S as applicable.
// projection[length,channels], xi[channels] -> result[length].
std::vector<double> accelerator_values_vector_frame(std::size_t length, std::size_t channels,
    const std::vector<double>& projection, const std::vector<double>& xi);

// PU-NTM frame in row-major order. Dimensions follow SIZE_L, X, R, W, M, S as applicable.
// recurrent[length,length], hidden[length] -> result[length].
std::vector<double> accelerator_queries_vector_frame(std::size_t length,
    const std::vector<double>& recurrent, const std::vector<double>& hidden);

// PU-NTM frame in row-major order. Dimensions follow SIZE_L, X, R, W, M, S as applicable.
// weights[length,inputs], bias[length], data[inputs] -> result[length].
std::vector<double> accelerator_inputs_vector_frame(std::size_t length, std::size_t inputs,
    const std::vector<double>& weights, const std::vector<double>& bias,
    const std::vector<double>& data);

// PU-NTM frame in row-major order. Dimensions follow SIZE_L, X, R, W, M, S as applicable.
// weights[length,inputs], data[inputs] -> result[length].
std::vector<double> accelerator_keys_vector_frame(std::size_t length, std::size_t inputs,
    const std::vector<double>& weights, const std::vector<double>& data);
