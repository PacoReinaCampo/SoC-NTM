// Bind the shared tasks/verilog/application/intelligence fixture to the classes virtual interface.
module ntm_model_intelligence_classes_design (
  // Interface carrying the test signals.
  ntm_model_if vif
);
  // Connect test vectors to the design fixture.
  ntm_model_intelligence_design u_fixture (
    .clk   (vif.clk),
    .rst_n (vif.rst_n),
    .start (vif.start),
    .op    (vif.op),
    .a     (vif.a),
    .b     (vif.b),
    .ready (vif.ready),
    .result(vif.result),
    .flag  (vif.flag)
  );
endmodule
