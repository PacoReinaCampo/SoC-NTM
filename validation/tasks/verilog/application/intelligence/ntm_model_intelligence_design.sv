`timescale 1ns / 1ps

// Define the expected responses and stimulus for the intelligence tests.
package ntm_model_intelligence_data_pkg;
  import ntm_model_vectors_pkg::*;
  // XI = U * H. Both rows of U are [a, a] and H = [b, b]. Start with a zero hidden state.
  localparam int COUNT = 10;
  localparam int TOLERANCE = 0;

  // Return the stimulus and expected response for the given index.
  function automatic vector_t get_vector(
  // Index of the current sample.
                                         input int index);
    case (index)
      0:       return {1'b0, 64'h3ff0000000000000, 64'h0000000000000000, 64'h0000000000000000, 1'b0};
      1:       return {1'b0, 64'h3ff0000000000000, 64'h3ff0000000000000, 64'h4000000000000000, 1'b0};
      2:       return {1'b0, 64'h3ff0000000000000, 64'h3fe0000000000000, 64'h3ff0000000000000, 1'b0};
      3:       return {1'b0, 64'h3ff0000000000000, 64'hbff0000000000000, 64'hc000000000000000, 1'b0};
      4:       return {1'b0, 64'h3ff0000000000000, 64'h4000000000000000, 64'h4010000000000000, 1'b0};
      5:       return {1'b0, 64'h4000000000000000, 64'h3fe0000000000000, 64'h4000000000000000, 1'b0};
      6:       return {1'b0, 64'h3fe0000000000000, 64'h4000000000000000, 64'h4000000000000000, 1'b0};
      7:       return {1'b0, 64'hbff0000000000000, 64'h3ff0000000000000, 64'hc000000000000000, 1'b0};
      8:       return {1'b0, 64'hc000000000000000, 64'hbfe0000000000000, 64'h4000000000000000, 1'b0};
      9:       return {1'b0, 64'h3fd0000000000000, 64'h3fe0000000000000, 64'h3fd0000000000000, 1'b0};
      default: $fatal(1, "Invalid intelligence vector %0d", index);
    endcase
  endfunction
endpackage

// Bind the intelligence stimulus and response signals to the design under test.
module ntm_model_intelligence_design (
  // Clock, reset and transfer signals for the NTM model intelligence design.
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
  // Working values for valid.
  wire         valid;
  wire         complete;
  wire  [63:0] xi;
  // Local storage for seen.
  logic        seen;

  // Connect the design under test to the verification signals.
  model_interface_vector u_dut (
    .clk           (clk),
    .rst           (rst_n),
    .start         (start),
    .ready         (complete),
    .u_in_s_enable (1'b1),
    .u_in_l_enable (1'b1),
    .h_in_enable   (1'b1),
    .u_out_s_enable(),
    .u_out_l_enable(),
    .h_out_enable  (),
    .xi_out_enable (valid),
    .size_s_in     (4'd2),
    .size_l_in     (4'd2),
    .u_in          (a),
    .h_in          (b),
    .xi_out        (xi)
  );

  assign flag = 1'b0;
  // Check the observed transfer against the expected result.
  always @(posedge clk) begin : p_check_transfer
    ready <= 0;
    if (!rst_n || start) begin
      seen   <= 0;
      result <= 0;
    end else if (valid) begin
      if (seen !== complete) $fatal(1, "Unexpected XI completion");
      if (seen && result !== xi) $fatal(1, "XI rows differ for U=%h H=%h: first=%h second=%h", a, b, result, xi);
      seen   <= 1;
      result <= xi;
      ready  <= complete;
    end else if (complete) $fatal(1, "Missing XI element");
  end
endmodule
