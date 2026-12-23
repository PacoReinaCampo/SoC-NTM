`timescale 1ns / 1ps

// Define the expected responses and stimulus for the algebra tests.
package ntm_accelerator_algebra_data_pkg;
  import ntm_accelerator_vectors_pkg::*;
  // Row-major 2 x 2 matrices, most significant 16-bit element first.
  localparam int COUNT = 8;
  localparam int TOLERANCE = 0;

  // Return the stimulus and expected response for the given index.
  function automatic vector_t get_vector(
  // Index of the current sample.
                                         input int index);
    case (index)
      0:       return {1'b0, 64'h0001000200030004, 64'h0000000000000000, 64'h0001000300020004, 1'b0};
      1:       return {1'b0, 64'hdeadbeef12345678, 64'h0000000000000000, 64'hdead1234beef5678, 1'b0};
      2:       return {1'b0, 64'hffff0000aaaa5555, 64'h0000000000000000, 64'hffffaaaa00005555, 1'b0};
      3:       return {1'b0, 64'h0000000000000000, 64'h0000000000000000, 64'h0000000000000000, 1'b0};
      4:       return {1'b0, 64'h0001000000000001, 64'h0000000000000000, 64'h0001000000000001, 1'b0};
      5:       return {1'b0, 64'h0000000080000000, 64'h0000000000000000, 64'h0000800000000000, 1'b0};
      6:       return {1'b0, 64'h0000800000000000, 64'h0000000000000000, 64'h0000000080000000, 1'b0};
      7:       return {1'b0, 64'h7fff8000ffff0000, 64'h0000000000000000, 64'h7fffffff80000000, 1'b0};
      default: $fatal(1, "Invalid algebra vector %0d", index);
    endcase
  endfunction
endpackage

// Bind the algebra stimulus and response signals to the design under test.
module ntm_accelerator_algebra_design (
  // Clock, reset and transfer signals for the NTM accelerator algebra design.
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
  // Working values for request i.
  wire           request_i;
  wire           request_j;
  wire           valid_i;
  wire           valid_j;
  wire           complete;
  wire    [63:0] data_out;
  // Input data for the current operation.
  logic   [63:0] data_in;
  integer        sent;
  integer        received;

  // Connect the design under test to the verification signals.
  accelerator_matrix_transpose u_dut (
    .clk              (clk),
    .rst              (rst_n),
    .start            (start),
    .ready            (complete),
    .data_in_i_enable (request_i),
    .data_in_j_enable (request_j),
    .data_i_enable    (request_i),
    .data_j_enable    (request_j),
    .data_out_i_enable(valid_i),
    .data_out_j_enable(valid_j),
    .size_i_in        (4'd2),
    .size_j_in        (4'd2),
    .data_in          (data_in),
    .data_out         (data_out)
  );

  assign flag = 1'b0;
  // Decode the selected operation and drive the corresponding outputs.
  always_comb begin : p_decode
    data_in = (a >> (48 - 16 * (sent % 4))) & 64'hffff;
  end

  // Check the observed transfer against the expected result.
  always @(posedge clk) begin : p_check_transfer
    ready <= 0;
    if (!rst_n || start) begin
      sent     <= 0;
      received <= 0;
      result   <= 0;
    end else begin
      if (request_j) sent <= sent + 1;
      if (valid_j) begin
        if (data_out[63:16] !== 0 || valid_i !== (received % 2 == 1))
          $fatal(1, "Invalid transpose element or row boundary");
        result   <= {result[47:0], data_out[15:0]};
        received <= received + 1;
      end
      if (complete) begin
        if (!valid_j || received != 3 || sent != 4) $fatal(1, "Invalid transpose length");
        ready <= 1;
      end
    end
  end
endmodule
