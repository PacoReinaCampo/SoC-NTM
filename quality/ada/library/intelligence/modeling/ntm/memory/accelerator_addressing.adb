-----------------------------------------------------------------------------------
--                                            __ _      _     _                  --
--                                           / _(_)    | |   | |                 --
--                __ _ _   _  ___  ___ _ __ | |_ _  ___| | __| |                 --
--               / _` | | | |/ _ \/ _ \ '_ \|  _| |/ _ \ |/ _` |                 --
--              | (_| | |_| |  __/  __/ | | | | | |  __/ | (_| |                 --
--               \__, |\__,_|\___|\___|_| |_|_| |_|\___|_|\__,_|                 --
--                  | |                                                          --
--                  |_|                                                          --
--                                                                               --
--                                                                               --
--              PU-NTM                                                           --
--              Numerical accelerator model                                      --
--                                                                               --
-----------------------------------------------------------------------------------

-----------------------------------------------------------------------------------
--                                                                               --
-- Copyright (c) 2020-2024 by the author(s)                                      --
--                                                                               --
-- Permission is hereby granted, free of charge, to any person obtaining a copy  --
-- of this software and associated documentation files (the "Software"), to deal --
-- in the Software without restriction, including without limitation the rights  --
-- to use, copy, modify, merge, publish, distribute, sublicense, and/or sell     --
-- copies of the Software, and to permit persons to whom the Software is         --
-- furnished to do so, subject to the following conditions:                      --
--                                                                               --
-- The above copyright notice and this permission notice shall be included in    --
-- all copies or substantial portions of the Software.                           --
--                                                                               --
-- THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR    --
-- IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,      --
-- FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE   --
-- AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER        --
-- LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, --
-- OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN     --
-- THE SOFTWARE.                                                                 --
--                                                                               --
-- ============================================================================= --
-- Author(s):                                                                    --
--   Paco Reina Campo <pacoreinacampo@queenfield.tech>                           --
--                                                                               --
-----------------------------------------------------------------------------------

with Ada.Numerics.Long_Elementary_Functions; use Ada.Numerics.Long_Elementary_Functions;

package body accelerator_addressing is
  function Evaluate (n: Natural; m: Natural; keys: Vector; strength: Long_Float; gate: Long_Float; shift: Vector; gamma: Long_Float; memory: Vector; previous: Vector) return Vector is
    scores : Vector (0 .. m - 1) := (others => 0.0);
    lookup : Vector (0 .. m - 1) := (others => 0.0);
    result : Vector (0 .. m - 1) := (others => 0.0);
    peak : Long_Float;
    total : Long_Float;
    dot : Long_Float;
    aa : Long_Float;
    bb : Long_Float;
    shifted : Long_Float;
  begin
    if n = 0 or else m = 0 or else keys'First /= 0 or else keys'Length /= n or else shift'First /= 0 or else shift'Length /= m or else memory'First /= 0 or else memory'Length /= m * n or else previous'First /= 0 or else previous'Length /= m then raise Constraint_Error with "Invalid addressing dimensions"; end if;
    peak := 0.0;
    total := 0.0;
    for i in 0 .. m - 1 loop
      dot := 0.0;
      aa := 0.0;
      bb := 0.0;
      for j in 0 .. n - 1 loop
        dot := dot + (keys(j) * memory((i) * n + j));
        aa := aa + (keys(j) * keys(j));
        bb := bb + (memory((i) * n + j) * memory((i) * n + j));
      end loop;
      scores(i) := 0.0;
      if (aa > 0.0 and then bb > 0.0) then
        scores(i) := strength * (dot / (sqrt(aa) * sqrt(bb)));
      end if;
    end loop;
    for i in 0 .. m - 1 loop
      if total = 0.0 then
        peak := scores(i);
      end if;
      if scores(i) > peak then
        total := total * exp((peak - scores(i)));
        peak := scores(i);
      end if;
      scores(i) := exp((scores(i) - peak));
      total := total + scores(i);
      lookup(i) := ((gate * scores(i)) / total) + ((1.0 - gate) * previous(i));
    end loop;
    if not (gamma >= 0.0) then raise Constraint_Error with "addressing"; end if;
    total := 0.0;
    for i in 0 .. m - 1 loop
      shifted := 0.0;
      for j in 0 .. (i + 1) - 1 loop
        shifted := shifted + (lookup(j) * shift((i - j)));
      end loop;
      if gamma = 0.0 then
        result(i) := 1.0;
      else
        if not (shifted >= 0.0) then raise Constraint_Error with "addressing"; end if;
        if shifted > 0.0 then
          result(i) := exp((gamma * log(shifted)));
        end if;
      end if;
      total := total + result(i);
    end loop;
    if total > 0.0 then
      for i in 0 .. m - 1 loop
        result(i) := result(i) / total;
      end loop;
    end if;
    return result;
  end Evaluate;

  -- PU-NTM frame. Use flat row-major arrays and extents from 1 to 4.
  -- Pass N, W, R sizes. Each head has its own shift and previous weights.
  -- Use nonnegative gates, weights, shifts and exponents. Gamma zero resets a head.
  -- keys[heads * width], strength[heads], gate[heads], shift[heads * slots], gamma[heads],
  -- memory[slots * width], previous[heads * slots] -> result[heads * slots].
  function Evaluate_Frame(slots : Natural; width : Natural; heads : Natural; keys : Vector;
      strength : Vector; gate : Vector; shift : Vector; gamma : Vector; memory : Vector;
      previous : Vector) return Vector is
    scores : Vector (0 .. slots - 1) := (others => 0.0);
    mixed : Vector (0 .. slots - 1) := (others => 0.0);
    result : Vector (0 .. heads * slots - 1) := (others => 0.0);
    peak, total, dot, key_norm, row_norm, key_value, cell_value, weight_sum, shifted : Long_Float;
  begin
    if slots > 4 or else slots = 0 or else width > 4 or else width = 0 or else heads > 4 or else heads = 0 or else
        keys'First /= 0 or else keys'Length /= heads * width or else strength'First /= 0 or else
        strength'Length /= heads or else gate'First /= 0 or else gate'Length /= heads or else
        shift'First /= 0 or else shift'Length /= heads * slots or else gamma'First /= 0 or else
        gamma'Length /= heads or else memory'First /= 0 or else memory'Length /= slots * width or else
        previous'First /= 0 or else previous'Length /= heads * slots then
      raise Constraint_Error with "Invalid frame dimensions";
    end if;
    -- Carry the prefix denominator across heads as in function_matrix_softmax.
    peak := 0.0;
    total := 0.0;
    for i in 0 .. heads - 1 loop
      for j in 0 .. slots - 1 loop
        dot := 0.0;
        key_norm := 0.0;
        row_norm := 0.0;
        for k in 0 .. width - 1 loop
          key_value := keys(i * width + k);
          cell_value := memory(j * width + k);
          dot := dot + key_value * cell_value;
          key_norm := key_norm + key_value * key_value;
          row_norm := row_norm + cell_value * cell_value;
        end loop;
        scores(j) := 0.0;
        if key_norm > 0.0 and then row_norm > 0.0 then
          scores(j) := strength(i) * (dot / (sqrt(key_norm) * sqrt(row_norm)));
        end if;
      end loop;
      for j in 0 .. slots - 1 loop
        if total = 0.0 then
          peak := scores(j);
        end if;
        if scores(j) > peak then
          total := total * exp(peak - scores(j));
          peak := scores(j);
        end if;
        scores(j) := exp(scores(j) - peak);
        total := total + scores(j);
        mixed(j) := gate(i) * (scores(j) / total) + (1.0 - gate(i)) * previous(i * slots + j);
      end loop;
      -- The HDL convolution truncates each sum at the current memory location.
      weight_sum := 0.0;
      for j in 0 .. slots - 1 loop
        shifted := 0.0;
        for t in 0 .. j + 1 - 1 loop
          shifted := shifted + mixed(t) * shift(i * slots + j - t);
        end loop;
        result(i * slots + j) := 0.0;
        if gamma(i) = 0.0 then
          result(i * slots + j) := 1.0;
        end if;
        if gamma(i) > 0.0 and then shifted > 0.0 then
          result(i * slots + j) := exp(gamma(i) * log(shifted));
        end if;
        weight_sum := weight_sum + result(i * slots + j);
      end loop;
      if weight_sum > 0.0 then
        for j in 0 .. slots - 1 loop
          result(i * slots + j) := result(i * slots + j) / weight_sum;
        end loop;
      end if;
    end loop;
    return result;
  end Evaluate_Frame;
end accelerator_addressing;
