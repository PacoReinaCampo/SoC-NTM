`timescale 1ns/1ps

// Shared request and scoreboard for the tasks, classes and UVM suites.
package ntm_accelerator_vectors;
  typedef struct packed {
    logic op;
    logic [63:0] a, b, expected;
    logic flag;
  } vector_t;

  typedef struct packed {
    logic [63:0] result;
    logic flag;
  } sample_t;

  function automatic void check_sample(input int index, input vector_t v,
                                       input sample_t s, input int tolerance);
    logic [63:0] delta;
    delta = (s.result >= v.expected) ? s.result - v.expected : v.expected - s.result;
    if ($isunknown(s) || s.flag !== v.flag || delta > tolerance)
      $fatal(1, "%m vector %0d got %h/%b, expected %h/%b", index, s.result, s.flag, v.expected, v.flag);
  endfunction
endpackage

interface ntm_accelerator_if (input logic clk);
  import ntm_accelerator_vectors::*;
  logic rst_n = 0, start = 0, op = 0;
  logic [63:0] a = 0, b = 0;
  wire ready, flag;
  wire [63:0] result;
  wire sample_t sampled = {result, flag};

  task automatic reset_dut();
    repeat (3) @(negedge clk);
    if (ready !== 0) $fatal(1, "%m READY during reset");
    rst_n = 1;
    @(negedge clk);
  endtask

  task automatic present(input vector_t v);
    if (ready !== 0) $fatal(1, "%m Unexpected READY before START");
    op = v.op;
    a = v.a;
    b = v.b;
    start = 1;
    @(negedge clk);
    start = 0;
    // Bound the multi-step LSTM test, including content addressing and sharpening.
    for (int cycle = 0; cycle < 131072 && ready === 0; cycle++)
      @(negedge clk);
    if ($isunknown(ready)) $fatal(1, "%m Unknown READY");
    if (ready !== 1) $fatal(1, "%m timeout for op=%b a=%h b=%h", op, a, b);
  endtask

  function automatic sample_t snapshot();
    return sampled;
  endfunction

  task automatic retire();
    repeat (4) begin
      @(negedge clk);
      if (ready !== 0) $fatal(1, "%m Unexpected or extended READY");
    end
  endtask
endinterface
