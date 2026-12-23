////////////////////////////////////////////////////////////////////////////////
//                                            __ _      _     _               //
//                                           / _(_)    | |   | |              //
//                __ _ _   _  ___  ___ _ __ | |_ _  ___| | __| |              //
//               / _` | | | |/ _ \/ _ \ '_ \|  _| |/ _ \ |/ _` |              //
//              | (_| | |_| |  __/  __/ | | | | | |  __/ | (_| |              //
//               \__, |\__,_|\___|\___|_| |_|_| |_|\___|_|\__,_|              //
//                  | |                                                       //
//                  |_|                                                       //
//                                                                            //
//                                                                            //
//              Peripheral-NTM for MPSoC                                      //
//              Neural Turing Machine for MPSoC                               //
//                                                                            //
////////////////////////////////////////////////////////////////////////////////
// Copyright (c) 2020-2021 by the author(s)
//
// Permission is hereby granted, free of charge, to any person obtaining a copy
// of this software and associated documentation files (the "Software"), to deal
// in the Software without restriction, including without limitation the rights
// to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
// copies of the Software, and to permit persons to whom the Software is
// furnished to do so, subject to the following conditions:
//
// The above copyright notice and this permission notice shall be included in
// all copies or substantial portions of the Software.
//
// THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
// IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
// FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
// AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
// LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
// OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN
// THE SOFTWARE.
//
////////////////////////////////////////////////////////////////////////////////
// Author(s):
//   Paco Reina Campo <pacoreinacampo@queenfield.tech>

// Share arithmetic declarations across the design units.
package accelerator_arithmetic_verilog_pkg;

  //////////////////////////////////////////////////////////////////////////////
  // Constants
  //////////////////////////////////////////////////////////////////////////////

  // Data and control widths in bits.
  parameter DATA_SIZE = 64;
  parameter CONTROL_SIZE = 4;

  // Constant encodings for control fields.
  localparam logic [CONTROL_SIZE-1:0] ZERO_CONTROL = 0;
  localparam logic [CONTROL_SIZE-1:0] ONE_CONTROL = 1;
  localparam logic [CONTROL_SIZE-1:0] TWO_CONTROL = 2;
  localparam logic [CONTROL_SIZE-1:0] THREE_CONTROL = 3;
  localparam logic [CONTROL_SIZE-1:0] FOUR_CONTROL = 4;
  localparam logic [CONTROL_SIZE-1:0] FIVE_CONTROL = 5;

  // Reference values for zero udata.
  localparam logic [DATA_SIZE-1:0] ZERO_UDATA = 0;
  localparam logic [DATA_SIZE-1:0] ONE_UDATA = 1;
  localparam logic [DATA_SIZE-1:0] TWO_UDATA = 2;
  localparam logic [DATA_SIZE-1:0] THREE_UDATA = 3;
  localparam logic [DATA_SIZE-1:0] FOUR_UDATA = 4;
  localparam logic [DATA_SIZE-1:0] FIVE_UDATA = 5;

  // Reference values for zero sdata.
  localparam logic [DATA_SIZE-1:0] ZERO_SDATA = 0;
  localparam logic [DATA_SIZE-1:0] ONE_SDATA = 1;
  localparam logic [DATA_SIZE-1:0] TWO_SDATA = 2;
  localparam logic [DATA_SIZE-1:0] THREE_SDATA = 3;
  localparam logic [DATA_SIZE-1:0] FOUR_SDATA = 4;
  localparam logic [DATA_SIZE-1:0] FIVE_SDATA = 5;

  // Reference values for zero real.
  localparam real ZERO_REAL = 0.0;
  localparam real ONE_REAL = 1.0;
  localparam real TWO_REAL = 2.0;
  localparam real THREE_REAL = 3.0;
  localparam real FOUR_REAL = 4.0;
  localparam real FIVE_REAL = 5.0;

  // Constant encodings at the configured data width.
  localparam logic [DATA_SIZE-1:0] ZERO_DATA = 64'h0000000000000000;
  localparam logic [DATA_SIZE-1:0] ONE_DATA = 64'h3ff0000000000000;
  localparam logic [DATA_SIZE-1:0] TWO_DATA = 64'h4000000000000000;
  localparam logic [DATA_SIZE-1:0] THREE_DATA = 64'h4008000000000000;
  localparam logic [DATA_SIZE-1:0] FOUR_DATA = 64'h4010000000000000;
  localparam logic [DATA_SIZE-1:0] FIVE_DATA = 64'h4014000000000000;

  //////////////////////////////////////////////////////////////////////////////
  // Types
  //////////////////////////////////////////////////////////////////////////////

  // Data representation for vector buffer.
  typedef logic [CONTROL_SIZE-1:0][DATA_SIZE-1:0] vector_buffer_t;
  // Data representation for matrix buffer.
  typedef logic [CONTROL_SIZE*CONTROL_SIZE-1:0][DATA_SIZE-1:0] matrix_buffer_t;
  // Data representation for tensor buffer.
  typedef logic [CONTROL_SIZE*CONTROL_SIZE*CONTROL_SIZE-1:0][DATA_SIZE-1:0] tensor_buffer_t;

  //////////////////////////////////////////////////////////////////////////////
  // Functions
  //////////////////////////////////////////////////////////////////////////////

  // Packed buffers store the last index contiguously.
  function automatic int matrix_index(input int i,  // Index along the I dimension.
                                      input int j);
    return i * CONTROL_SIZE + j;
  endfunction

  function automatic int tensor_index(input int i,  // Index along the I dimension.
                                      input int j,  // Index along the J dimension.
                                      input int k);
    return matrix_index(i, j) * CONTROL_SIZE + k;
  endfunction

  // Match IEEE float_pkg.to_real for metavalues, zeros and special values.
  function automatic real float_to_real(
  // Interface value for value.
                                        input logic [63:0] value);
    if (^value === 1'bx || value[62:0] == 0) return 0.0;
    if (&value[62:52]) begin
      if (|value[51:0]) return 0.0;
      return $bitstoreal({value[63], 63'h7fefffffffffffff});
    end
    return $bitstoreal(value);
  endfunction

  // IEEE math_real.UNIFORM, with both seeds carried between samples.
  function automatic logic [64:0] uniform_sample(input integer seed1,  // First generator seed.
                                                 input integer seed2);
    // Working values for k.
    integer k;
    integer z;
    k     = seed1 / 53668;
    seed1 = 40014 * (seed1 - k * 53668) - k * 12211;
    if (seed1 < 0) seed1 += 2147483563;
    k     = seed2 / 52774;
    seed2 = 40692 * (seed2 - k * 52774) - k * 3791;
    if (seed2 < 0) seed2 += 2147483399;
    z = seed1 - seed2;
    if (z < 1) z += 2147483562;
    return {seed1, seed2, z * 4.656613e-10 > 0.5};
  endfunction

  // Compute the scalar randomness generation.
  function automatic logic [DATA_SIZE-1:0] scalar_randomness_generation(
    input integer seed1_in,  // First generator seed.
    input integer seed2_in);
    // Working values for seed1.
    integer                 seed1;
    integer                 seed2;
    logic                   r;
    logic   [DATA_SIZE-1:0] random_sample;

    seed1 = seed1_in;
    seed2 = seed2_in;

    // randomness generation
    for (int m = 0; m < DATA_SIZE; m++) begin
      {seed1, seed2, r} = uniform_sample(seed1, seed2);

      random_sample[m] = r;
    end

    return random_sample;

  endfunction

  // Compute the vector randomness generation.
  function automatic vector_buffer_t vector_randomness_generation(
    input integer data_l_in,  // Extent along L for this call.
    input integer seed1_in,  // First generator seed.
    input integer seed2_in);
    // Working values for seed1.
    integer                         seed1;
    integer                         seed2;
    logic                           r;
    vector_buffer_t                 random_sample;
    logic           [DATA_SIZE-1:0] word_sample;

    seed1 = seed1_in;
    seed2 = seed2_in;

    // randomness generation
    for (int l = 0; l < data_l_in; l++) begin
      for (int m = 0; m < DATA_SIZE; m++) begin
        {seed1, seed2, r} = uniform_sample(seed1, seed2);

        word_sample[m] = r;
      end
      random_sample[l] = word_sample;
    end

    return random_sample;

  endfunction

  // Compute the matrix randomness generation.
  function automatic matrix_buffer_t matrix_randomness_generation(
    input integer data_i_in,  // Extent along I for this call.
    input integer data_j_in,  // Extent along J for this call.
    input integer seed1_in,  // First generator seed.
    input integer seed2_in);
    // Working values for seed1.
    integer                         seed1;
    integer                         seed2;
    logic                           r;
    matrix_buffer_t                 random_sample;
    logic           [DATA_SIZE-1:0] word_sample;

    seed1 = seed1_in;
    seed2 = seed2_in;

    // randomness generation
    for (int i = 0; i < data_i_in; i++) begin
      for (int j = 0; j < data_j_in; j++) begin
        for (int m = 0; m < DATA_SIZE; m++) begin
          {seed1, seed2, r} = uniform_sample(seed1, seed2);

          word_sample[m] = r;
        end
        random_sample[matrix_index(i, j)] = word_sample;
      end
    end

    return random_sample;

  endfunction

  // Compute the tensor randomness generation.
  function automatic tensor_buffer_t tensor_randomness_generation(
    input integer data_i_in,  // Extent along I for this call.
    input integer data_j_in,  // Extent along J for this call.
    input integer data_k_in,  // Extent along K for this call.
    input integer seed1_in,  // First generator seed.
    input integer seed2_in);
    // Working values for seed1.
    integer                         seed1;
    integer                         seed2;
    logic                           r;
    tensor_buffer_t                 random_sample;
    logic           [DATA_SIZE-1:0] word_sample;

    seed1 = seed1_in;
    seed2 = seed2_in;

    // randomness generation
    for (int i = 0; i < data_i_in; i++) begin
      for (int j = 0; j < data_j_in; j++) begin
        for (int k = 0; k < data_k_in; k++) begin
          for (int m = 0; m < DATA_SIZE; m++) begin
            {seed1, seed2, r} = uniform_sample(seed1, seed2);

            word_sample[m] = r;
          end
          random_sample[tensor_index(i, j, k)] = word_sample;
        end
      end
    end

    return random_sample;

  endfunction

endpackage
