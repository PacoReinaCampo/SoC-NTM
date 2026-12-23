`timescale 1ns / 1ps
`include "uvm_macros.svh"

// Share uvm declarations across the design units.
package ntm_accelerator_uvm_pkg;
  import uvm_pkg::*;
  import ntm_accelerator_vectors_pkg::*;

  // Define the NTM item verification component.
  class ntm_item extends uvm_sequence_item;
    `uvm_object_utils(ntm_item)
    // Local storage for stimulus.
    vector_t stimulus;

    function new(
    // Name used to register the object.
                 string name = "ntm_item");
      super.new(name);
    endfunction
  endclass

  // Provide transactions to the sequencer for the selected test.
  class ntm_sequence extends uvm_sequence #(ntm_item);
    `uvm_object_utils(ntm_sequence)
    // Working values for vectors.
    vector_t vectors[$];
    int tolerance;

    function new(
    // Name used to register the object.
                 string name = "ntm_sequence");
      super.new(name);
    endfunction

    // Issue the transactions in this sequence.
    task body();
      // Sequence item used for this transfer.
      ntm_item item;
      foreach (vectors[i]) begin
        item = ntm_item::type_id::create("item");
        start_item(item);
        item.stimulus = vectors[i];
        finish_item(item);
      end
    endtask
  endclass

  // Translate transaction fields into interface activity.
  class ntm_driver extends uvm_driver #(ntm_item);
    `uvm_component_utils(ntm_driver)
    // Virtual interface for access to the design signals.
    virtual ntm_accelerator_if vif;

    function new(input string name,  // Instance name in the verification hierarchy.
                 input uvm_component parent);
      super.new(name, parent);
    endfunction

    // Perform the run phase operation.
    task run_phase(
    // UVM phase associated with this callback.
                   uvm_phase phase);
      // Sequence item used for this transfer.
      ntm_item item;
      forever begin
        seq_item_port.get_next_item(item);
        vif.present(item.stimulus);
        vif.retire();
        seq_item_port.item_done();
      end
    endtask
  endclass

  // Observe completions independently of the sequencer and driver.
  class ntm_monitor extends uvm_monitor;
    `uvm_component_utils(ntm_monitor)
    // Virtual interface for access to the design signals.
    virtual ntm_accelerator_if vif;
    uvm_analysis_port #(sample_t) samples;

    function new(input string name,  // Instance name in the verification hierarchy.
                 input uvm_component parent);
      super.new(name, parent);
      samples = new("samples", this);
    endfunction

    // Perform the run phase operation.
    task run_phase(
    // UVM phase associated with this callback.
                   uvm_phase phase);
      forever begin
        @(negedge vif.clk);
        if (vif.rst_n && vif.ready) samples.write(vif.sampled);
      end
    endtask
  endclass

  // Check sampled responses against the transaction expectations.
  class ntm_scoreboard extends uvm_scoreboard;
    `uvm_component_utils(ntm_scoreboard)
    // Working values for observed.
    uvm_analysis_imp #(sample_t, ntm_scoreboard) observed;
    vector_t expected[$];
    int tolerance;
    int checked = 0;

    function new(input string name,  // Instance name in the verification hierarchy.
                 input uvm_component parent);
      super.new(name, parent);
      observed = new("observed", this);
    endfunction

    // Consume the transaction delivered to the analysis port.
    function void write(
    // Interface value for actual.
                        sample_t actual);
      if (checked >= expected.size()) `uvm_fatal("NTM", "Unexpected completion")
      check_sample(checked, expected[checked], actual, tolerance);
      checked++;
    endfunction
  endclass

  // Configure the environment and initiate stimulus.
  class ntm_accelerator_test extends uvm_test;
    `uvm_component_utils(ntm_accelerator_test)
    // Working values for sequencer.
    uvm_sequencer #(ntm_item) sequencer;
    ntm_driver driver;
    ntm_monitor monitor;
    ntm_scoreboard scoreboard;
    ntm_sequence seq;

    function new(input string name,  // Instance name in the verification hierarchy.
                 input uvm_component parent);
      super.new(name, parent);
    endfunction

    function void build_phase(
    // UVM phase associated with this callback.
                              uvm_phase phase);
      super.build_phase(phase);
      sequencer  = new("sequencer", this);
      driver     = ntm_driver::type_id::create("driver", this);
      monitor    = ntm_monitor::type_id::create("monitor", this);
      scoreboard = ntm_scoreboard::type_id::create("scoreboard", this);
      if (!uvm_config_db#(virtual ntm_accelerator_if)::get(this, "", "vif", driver.vif))
        `uvm_fatal("NTM", "Missing virtual interface")
      if (!uvm_config_db#(ntm_sequence)::get(this, "", "seq", seq)) `uvm_fatal("NTM", "Missing sequence")
    endfunction

    function void connect_phase(uvm_phase phase);
      driver.seq_item_port.connect(sequencer.seq_item_export);
      monitor.vif          = driver.vif;
      scoreboard.expected  = seq.vectors;
      scoreboard.tolerance = seq.tolerance;
      monitor.samples.connect(scoreboard.observed);
    endfunction

    task run_phase(uvm_phase phase);
      phase.raise_objection(this);
      driver.vif.reset_dut();
      seq.start(sequencer);
      if (scoreboard.checked == 0 || scoreboard.checked != seq.vectors.size())
        `uvm_fatal("NTM", "Incomplete scoreboard")
      `uvm_info("NTM", $sformatf("PASS %0d vectors", scoreboard.checked), UVM_LOW)
      phase.drop_objection(this);
    endtask
  endclass
endpackage
