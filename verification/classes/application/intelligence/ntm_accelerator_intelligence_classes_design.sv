// Bind the shared tasks/verilog/application/intelligence fixture to the classes virtual interface.
module ntm_accelerator_intelligence_classes_design (ntm_accelerator_if vif);
  ntm_accelerator_intelligence_design fixture (
    .clk(vif.clk), .rst_n(vif.rst_n), .start(vif.start), .op(vif.op),
    .a(vif.a), .b(vif.b), .ready(vif.ready), .result(vif.result), .flag(vif.flag)
  );
endmodule
