`timescale 1ns / 1ps

// Shared register transactions for the six model_pu bus interfaces.
package ntm_model_registers_pkg;
  import ntm_model_vectors_pkg::*;

  // Each test streams a constant sample per channel. Sizes are packed R,L,W,N,Y,X.
  function automatic logic [23:0] dimensions(
  // Test index and associated input selection.
                                             input int test_id);
    case (test_id)
      0:       return 24'h111111;
      1:       return 24'h222222;
      2:       return 24'h121213;
      default: return 24'h114411;
    endcase
  endfunction

  function automatic logic [63:0] sample_data(input int test_id,  // Select the configured transaction sequence.
                                              input int channel);
    case (test_id)
      0: if (channel == 3 || channel == 7) return 64'h3ff0000000000000;  // V, P
      2:
      case (channel)
        0: return 64'h3fe0000000000000;  // W = 0.5
        5: return 64'hbff8000000000000;  // B = -1.5
        6: return 64'h3ff0000000000000;  // X = 1
        8: return 64'h4000000000000000;  // Q = 2
      endcase
      default: if (channel == 8) return 64'h3ff0000000000000;
    endcase
    return 0;
  endfunction

  // Independent channel lengths for W, K, U, V, D, B, X, P and Q.
  function automatic logic [8:0] pending_mask(input int test_id,  // Select the configured transaction sequence.
                                              input int step);
    // Configured dimensions for the test data.
    int          x;
    int          y;
    int          n;
    int          w;
    int          l;
    int          r;
    logic [23:0] sizes;
    sizes = dimensions(test_id);
    x     = sizes[3:0];
    y     = sizes[7:4];
    n     = sizes[11:8];
    w     = sizes[15:12];
    l     = sizes[19:16];
    r     = sizes[23:20];
    return {
      step < y * l,
      step < r * y * w,
      step < x,
      step < l,
      step < r * l * (n + w + 3),
      step < l * 2 * w,
      step < l * l,
      step < r * l * w,
      step < x * l
    };
  endfunction

  // Split each data word into two halfword accesses on the 16-bit BackBone.
  function automatic vector_t access_word(input bit wr,  // Select write or read access.
                                          input int addr,  // Address of the selected register.
                                          input logic [31:0] data,  // Payload for the current transfer.
                                          input bit bb,  // Use BackBone word addressing.
                                          input bit upper);
    // Current test vector.
    vector_t v;
    v    = '0;
    v.op = wr;
    v.a  = addr + (upper ? 2 : 0);
    if (bb) data = upper ? data[31:16] : data[15:0];
    if (wr) v.b = data;
    else v.expected = data;
    return v;
  endfunction

  // The longest channel in each of the four configurations.
  function automatic int steps(
  // Test index and associated input selection.
                               input int test_id);
    case (test_id)
      0:       return 5;
      1:       return 28;
      2:       return 12;
      default: return 11;
    endcase
  endfunction

  // Compute the inference count.
  function automatic int inference_count(
  // Select the BackBone register layout.
                                         input bit bb);
    // Local storage for width.
    int width;
    width = bb ? 2 : 1;
    // Two rejected starts, four runs, and one read/push pair per stream step.
    return 2 * (width + 2) + 4 * (21 * width + 5) + 2 * (steps(0) + steps(1) + steps(2) + steps(3));
  endfunction

  function automatic vector_t inference_vector(input int index,  // Select the requested sample.
                                               input bit bb);
    // Working values for width.
    int             width;
    int             channel;
    int             offset;
    logic    [63:0] data;
    logic    [ 8:0] mask;
    vector_t        v;
    width = bb ? 2 : 1;
    for (int invalid = 0; invalid < 2; invalid++) begin
      if (index < width) return access_word(1, 20, invalid ? 32'h111115 : 0, bb, index == 1);
      if (index == width) begin
        v      = access_word(1, 8, 5, bb, 0);
        v.flag = !bb;
        return v;
      end
      if (index == width + 1) return access_word(0, 12, 0, bb, 0);
      index -= width + 2;
    end

    for (int t = 0; t < 4; t++) begin
      if (index < width) return access_word(1, 20, dimensions(t), bb, index == 1);
      index -= width;
      if (index < 18 * width) begin
        channel = index / (2 * width);
        offset  = (index / width) % 2;
        data    = sample_data(t, channel);
        return access_word(1, 48 + 8 * channel + 4 * offset, data >> (32 * offset), bb, index % width);
      end
      index -= 18 * width;
      if (index == 0) return access_word(1, 8, 5, bb, 0);  // START NTM
      index--;
      if (index < 2 * steps(t)) begin
        mask = pending_mask(t, index / 2);
        if (index % 2 == 0) return access_word(0, 28, mask, bb, 0);
        return access_word(1, 24, mask, bb, 0);
      end
      index -= 2 * steps(t);
      if (index == 0) return access_word(0, 28, 0, bb, 0);
      if (index == 1) return access_word(0, 12, 5, bb, 0);  // DONE and Y valid
      index -= 2;
      if (index < 2 * width) begin
        case (t)
          1:       data = 64'h3ff0000000000000;  // Y = 1
          2:       data = 64'h4000000000000000;  // Y = 2
          default: data = 64'h3fe0000000000000;  // Y = 0.5
        endcase
        offset = index / width;
        return access_word(0, 40 + 4 * offset, data >> (32 * offset), bb, index % width);
      end
      index -= 2 * width;
      if (index == 0) return access_word(1, 8, 8, bb, 0);  // Acknowledge interrupt
      if (index == 1) return access_word(0, 12, 0, bb, 0);
      index -= 2;
    end
    $fatal(1, "Invalid NTM inference index");
    return 'x;
  endfunction
endpackage
