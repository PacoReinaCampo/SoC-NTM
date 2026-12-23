`timescale 1ns / 1ps

// Define the expected responses and stimulus for the arithmetic tests.
package ntm_accelerator_arithmetic_data_pkg;
  import ntm_accelerator_vectors_pkg::*;
  // Unsigned carry / borrow, including wraparound at 64 bits.
  localparam int COUNT = 11;
  localparam int TOLERANCE = 0;

  // Return the stimulus and expected response for the given index.
  function automatic vector_t get_vector(
  // Index of the current sample.
                                         input int index);
    case (index)
      0:       return {1'b0, 64'h0000000000000000, 64'h0000000000000000, 64'h0000000000000000, 1'b0};
      1:       return {1'b0, 64'h0000000000000013, 64'h0000000000000017, 64'h000000000000002a, 1'b0};
      2:       return {1'b1, 64'h0000000000000017, 64'h0000000000000013, 64'h0000000000000004, 1'b0};
      3:       return {1'b1, 64'h0000000000000000, 64'h0000000000000001, 64'hffffffffffffffff, 1'b1};
      4:       return {1'b0, 64'hffffffffffffffff, 64'h0000000000000001, 64'h0000000000000000, 1'b1};
      5:       return {1'b0, 64'h7fffffffffffffff, 64'h0000000000000001, 64'h8000000000000000, 1'b0};
      6:       return {1'b1, 64'hffffffffffffffff, 64'hffffffffffffffff, 64'h0000000000000000, 1'b0};
      7:       return {1'b0, 64'hffffffffffffffff, 64'hffffffffffffffff, 64'hfffffffffffffffe, 1'b1};
      8:       return {1'b1, 64'h8000000000000000, 64'h0000000000000001, 64'h7fffffffffffffff, 1'b0};
      9:       return {1'b1, 64'h0000000000000000, 64'hffffffffffffffff, 64'h0000000000000001, 1'b1};
      10:      return {1'b0, 64'haaaaaaaaaaaaaaaa, 64'h5555555555555555, 64'hffffffffffffffff, 1'b0};
      default: $fatal(1, "Invalid arithmetic vector %0d", index);
    endcase
  endfunction
endpackage

// Bind the arithmetic stimulus and response signals to the design under test.
module ntm_accelerator_arithmetic_design (
  // Clock, reset and transfer signals for the NTM accelerator arithmetic design.
  input  logic        clk,
  input  logic        rst_n,
  input  logic        start,
  input  logic        op,
  input  logic [63:0] a,
  input  logic [63:0] b,
  output logic        ready,
  output logic [63:0] result,
  output logic        flag
);
  // Connect the design under test to the verification signals.
  accelerator_scalar_integer_adder u_dut (
    .clk         (clk),
    .rst         (rst_n),
    .start       (start),
    .ready       (ready),
    .operation   (op),
    .data_a_in   (a),
    .data_b_in   (b),
    .data_out    (result),
    .overflow_out(flag)
  );
endmodule
