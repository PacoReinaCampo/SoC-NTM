`timescale 1ns/1ps

package ntm_accelerator_algebra_data;
  import ntm_accelerator_vectors::*;
  // Row-major 2 x 2 matrices, most significant 16-bit element first.
  localparam int COUNT = 8;
  localparam int TOLERANCE = 0;

  function automatic vector_t get_vector(input int index);
    case (index)
      0: return {1'b0, 64'h0001000200030004, 64'h0000000000000000, 64'h0001000300020004, 1'b0};
      1: return {1'b0, 64'hdeadbeef12345678, 64'h0000000000000000, 64'hdead1234beef5678, 1'b0};
      2: return {1'b0, 64'hffff0000aaaa5555, 64'h0000000000000000, 64'hffffaaaa00005555, 1'b0};
      3: return {1'b0, 64'h0000000000000000, 64'h0000000000000000, 64'h0000000000000000, 1'b0};
      4: return {1'b0, 64'h0001000000000001, 64'h0000000000000000, 64'h0001000000000001, 1'b0};
      5: return {1'b0, 64'h0000000080000000, 64'h0000000000000000, 64'h0000800000000000, 1'b0};
      6: return {1'b0, 64'h0000800000000000, 64'h0000000000000000, 64'h0000000080000000, 1'b0};
      7: return {1'b0, 64'h7fff8000ffff0000, 64'h0000000000000000, 64'h7fffffff80000000, 1'b0};
      default: $fatal(1, "Invalid algebra vector %0d", index);
    endcase
  endfunction
endpackage

module ntm_accelerator_algebra_design (
  input logic clk, rst_n, start, op,
  input logic [63:0] a, b,
  output logic ready,
  output logic [63:0] result,
  output logic flag
);
  wire request_i, request_j, valid_i, valid_j, complete;
  wire [63:0] data_out;
  logic [63:0] data_in;
  integer sent, received;

  accelerator_matrix_transpose dut (
    .CLK(clk), .RST(rst_n), .START(start), .READY(complete),
    .DATA_IN_I_ENABLE(request_i), .DATA_IN_J_ENABLE(request_j),
    .DATA_I_ENABLE(request_i), .DATA_J_ENABLE(request_j),
    .DATA_OUT_I_ENABLE(valid_i), .DATA_OUT_J_ENABLE(valid_j),
    .SIZE_I_IN(4'd2), .SIZE_J_IN(4'd2), .DATA_IN(data_in), .DATA_OUT(data_out)
  );

  assign flag = 1'b0;
  always_comb data_in = (a >> (48 - 16 * (sent % 4))) & 64'hffff;

  always @(posedge clk) begin
    ready <= 0;
    if (!rst_n || start) begin
      sent <= 0;
      received <= 0;
      result <= 0;
    end else begin
      if (request_j) sent <= sent + 1;
      if (valid_j) begin
        if (data_out[63:16] !== 0 || valid_i !== (received % 2 == 1))
          $fatal(1, "Invalid transpose element or row boundary");
        result <= {result[47:0], data_out[15:0]};
        received <= received + 1;
      end
      if (complete) begin
        if (!valid_j || received != 3 || sent != 4) $fatal(1, "Invalid transpose length");
        ready <= 1;
      end
    end
  end
endmodule
