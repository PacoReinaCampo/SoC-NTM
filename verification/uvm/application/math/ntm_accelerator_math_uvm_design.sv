// Bind the shared tasks/verilog/application/math fixture to the uvm virtual interface.
module ntm_accelerator_math_uvm_design (ntm_accelerator_if vif);
  ntm_accelerator_math_design fixture (
    .clk(vif.clk), .rst_n(vif.rst_n), .start(vif.start), .op(vif.op),
    .a(vif.a), .b(vif.b), .ready(vif.ready), .result(vif.result), .flag(vif.flag)
  );
endmodule
