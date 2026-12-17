`timescale 1ns/1ps

module ntm_accelerator_mpsoc_procedures_clock (input wire finished, output bit clk);
  initial begin
    clk = 0;
    while (!finished) begin
      #5 clk = ~clk;
      if ($time > 5000000) $fatal(1, "Architecture test timed out");
    end
  end
endmodule
