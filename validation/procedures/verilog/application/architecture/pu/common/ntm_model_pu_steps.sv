`timescale 1ns / 1ps

// Provide ordered register transactions for the pu tests.
package ntm_model_pu_steps_pkg;
  import ntm_model_vectors_pkg::*;
  // Reference value for arch count.
  localparam int ARCH_COUNT = 13;

  // Bits 63 and 62 enable an aggregate IRQ check and carry its expected value.
  function automatic vector_t arch_step(input int index,  // Select the requested sample.
                                        input bit bb);
    // Current test vector.
    vector_t v;
    v = '0;
    case (index)
      // Upper address bits must not alias bank zero.
      0:       v = {1'b1, 64'h0000000000000000, 64'h000000000000000b, 64'h0000000000000000, 1'b0};
      1:       v = {1'b1, 64'h0000000000000004, 64'h0000000000000003, 64'h0000000000000000, 1'b0};
      2:       v = {1'b1, 64'h0000000000000200, 64'h000000000000004d, 64'h0000000000000000, 1'b1};
      3:       v = {1'b0, 64'h0000000000000200, 64'h0000000000000000, 64'h0000000000000000, 1'b1};
      4:       v = {1'b0, 64'h0000000000000000, 64'h0000000000000000, 64'h000000000000000b, 1'b0};
      // SISD has one operand bank and one instruction stream.
      5:       v = {1'b1, 64'h0000000000000100, 64'h0000000000000016, 64'h0000000000000000, 1'b1};
      6:       v = {1'b0, 64'h0000000000000100, 64'h0000000000000000, 64'h0000000000000000, 1'b1};
      7:       v = {1'b0, 64'h0000000000000000, 64'h0000000000000000, 64'h000000000000000b, 1'b0};
      8:       v = {1'b1, 64'h0000000000000008, 64'h0000000000000003, 64'h0000000000000000, 1'b0};
      9:       v = {1'b0, 64'hc00000000000000c, 64'h0000000000000000, 64'h0000000000000001, 1'b0};
      10:      v = {1'b0, 64'h0000000000000010, 64'h0000000000000000, 64'h0000000000000008, 1'b0};
      11:      v = {1'b1, 64'h0000000000000008, 64'h0000000000000008, 64'h0000000000000000, 1'b0};
      12:      v = {1'b0, 64'h800000000000000c, 64'h0000000000000000, 64'h0000000000000000, 1'b0};
      default: $fatal(1, "Invalid architecture step %0d", index);
    endcase
    if (bb) begin
      v.b        = v.b & 64'hffff;
      v.expected = v.expected & 64'hffff;
      v.flag     = 0;
    end
    return v;
  endfunction
endpackage
