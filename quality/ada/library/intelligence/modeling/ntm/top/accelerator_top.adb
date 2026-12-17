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

package body accelerator_top is
  function Evaluate (h: Natural; n: Natural; m: Natural; p: Natural; d: Natural; keys: Vector; memory: Vector; projection: Vector; direct: Vector; hidden: Vector) return Vector is
    reads : Vector (0 .. h * n - 1) := (others => 0.0);
    scores : Vector (0 .. m - 1) := (others => 0.0);
    result : Vector (0 .. p - 1) := (others => 0.0);
    peak : Long_Float;
    total : Long_Float;
    dot : Long_Float;
  begin
    if h = 0 or else n = 0 or else m = 0 or else p = 0 or else d = 0 or else keys'First /= 0 or else keys'Length /= h * n or else memory'First /= 0 or else memory'Length /= m * n or else projection'First /= 0 or else projection'Length /= p * h * n or else direct'First /= 0 or else direct'Length /= p * d or else hidden'First /= 0 or else hidden'Length /= d then raise Constraint_Error with "Invalid top dimensions"; end if;
    for i in 0 .. h - 1 loop
      for j in 0 .. m - 1 loop
        dot := 0.0;
        for k in 0 .. n - 1 loop
          dot := dot + (keys((i) * n + k) * memory((j) * n + k));
        end loop;
        scores(j) := dot / sqrt(Long_Float (n));
      end loop;
      peak := scores(0);
      for j in 0 .. m - 1 loop
        if scores(j) > peak then
          peak := scores(j);
        end if;
      end loop;
      total := 0.0;
      for j in 0 .. m - 1 loop
        scores(j) := exp((scores(j) - peak));
        total := total + scores(j);
      end loop;
      for j in 0 .. m - 1 loop
        for k in 0 .. n - 1 loop
          reads((i) * n + k) := reads((i) * n + k) + ((scores(j) / total) * memory((j) * n + k));
        end loop;
      end loop;
    end loop;
    for i in 0 .. p - 1 loop
      for j in 0 .. h - 1 loop
        for k in 0 .. n - 1 loop
          result(i) := result(i) + (projection(((i) * h + j) * n + k) * reads((j) * n + k));
        end loop;
      end loop;
      for j in 0 .. d - 1 loop
        result(i) := result(i) + (direct((i) * d + j) * hidden(j));
      end loop;
    end loop;
    return result;
  end Evaluate;

  -- PU-NTM frame. Use flat row-major arrays and extents from 1 to 4.
  -- Pass X, Y, N, W, L, R sizes and the W, K, U, V, D, B, X, P, Q input streams.
  -- Return Y after the two updates of model_top. Each call starts from reset.
  -- weights[neurons * inputs], keys[heads * neurons * width], recurrent[neurons * neurons],
  -- projection[neurons * 2 * width], decoder[heads * neurons * (slots + width + 3)],
  -- bias[neurons], data[inputs], readout[heads * outputs * width], direct[outputs * neurons] ->
  -- result[outputs].
  function Evaluate_Frame(inputs : Natural; outputs : Natural; slots : Natural; width : Natural;
      neurons : Natural; heads : Natural; weights : Vector; keys : Vector; recurrent : Vector;
      projection : Vector; decoder : Vector; bias : Vector; data : Vector; readout : Vector;
      direct : Vector) return Vector is
    hidden : Vector (0 .. neurons - 1) := (others => 0.0);
    following : Vector (0 .. neurons - 1) := (others => 0.0);
    xi : Vector (0 .. 2 * width - 1) := (others => 0.0);
    rho : Vector (0 .. heads * (slots + width + 3) - 1) := (others => 0.0);
    memory : Vector (0 .. slots * width - 1) := (others => 0.0);
    reads : Vector (0 .. heads * width - 1) := (others => 0.0);
    attention : Vector (0 .. heads * slots - 1) := (others => 0.0);
    result : Vector (0 .. outputs - 1) := (others => 0.0);
    xi_sum, rho_sum, mask, addition, read_sum, activation, decay, projected : Long_Float;
  begin
    if inputs > 4 or else inputs = 0 or else outputs > 4 or else outputs = 0 or else slots > 4 or else
        slots = 0 or else width > 4 or else width = 0 or else neurons > 4 or else neurons = 0 or else
        heads > 4 or else heads = 0 or else weights'First /= 0 or else weights'Length /= neurons * inputs or else
        keys'First /= 0 or else keys'Length /= heads * neurons * width or else recurrent'First /= 0 or else
        recurrent'Length /= neurons * neurons or else projection'First /= 0 or else
        projection'Length /= neurons * 2 * width or else decoder'First /= 0 or else
        decoder'Length /= heads * neurons * (slots + width + 3) or else bias'First /= 0 or else
        bias'Length /= neurons or else data'First /= 0 or else data'Length /= inputs or else
        readout'First /= 0 or else readout'Length /= heads * outputs * width or else direct'First /= 0 or else
        direct'Length /= outputs * neurons then
      raise Constraint_Error with "Invalid frame dimensions";
    end if;
    -- SIZE_T_IN = 3. Reset is followed by two controller steps on the same input.
    for l in 0 .. neurons - 1 loop
      hidden(l) := 0.0;
    end loop;
    for j in 0 .. slots * width - 1 loop
      memory(j) := 0.0;
    end loop;
    for j in 0 .. heads * slots - 1 loop
      attention(j) := 0.0;
    end loop;
    for step in 0 .. 2 - 1 loop
      -- XI packs the add vector followed by the erase vector. RHO is head-major.
      for s in 0 .. 2 * width - 1 loop
        xi_sum := 0.0;
        for l in 0 .. neurons - 1 loop
          xi_sum := xi_sum + projection(l * 2 * width + s) * hidden(l);
        end loop;
        xi(s) := xi_sum;
      end loop;
      for i in 0 .. heads - 1 loop
        for t in 0 .. slots + width + 3 - 1 loop
          rho_sum := 0.0;
          for l in 0 .. neurons - 1 loop
            rho_sum := rho_sum + decoder((i * neurons + l) * (slots + width + 3) + t) * hidden(l);
          end loop;
          rho(i * (slots + width + 3) + t) := rho_sum;
        end loop;
      end loop;
      -- All heads use the previous weights. Apply every erase term before adding.
      for j in 0 .. slots - 1 loop
        for k in 0 .. width - 1 loop
          mask := 1.0;
          addition := 0.0;
          for i in 0 .. heads - 1 loop
            mask := mask - attention(i * slots + j) * xi(width + k);
            addition := addition + attention(i * slots + j) * xi(k);
          end loop;
          memory(j * width + k) := memory(j * width + k) * mask + addition;
        end loop;
      end loop;
      for i in 0 .. heads - 1 loop
        for k in 0 .. width - 1 loop
          read_sum := 0.0;
          for j in 0 .. slots - 1 loop
            read_sum := read_sum + attention(i * slots + j) * memory(j * width + k);
          end loop;
          reads(i * width + k) := read_sum;
        end loop;
      end loop;
      -- Only the first address is consumed. At reset RHO is zero, so gamma is zero
      -- and the normalized weights are uniform regardless of the initial memory.
      if step = 0 then
        for j in 0 .. heads * slots - 1 loop
          attention(j) := 1.0 / Long_Float (slots);
        end loop;
      end if;
      -- Compute every row from the same previous hidden vector.
      for l in 0 .. neurons - 1 loop
        activation := bias(l);
        for x in 0 .. inputs - 1 loop
          activation := activation + weights(l * inputs + x) * data(x);
        end loop;
        for i in 0 .. heads - 1 loop
          for k in 0 .. width - 1 loop
            activation := activation + keys((i * neurons + l) * width + k) * reads(i * width + k);
          end loop;
          for t in 0 .. slots + width + 3 - 1 loop
            activation := activation + decoder((i * neurons + l) * (slots + width + 3) + t) * rho(i * (slots + width + 3) + t);
          end loop;
        end loop;
        for s in 0 .. 2 * width - 1 loop
          activation := activation + projection(l * 2 * width + s) * xi(s);
        end loop;
        for t in 0 .. neurons - 1 loop
          activation := activation + recurrent(l * neurons + t) * hidden(t);
        end loop;
        decay := exp(-abs(activation));
        following(l) := 1.0 / (1.0 + decay);
        if activation < 0.0 then
          following(l) := decay / (1.0 + decay);
        end if;
      end loop;
      for l in 0 .. neurons - 1 loop
        hidden(l) := following(l);
      end loop;
    end loop;
    -- P has axes R,Y,W. Q has axes Y,L.
    for y in 0 .. outputs - 1 loop
      projected := 0.0;
      for l in 0 .. neurons - 1 loop
        projected := projected + direct(y * neurons + l) * hidden(l);
      end loop;
      for i in 0 .. heads - 1 loop
        for k in 0 .. width - 1 loop
          projected := projected + readout((i * outputs + y) * width + k) * reads(i * width + k);
        end loop;
      end loop;
      result(y) := projected;
    end loop;
    return result;
  end Evaluate_Frame;
end accelerator_top;
