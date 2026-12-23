`timescale 1ns / 1ps

// Shared request and scoreboard for the tasks, classes and UVM suites.
package ntm_accelerator_vectors_pkg;
  // Pair each stimulus with its expected response.
  typedef struct packed {
    // Operation selector and operand words.
    logic op;
    logic [63:0] a;
    logic [63:0] b;
    logic [63:0] expected;
    logic flag;
  } vector_t;

  // Observed result and status flag.
  typedef struct packed {
    // Output word and associated status.
    logic [63:0] result;
    logic flag;
  } sample_t;

  function automatic void check_sample(input int index,  // Select the requested sample.
                                       input vector_t v,  // Stimulus paired with its expected result.
                                       input sample_t s,  // Response sampled from the DUT.
                                       input int tolerance);
    // Local storage for delta.
    logic [63:0] delta;
    delta = (s.result >= v.expected) ? s.result - v.expected : v.expected - s.result;
    if ($isunknown(s) || s.flag !== v.flag || delta > tolerance)
      $fatal(1, "%m vector %0d got %h/%b, expected %h/%b", index, s.result, s.flag, v.expected, v.flag);
  endfunction
endpackage

// Bundle if signals for the connected modules.
interface ntm_accelerator_if (
  // Clock for the NTM accelerator if.
  input logic clk
);
  import ntm_accelerator_vectors_pkg::*;
  // Clock, reset and transfer signals for the NTM accelerator if.
  logic                rst_n = 0;
  logic                start = 0;
  logic                op = 0;
  logic         [63:0] a = 0;
  logic         [63:0] b = 0;
  // Indicate completion of the current operation.
  wire                 ready;
  wire                 flag;
  wire          [63:0] result;
  wire sample_t        sampled = {result, flag};

  // Perform the reset design under test operation.
  task automatic reset_dut();
    repeat (3) @(negedge clk);
    if (ready !== 0) $fatal(1, "%m READY during reset");
    rst_n = 1;
    @(negedge clk);
  endtask

  // Perform the present operation.
  task automatic present(
  // Interface value for v.
                         input vector_t v);
    if (ready !== 0) $fatal(1, "%m Unexpected READY before START");
    op    = v.op;
    a     = v.a;
    b     = v.b;
    start = 1;
    @(negedge clk);
    start = 0;
    // Bound the multi-step LSTM test, including content addressing and sharpening.
    for (int cycle = 0; cycle < 131072 && ready === 0; cycle++) @(negedge clk);
    if ($isunknown(ready)) $fatal(1, "%m Unknown READY");
    if (ready !== 1) $fatal(1, "%m timeout for op=%b a=%h b=%h", op, a, b);
  endtask

  // Compute the snapshot.
  function automatic sample_t snapshot();
    return sampled;
  endfunction

  // Finish the current transaction before issuing the next request.
  task automatic retire();
    repeat (4) begin
      @(negedge clk);
      if (ready !== 0) $fatal(1, "%m Unexpected or extended READY");
    end
  endtask
endinterface
