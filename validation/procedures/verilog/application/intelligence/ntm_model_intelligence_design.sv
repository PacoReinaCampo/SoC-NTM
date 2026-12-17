`timescale 1ns/1ps

package ntm_model_intelligence_data;
  import ntm_model_vectors::*;
  // XI = U * H. Both rows of U are [a, a] and H = [b, b]. Start with a zero hidden state.
  localparam int COUNT = 10;
  localparam int TOLERANCE = 0;

  function automatic vector_t get_vector(input int index);
    case (index)
      0: return {1'b0, 64'h3ff0000000000000, 64'h0000000000000000, 64'h0000000000000000, 1'b0};
      1: return {1'b0, 64'h3ff0000000000000, 64'h3ff0000000000000, 64'h4000000000000000, 1'b0};
      2: return {1'b0, 64'h3ff0000000000000, 64'h3fe0000000000000, 64'h3ff0000000000000, 1'b0};
      3: return {1'b0, 64'h3ff0000000000000, 64'hbff0000000000000, 64'hc000000000000000, 1'b0};
      4: return {1'b0, 64'h3ff0000000000000, 64'h4000000000000000, 64'h4010000000000000, 1'b0};
      5: return {1'b0, 64'h4000000000000000, 64'h3fe0000000000000, 64'h4000000000000000, 1'b0};
      6: return {1'b0, 64'h3fe0000000000000, 64'h4000000000000000, 64'h4000000000000000, 1'b0};
      7: return {1'b0, 64'hbff0000000000000, 64'h3ff0000000000000, 64'hc000000000000000, 1'b0};
      8: return {1'b0, 64'hc000000000000000, 64'hbfe0000000000000, 64'h4000000000000000, 1'b0};
      9: return {1'b0, 64'h3fd0000000000000, 64'h3fe0000000000000, 64'h3fd0000000000000, 1'b0};
      default: $fatal(1, "Invalid intelligence vector %0d", index);
    endcase
  endfunction
endpackage

module ntm_model_intelligence_design (
  input logic clk, rst_n, start, op,
  input logic [63:0] a, b,
  output logic ready,
  output logic [63:0] result,
  output logic flag
);
  wire valid, complete;
  wire [63:0] xi;
  logic seen;

  model_interface_vector dut (
    .CLK(clk), .RST(rst_n), .START(start), .READY(complete),
    .U_IN_S_ENABLE(1'b1), .U_IN_L_ENABLE(1'b1), .H_IN_ENABLE(1'b1),
    .U_OUT_S_ENABLE(), .U_OUT_L_ENABLE(), .H_OUT_ENABLE(), .XI_OUT_ENABLE(valid),
    .SIZE_S_IN(4'd2), .SIZE_L_IN(4'd2), .U_IN(a), .H_IN(b), .XI_OUT(xi)
  );

  assign flag = 1'b0;
  always @(posedge clk) begin
    ready <= 0;
    if (!rst_n || start) begin
      seen <= 0;
      result <= 0;
    end else if (valid) begin
      if (seen !== complete) $fatal(1, "Unexpected XI completion");
      if (seen && result !== xi)
        $fatal(1, "XI rows differ for U=%h H=%h: first=%h second=%h", a, b, result, xi);
      seen <= 1;
      result <= xi;
      ready <= complete;
    end else if (complete) $fatal(1, "Missing XI element");
  end
endmodule
