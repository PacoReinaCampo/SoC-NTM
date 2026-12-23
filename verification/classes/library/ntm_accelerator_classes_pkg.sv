// Share classes declarations across the design units.
package ntm_accelerator_classes_pkg;
  import ntm_accelerator_vectors_pkg::*;

  // Translate transaction fields into interface activity.
  class ntm_driver;
    // Virtual interface for access to the design signals.
    virtual ntm_accelerator_if vif;

    function new(
    // Virtual interface for access to the design signals.
                 virtual ntm_accelerator_if vif);
      this.vif = vif;
    endfunction

    // Perform the drive operation.
    task drive(
    // Interface value for v.
               vector_t v);
      vif.present(v);
    endtask
  endclass

  // Sample interface activity for downstream checking.
  class ntm_monitor;
    // Virtual interface for access to the design signals.
    virtual ntm_accelerator_if vif;

    function new(
    // Virtual interface for access to the design signals.
                 virtual ntm_accelerator_if vif);
      this.vif = vif;
    endfunction

    // Compute the observe.
    function sample_t observe(
    // Interface value for v.
                              vector_t v);
      if (vif.ready !== 1 || vif.start !== 0) $fatal(1, "Sample outside completion");
      if ({vif.op, vif.a, vif.b} !== {v.op, v.a, v.b}) $fatal(1, "Request changed before completion");
      return vif.sampled;
    endfunction
  endclass

  // Check sampled responses against the transaction expectations.
  class ntm_scoreboard;
    // Local storage for checked.
    int checked = 0;

    function void compare(input vector_t v,  // Stimulus paired with its expected result.
                          input sample_t actual,  // Observed response for this sample.
                          input int tolerance);
      // Compare the response with the indexed reference sample.
      check_sample(checked, v, actual, tolerance);
      checked++;
    endfunction
  endclass
endpackage
