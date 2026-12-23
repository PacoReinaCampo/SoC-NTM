////////////////////////////////////////////////////////////////////////////////
// SEQUENCE: incr_read_byte_seq
////////////////////////////////////////////////////////////////////////////////

import peripheral_ahb4_pkg::*;

// Define the incr read byte seq verification component.
class incr_read_byte_seq extends ubus_base_sequence;

  function new(
  // Name used to register the object.
               string name = "incr_read_byte_seq");
    super.new(name);
  endfunction : new

  `uvm_object_utils(incr_read_byte_seq)

  // Local storage for read byte seq0.
  read_byte_seq read_byte_seq0;

  rand int unsigned count;  // Number of transactions in the sequence.
  constraint count_ct {(count < 20);}
  rand bit [HADDR_SIZE-1:0] start_address;  // Starting address for the sequence.
  rand int unsigned incr_transmit_del = 0;  // Delay before issuing the next incrementing transfer.
  constraint transmit_del_ct {(incr_transmit_del <= 10);}

  virtual task body();  // Issue the transactions in this sequence.
    `uvm_info(get_type_name(), $sformatf("%s starting with count = %0d", get_sequence_path(), count), UVM_MEDIUM);
    // Issue the requested number of consecutive transfers.
    repeat (count) begin : blk_increment_address
      `uvm_do_with(read_byte_seq0,
                   { read_byte_seq0.start_addr == start_address; read_byte_seq0.transmit_del == incr_transmit_del; })
      // Advance to the next byte address.
      start_address++;
    end : blk_increment_address
  endtask : body

endclass : incr_read_byte_seq

////////////////////////////////////////////////////////////////////////////////
// SEQUENCE: incr_write_byte_seq
////////////////////////////////////////////////////////////////////////////////

// Define the incr write byte seq verification component.
class incr_write_byte_seq extends ubus_base_sequence;

  function new(
  // Name used to register the object.
               string name = "incr_write_byte_seq");
    super.new(name);
  endfunction : new

  `uvm_object_utils(incr_write_byte_seq)

  // Local storage for write byte seq0.
  write_byte_seq write_byte_seq0;

  rand int unsigned count;  // Number of transactions in the sequence.
  constraint count_ct {(count < 20);}
  rand bit [HADDR_SIZE-1:0] start_address;  // Starting address for the sequence.
  rand int unsigned incr_transmit_del = 0;  // Delay before issuing the next incrementing transfer.
  constraint transmit_del_ct {(incr_transmit_del <= 10);}

  virtual task body();  // Issue the transactions in this sequence.
    `uvm_info(get_type_name(), $sformatf("%s starting with count = %0d", get_sequence_path(), count), UVM_MEDIUM);
    // Issue the requested number of consecutive transfers.
    repeat (count) begin : blk_increment_address
      `uvm_do_with(write_byte_seq0,
                   { write_byte_seq0.start_addr == start_address; write_byte_seq0.transmit_del == incr_transmit_del; })
      // Advance to the next byte address.
      start_address++;
    end : blk_increment_address
  endtask : body

endclass : incr_write_byte_seq

////////////////////////////////////////////////////////////////////////////////
// SEQUENCE: incr_read_write_read_seq
////////////////////////////////////////////////////////////////////////////////

// Define the incr read write read seq verification component.
class incr_read_write_read_seq extends ubus_base_sequence;

  function new(
  // Name used to register the object.
               string name = "incr_read_write_read_seq");
    super.new(name);
  endfunction : new

  `uvm_object_utils(incr_read_write_read_seq)

  // Working values for read0.
  incr_read_byte_seq  read0;
  incr_write_byte_seq write0;

  virtual task body();  // Issue the transactions in this sequence.
    `uvm_info(get_type_name(), $sformatf("%s starting sequence", get_sequence_path()), UVM_MEDIUM);
    `uvm_do(read0)
    `uvm_do(write0)
    `uvm_do(read0)
  endtask : body

endclass : incr_read_write_read_seq

////////////////////////////////////////////////////////////////////////////////
// SEQUENCE: r8_w8_r4_w4_seq
////////////////////////////////////////////////////////////////////////////////

// Define the r8 w8 r4 w4 seq verification component.
class r8_w8_r4_w4_seq extends ubus_base_sequence;

  function new(
  // Name used to register the object.
               string name = "r8_w8_r4_w4_seq");
    super.new(name);
  endfunction : new

  `uvm_object_utils(r8_w8_r4_w4_seq)

  // Working values for read word seq0.
  read_word_seq         read_word_seq0;
  read_double_word_seq  read_double_word_seq0;
  write_word_seq        write_word_seq0;
  write_double_word_seq write_double_word_seq0;

  rand bit [15:0] start_address;  // Starting address for the sequence.

  constraint start_address_ct {(start_address == 16'h4000);}

  virtual task body();  // Issue the transactions in this sequence.
    `uvm_info(get_type_name(), $sformatf("%s starting...", get_sequence_path()), UVM_MEDIUM);
    `uvm_do_with(read_double_word_seq0,
                 { read_double_word_seq0.start_addr == start_address; read_double_word_seq0.transmit_del == 2; })
    `uvm_do_with(write_double_word_seq0,
                 { write_double_word_seq0.start_addr == start_address; write_double_word_seq0.transmit_del == 4; })
    // Advance to the next eight-byte range.
    start_address = start_address + 8;
    `uvm_do_with(read_word_seq0, { read_word_seq0.start_addr == start_address; read_word_seq0.transmit_del == 6; })
    `uvm_do_with(write_word_seq0, { write_word_seq0.start_addr == start_address; write_word_seq0.transmit_del == 8; })
  endtask : body

endclass : r8_w8_r4_w4_seq

////////////////////////////////////////////////////////////////////////////////
// SEQUENCE: read_modify_write_seq
////////////////////////////////////////////////////////////////////////////////

// Define the read modify write seq verification component.
class read_modify_write_seq extends ubus_base_sequence;

  function new(
  // Name used to register the object.
               string name = "read_modify_write_seq");
    super.new(name);
  endfunction : new

  `uvm_object_utils(read_modify_write_seq)

  // Working values for read byte seq0.
  read_byte_seq  read_byte_seq0;
  write_byte_seq write_byte_seq0;

  rand bit [HADDR_SIZE-1:0] addr_check;  // Working values for address check.
  bit      [HDATA_SIZE-1:0] m_data0_check;

  virtual task body();  // Issue the transactions in this sequence.
    `uvm_info(get_type_name(), $sformatf("%s starting...", get_sequence_path()), UVM_MEDIUM);

    // READ A RANDOM LOCATION
    `uvm_do_with(read_byte_seq0, {read_byte_seq0.transmit_del == 0; })
    // Keep the address for the readback check.
    addr_check    = read_byte_seq0.rsp.addr;
    // Derive the expected byte from the previous read.
    m_data0_check = read_byte_seq0.rsp.data[0] + 1;

    // WRITE MODIFIED READ DATA
    `uvm_do_with(write_byte_seq0, { write_byte_seq0.start_addr == addr_check; write_byte_seq0.data0 == m_data0_check; })

    // READ MODIFIED WRITE DATA
    `uvm_do_with(read_byte_seq0, { read_byte_seq0.start_addr == addr_check; })
    a_readback :
    assert (m_data0_check == read_byte_seq0.rsp.data[0])
    else
      `uvm_error(get_type_name(), $sformatf(
                 "%s Read Modify Write Read error!\n\tADDR: %h, EXP: %h, ACT: %h",
                 get_sequence_path(),
                 addr_check,
                 m_data0_check,
                 read_byte_seq0.rsp.data[0]));
  endtask : body

endclass : read_modify_write_seq

////////////////////////////////////////////////////////////////////////////////
// SEQUENCE: loop_read_modify_write_seq
////////////////////////////////////////////////////////////////////////////////

// Define the loop read modify write seq verification component.
class loop_read_modify_write_seq extends ubus_base_sequence;

  // Number of iterations in this sequence.
  int itr;

  function new(
  // Name used to register the object.
               string name = "loop_read_modify_write_seq");
    super.new(name);
  endfunction : new

  `uvm_object_utils(loop_read_modify_write_seq)

  // Sequence that reads, modifies and writes a location.
  read_modify_write_seq rmw_seq;

  virtual task body();  // Issue the transactions in this sequence.
    void'(uvm_config_db#(int)::get(null, get_full_name(), "itr", itr));
    `uvm_info(get_type_name(), $sformatf("%s starting...itr = %0d", get_sequence_path(), itr), UVM_NONE);
    // Run the selected number of sequence iterations.
    for (int i = 0; i < itr; i++) begin
      `uvm_do(rmw_seq)
    end
  endtask : body

endclass : loop_read_modify_write_seq
