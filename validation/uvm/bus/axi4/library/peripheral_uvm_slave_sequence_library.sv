////////////////////////////////////////////////////////////////////////////////
// SEQUENCE: simple_response_seq
////////////////////////////////////////////////////////////////////////////////

// Define the simple response seq verification component.
class simple_response_seq extends uvm_sequence #(peripheral_uvm_transfer);
  // Local storage for p sequencer.
  peripheral_uvm_slave_sequencer p_sequencer;

  function new(
  // Name used to register the object.
               string name = "simple_response_seq");
    super.new(name);
  endfunction

  // `uvm_sequence_utils(simple_response_seq, peripheral_uvm_slave_sequencer)

  `uvm_object_utils(simple_response_seq)

  // Local storage for util transfer.
  peripheral_uvm_transfer util_transfer;

  virtual task body();  // Issue the transactions in this sequence.
    $cast(p_sequencer, m_sequencer);

    `uvm_info(get_type_name(), $sformatf("%s starting...", get_sequence_path()), UVM_MEDIUM);
    // Service successive sequence requests until the run ends.
    forever begin
      p_sequencer.addr_ph_port.peek(util_transfer);

      // Need to raise/drop objection before each item because we don't want
      // to be stopped in the middle of a transfer.
      uvm_test_done.raise_objection(this);
      `uvm_do_with(
        req, { req.read_write == util_transfer.read_write; req.size == util_transfer.size;  req.error_pos == 1000; })
      // Allow the run to end after the transfer.
      uvm_test_done.drop_objection(this);
    end
  endtask : body

endclass : simple_response_seq

////////////////////////////////////////////////////////////////////////////////
// SEQUENCE: slave_memory_seq
////////////////////////////////////////////////////////////////////////////////

// Define the slave memory seq verification component.
class slave_memory_seq extends uvm_sequence #(peripheral_uvm_transfer);

  function new(
  // Name used to register the object.
               string name = "slave_memory_seq");
    super.new(name);
  endfunction

  // `uvm_sequence_utils(slave_memory_seq, peripheral_uvm_slave_sequencer)

  `uvm_object_utils(slave_memory_seq)
  `uvm_declare_p_sequencer(peripheral_uvm_slave_sequencer)

  // Local storage for util transfer.
  peripheral_uvm_transfer util_transfer;

  // Local storage for m memory.
  int unsigned m_mem[int unsigned];

  virtual task pre_do(  // Prepare the response before the sequence item is issued.
    // Interface value for is item.
    bit is_item);
    // Update the properties that are relevant to both read and write
    req.size           = util_transfer.size;
    req.addr           = util_transfer.addr;
    req.read_write     = util_transfer.read_write;
    req.error_pos      = 1000;
    req.transmit_delay = 0;
    req.data           = new[util_transfer.size];
    req.wait_state     = new[util_transfer.size];
    for (int unsigned i = 0; i < util_transfer.size; i++) begin
      req.wait_state[i] = 2;
      // For reads, populate req with the random "readback" data of the size
      // requested in util_transfer
      if (req.read_write == READ) begin : blk_read_memory
        if (!m_mem.exists(util_transfer.addr + i)) begin
          m_mem[util_transfer.addr+i] = $urandom;
        end
        req.data[i] = m_mem[util_transfer.addr+i];
      end
    end
  endtask

  // Update the reference memory after the sequence item completes.
  function void post_do(
  // Interface value for this item.
                        uvm_sequence_item this_item);
    // For writes, update the m_mem associative array
    if (util_transfer.read_write == WRITE) begin : blk_write_memory
      for (int unsigned i = 0; i < req.size; i++) begin : blk_write_bytes
        m_mem[req.addr+i] = req.data[i];
      end : blk_write_bytes
    end
  endfunction

  virtual task body();  // Issue the transactions in this sequence.
    `uvm_info(get_type_name(), $sformatf("%s starting...", get_sequence_path()), UVM_MEDIUM);

    // Create a request using the sequencer factory context.
    $cast(req, create_item(peripheral_uvm_transfer::get_type(), p_sequencer, "req"));

    // Service successive sequence requests until the run ends.
    forever begin
      p_sequencer.addr_ph_port.peek(util_transfer);

      // Need to raise/drop objection before each item because we don't want
      // to be stopped in the middle of a transfer.
      starting_phase.raise_objection(this);

      // Wait for sequencer arbitration before preparing the request.
      start_item(req);
      // Submit the prepared request to the sequencer.
      finish_item(req);

      // Release the phase objection for this transaction.
      starting_phase.drop_objection(this);
    end
  endtask : body

endclass : slave_memory_seq
