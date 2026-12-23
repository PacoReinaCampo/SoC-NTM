// Bind the shared tasks/verilog/application/architecture/axi4 fixture to the classes virtual interface.
module ntm_accelerator_mpsoc_axi4_classes_design (
  // Interface carrying the test signals.
  ntm_accelerator_if vif
);
  // Connect test vectors to the design fixture.
  ntm_accelerator_mpsoc_axi4_design u_fixture (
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
  // Observe transactions for protocol and result checks.
  ntm_accelerator_mpsoc_classes_monitor u_monitor (
    vif.clk,
    vif.rst_n,
    vif.start,
    vif.ready
  );
endmodule
