// Bind the shared tasks/verilog/application/architecture/axi4 fixture to the classes virtual interface.
module ntm_model_mpsoc_axi4_classes_design (ntm_model_if vif);
  ntm_model_mpsoc_axi4_design fixture (
    .clk(vif.clk), .rst_n(vif.rst_n), .start(vif.start), .op(vif.op),
    .a(vif.a), .b(vif.b), .ready(vif.ready), .result(vif.result), .flag(vif.flag)
  );
  ntm_model_mpsoc_classes_monitor monitor_i (vif.clk, vif.rst_n, vif.start, vif.ready);
endmodule
