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

#include "ann/components/accelerator_masked_multi_head_attention.h"
#include "ann/components/accelerator_masked_scaled_dot_product_attention.h"
#include "ann/components/accelerator_multi_head_attention.h"
#include "ann/components/accelerator_scaled_dot_product_attention.h"
#include "ann/controller/fnn/accelerator_fnn.h"
#include "ann/controller/lstm/accelerator_lstm.h"
#include "ann/functions/accelerator_layer_norm.h"
#include "ann/functions/accelerator_positional_encoding.h"
#include "ann/inputs/accelerator_inputs_vector.h"
#include "ann/inputs/accelerator_keys_vector.h"
#include "ann/inputs/accelerator_queries_vector.h"
#include "ann/inputs/accelerator_values_vector.h"
#include "ann/top/accelerator_controller.h"
#include "ann/top/accelerator_decoder.h"
#include "ann/top/accelerator_encoder.h"
#include "dnc/memory/accelerator_addressing.h"
#include "dnc/memory/accelerator_allocation_weighting.h"
#include "dnc/memory/accelerator_backward_weighting.h"
#include "dnc/memory/accelerator_forward_weighting.h"
#include "dnc/memory/accelerator_matrix_content_based_addressing.h"
#include "dnc/memory/accelerator_memory_matrix.h"
#include "dnc/memory/accelerator_memory_retention_vector.h"
#include "dnc/memory/accelerator_precedence_weighting.h"
#include "dnc/memory/accelerator_sort_vector.h"
#include "dnc/memory/accelerator_temporal_link_matrix.h"
#include "dnc/memory/accelerator_usage_vector.h"
#include "dnc/memory/accelerator_vector_content_based_addressing.h"
#include "dnc/read_heads/accelerator_read_content_weighting.h"
#include "dnc/read_heads/accelerator_read_vectors.h"
#include "dnc/read_heads/accelerator_read_weighting.h"
#include "dnc/top/accelerator_interface_matrix.h"
#include "dnc/top/accelerator_interface_top.h"
#include "dnc/top/accelerator_interface_vector.h"
#include "dnc/top/accelerator_output_vector.h"
#include "dnc/top/accelerator_top.h"
#include "dnc/trained/accelerator_trained_top.h"
#include "dnc/write_heads/accelerator_write_content_weighting.h"
#include "dnc/write_heads/accelerator_write_weighting.h"
#include "fnn/convolutional/accelerator_controller.h"
#include "fnn/standard/accelerator_controller.h"
#include "lstm/convolutional/accelerator_activation_gate_vector.h"
#include "lstm/convolutional/accelerator_controller.h"
#include "lstm/convolutional/accelerator_forget_gate_vector.h"
#include "lstm/convolutional/accelerator_hidden_gate_vector.h"
#include "lstm/convolutional/accelerator_input_gate_vector.h"
#include "lstm/convolutional/accelerator_output_gate_vector.h"
#include "lstm/convolutional/accelerator_state_gate_vector.h"
#include "lstm/standard/accelerator_activation_gate_vector.h"
#include "lstm/standard/accelerator_controller.h"
#include "lstm/standard/accelerator_forget_gate_vector.h"
#include "lstm/standard/accelerator_hidden_gate_vector.h"
#include "lstm/standard/accelerator_input_gate_vector.h"
#include "lstm/standard/accelerator_output_gate_vector.h"
#include "lstm/standard/accelerator_state_gate_vector.h"
#include "ntm/memory/accelerator_addressing.h"
#include "ntm/memory/accelerator_matrix_content_based_addressing.h"
#include "ntm/memory/accelerator_vector_content_based_addressing.h"
#include "ntm/read_heads/accelerator_reading.h"
#include "ntm/top/accelerator_interface_matrix.h"
#include "ntm/top/accelerator_interface_top.h"
#include "ntm/top/accelerator_interface_vector.h"
#include "ntm/top/accelerator_output_vector.h"
#include "ntm/top/accelerator_top.h"
#include "ntm/trained/accelerator_trained_top.h"
#include "ntm/write_heads/accelerator_erasing.h"
#include "ntm/write_heads/accelerator_writing.h"
