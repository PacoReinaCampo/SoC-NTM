////////////////////////////////////////////////////////////////////////////////
// CLASS: peripheral_uvm_master_sequencer
////////////////////////////////////////////////////////////////////////////////

// Arbitrate requests between sequences and the driver.
class peripheral_uvm_master_sequencer extends uvm_sequencer #(peripheral_uvm_transfer);

  `uvm_component_utils(peripheral_uvm_master_sequencer)

  function new(input string name,  // Instance name in the verification hierarchy.
               input uvm_component parent);
    super.new(name, parent);
  endfunction : new

endclass : peripheral_uvm_master_sequencer
