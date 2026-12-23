`timescale 1ns / 1ps

// Define the expected responses and stimulus for the math tests.
package ntm_accelerator_math_data_pkg;
  import ntm_accelerator_vectors_pkg::*;
  // RTL series for cosh(x), sum of x^(2k)/(2k)! for k = 0..4. Allow two ULPs for rounding.
  localparam int COUNT = 10;
  localparam int TOLERANCE = 2;

  // Return the stimulus and expected response for the given index.
  function automatic vector_t get_vector(
  // Index of the current sample.
                                         input int index);
    case (index)
      0:       return {1'b0, 64'h0000000000000000, 64'h0000000000000000, 64'h3ff0000000000000, 1'b0};
      1:       return {1'b0, 64'h3ff0000000000000, 64'h0000000000000000, 64'h3ff8b07507507508, 1'b0};
      2:       return {1'b0, 64'h3fe0000000000000, 64'h0000000000000000, 64'h3ff20ac186186186, 1'b0};
      3:       return {1'b0, 64'hbff0000000000000, 64'h0000000000000000, 64'h3ff8b07507507508, 1'b0};
      4:       return {1'b0, 64'h4000000000000000, 64'h0000000000000000, 64'h400e186186186186, 1'b0};
      5:       return {1'b0, 64'hc000000000000000, 64'h0000000000000000, 64'h400e186186186186, 1'b0};
      6:       return {1'b0, 64'h3fd0000000000000, 64'h0000000000000000, 64'h3ff080ab05ca5ca6, 1'b0};
      7:       return {1'b0, 64'hbfd0000000000000, 64'h0000000000000000, 64'h3ff080ab05ca5ca6, 1'b0};
      8:       return {1'b0, 64'h3ff8000000000000, 64'h0000000000000000, 64'h4002d1b3a83a83a8, 1'b0};
      9:       return {1'b0, 64'hbff8000000000000, 64'h0000000000000000, 64'h4002d1b3a83a83a8, 1'b0};
      default: $fatal(1, "Invalid math vector %0d", index);
    endcase
  endfunction
endpackage

// Bind the math stimulus and response signals to the design under test.
module ntm_accelerator_math_design (
  // Clock, reset and transfer signals for the NTM accelerator math design.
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
  assign flag = 1'b0;

  // Connect the design under test to the verification signals.
  accelerator_scalar_cosh_function u_dut (
    .clk     (clk),
    .rst     (rst_n),
    .start   (start),
    .ready   (ready),
    .data_in (a),
    .data_out(result)
  );
endmodule
