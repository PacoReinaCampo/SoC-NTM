`timescale 1ns/1ps

// One bus request must retire exactly once before the next request.
module ntm_accelerator_mpsoc_classes_monitor (input wire clk, rst_n, start, ready);
  bit pending;
  always @(posedge clk) begin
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
