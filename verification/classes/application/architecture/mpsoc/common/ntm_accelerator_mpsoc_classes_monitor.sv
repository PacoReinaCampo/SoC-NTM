`timescale 1ns / 1ps

// One bus request must retire exactly once before the next request.
module ntm_accelerator_mpsoc_classes_monitor (
  // Clock, reset and transfer signals for the NTM accelerator MPSoC classes monitor.
  input wire clk,
  input wire rst_n,
  input wire start,
  input wire ready
);
  // Local storage for pending.
  bit pending;
  // Check the observed transfer against the expected result.
  always @(posedge clk) begin : p_check_transfer
    if (!rst_n) pending <= 0;
    else if (start) begin
      if (pending) $fatal(1, "Overlapping bus request");
      pending <= 1;
    end else if (ready) begin
      if (!pending) $fatal(1, "Unexpected bus response");
      pending <= 0;
    end
  end
endmodule
