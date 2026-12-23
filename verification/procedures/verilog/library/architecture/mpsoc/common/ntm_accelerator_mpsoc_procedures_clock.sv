`timescale 1ns / 1ps

// Generate the clock and reset for the mpsoc procedures test.
module ntm_accelerator_mpsoc_procedures_clock (
  // Report when the selected operation has completed.
  input  wire finished,
  output bit  clk
);
  // Toggle the clock for the simulation.
  initial begin : p_clock
    clk = 0;
    while (!finished) begin
      #5 clk = ~clk;
      if ($time > 5000000) $fatal(1, "Architecture test timed out");
    end
  end
endmodule
