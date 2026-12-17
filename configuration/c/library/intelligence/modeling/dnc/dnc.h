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

#include "memory/accelerator_addressing.h"
#include "memory/accelerator_allocation_weighting.h"
#include "memory/accelerator_backward_weighting.h"
#include "memory/accelerator_forward_weighting.h"
#include "memory/accelerator_matrix_content_based_addressing.h"
#include "memory/accelerator_memory_matrix.h"
#include "memory/accelerator_memory_retention_vector.h"
#include "memory/accelerator_precedence_weighting.h"
#include "memory/accelerator_sort_vector.h"
#include "memory/accelerator_temporal_link_matrix.h"
#include "memory/accelerator_usage_vector.h"
#include "memory/accelerator_vector_content_based_addressing.h"
#include "read_heads/accelerator_read_content_weighting.h"
#include "read_heads/accelerator_read_vectors.h"
#include "read_heads/accelerator_read_weighting.h"
#include "top/accelerator_interface_matrix.h"
#include "top/accelerator_interface_top.h"
#include "top/accelerator_interface_vector.h"
#include "top/accelerator_output_vector.h"
#include "top/accelerator_top.h"
#include "trained/accelerator_trained_top.h"
#include "write_heads/accelerator_write_content_weighting.h"
#include "write_heads/accelerator_write_weighting.h"
