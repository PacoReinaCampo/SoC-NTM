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

package body accelerator_lstm is
  function Evaluate (m: Natural; n: Natural; weights: Vector; recurrent: Vector; bias: Vector; previous: Vector; hidden: Vector; data: Vector) return Vector is
    gates : Vector (0 .. 4 - 1) := (others => 0.0);
    result : Vector (0 .. m - 1) := (others => 0.0);
    cell : Long_Float;
    value : Long_Float;
  begin
    if m = 0 or else n = 0 or else weights'First /= 0 or else weights'Length /= 4 * m * n or else recurrent'First /= 0 or else recurrent'Length /= 4 * m * m or else bias'First /= 0 or else bias'Length /= 4 * m or else previous'First /= 0 or else previous'Length /= m or else hidden'First /= 0 or else hidden'Length /= m or else data'First /= 0 or else data'Length /= n then raise Constraint_Error with "Invalid lstm dimensions"; end if;
    for i in 0 .. m - 1 loop
      for z in 0 .. 4 - 1 loop
        value := bias((z) * m + i);
        for j in 0 .. n - 1 loop
          value := value + (weights(((z) * m + i) * n + j) * data(j));
        end loop;
        for j in 0 .. m - 1 loop
          value := value + (recurrent(((z) * m + i) * m + j) * hidden(j));
        end loop;
        if z = 0 then
          gates(z) := tanh(value);
        else
          gates(z) := 0.5 + (0.5 * tanh((value * 0.5)));
        end if;
      end loop;
      cell := (gates(2) * previous(i)) + (gates(1) * gates(0));
      result(i) := gates(3) * tanh(cell);
    end loop;
    return result;
  end Evaluate;

  -- PU-NTM frame in row-major order. Dimensions follow SIZE_L, X, R, W, M, S as applicable.
  -- weights[length,inputs], keys[heads,length,width], values[heads,length,depth],
  -- recurrent[length,length], projection[length,channels], bias[length], data[inputs],
  -- queries[heads,width], rho[heads,depth], xi[channels], hidden[length], previous[length] ->
  -- result[2 * length].
  -- Mode 0 selects standard products and mode 1 selects causal convolution.
  -- Pass zero previous cells after reset or resize. The result contains H followed by the new cells.
  function Evaluate_Frame(length : Natural; inputs : Natural; heads : Natural; width : Natural;
      depth : Natural; channels : Natural; mode : Natural; weights : Vector; keys : Vector;
      values : Vector; recurrent : Vector; projection : Vector; bias : Vector; data : Vector;
      queries : Vector; rho : Vector; xi : Vector; hidden : Vector; previous : Vector) return Vector is
    result : Vector (0 .. 2 * length - 1) := (others => 0.0);
    z, gate : Long_Float;
  begin
    if length = 0 or else inputs = 0 or else heads = 0 or else width = 0 or else depth = 0 or else
        channels = 0 or else mode > 1 or else weights'First /= 0 or else weights'Length /= length * inputs or else
        keys'First /= 0 or else keys'Length /= heads * length * width or else values'First /= 0 or else
        values'Length /= heads * length * depth or else recurrent'First /= 0 or else
        recurrent'Length /= length * length or else projection'First /= 0 or else
        projection'Length /= length * channels or else bias'First /= 0 or else bias'Length /= length or else
        data'First /= 0 or else data'Length /= inputs or else queries'First /= 0 or else
        queries'Length /= heads * width or else rho'First /= 0 or else rho'Length /= heads * depth or else
        xi'First /= 0 or else xi'Length /= channels or else hidden'First /= 0 or else
        hidden'Length /= length or else previous'First /= 0 or else previous'Length /= length then
      raise Constraint_Error with "Invalid frame dimensions";
    end if;
    for j in 0 .. length - 1 loop
      z := bias(j);
      if mode = 0 then
        for k in 0 .. inputs - 1 loop
          z := z + weights(j * inputs + k) * data(k);
        end loop;
        for i in 0 .. heads - 1 loop
          for k in 0 .. width - 1 loop
            z := z + keys((i * length + j) * width + k) * queries(i * width + k);
          end loop;
        end loop;
        for i in 0 .. heads - 1 loop
          for k in 0 .. depth - 1 loop
            z := z + values((i * length + j) * depth + k) * rho(i * depth + k);
          end loop;
        end loop;
        for k in 0 .. channels - 1 loop
          z := z + projection(j * channels + k) * xi(k);
        end loop;
        for k in 0 .. length - 1 loop
          z := z + recurrent(j * length + k) * hidden(k);
        end loop;
      end if;
      if mode = 1 then
        -- Causal convolution along the position and head axes.
        for t in 0 .. j + 1 - 1 loop
          if j - t < inputs then
            for k in 0 .. inputs - 1 loop
              z := z + weights(t * inputs + k) * data(j - t);
            end loop;
          end if;
        end loop;
        for i in 0 .. heads - 1 loop
          for g in 0 .. i + 1 - 1 loop
            for t in 0 .. j + 1 - 1 loop
              if j - t < width then
                for k in 0 .. width - 1 loop
                  z := z + keys((g * length + t) * width + k) * queries((i - g) * width + j - t);
                end loop;
              end if;
            end loop;
          end loop;
        end loop;
        for i in 0 .. heads - 1 loop
          for g in 0 .. i + 1 - 1 loop
            for t in 0 .. j + 1 - 1 loop
              if j - t < depth then
                for k in 0 .. depth - 1 loop
                  z := z + values((g * length + t) * depth + k) * rho((i - g) * depth + j - t);
                end loop;
              end if;
            end loop;
          end loop;
        end loop;
        for t in 0 .. j + 1 - 1 loop
          if j - t < channels then
            for k in 0 .. channels - 1 loop
              z := z + projection(t * channels + k) * xi(j - t);
            end loop;
          end if;
        end loop;
        for t in 0 .. j + 1 - 1 loop
          for k in 0 .. length - 1 loop
            z := z + recurrent(t * length + k) * hidden(j - t);
          end loop;
        end loop;
      end if;
      gate := 0.0;
      if z >= 0.0 then
        gate := 1.0 / (1.0 + exp(-z));
      end if;
      if z < 0.0 then
        gate := exp(z) / (1.0 + exp(z));
      end if;
      result(length + j) := gate * previous(j) + gate * tanh(z);
      result(j) := gate * tanh(result(length + j));
    end loop;
    return result;
  end Evaluate_Frame;
end accelerator_lstm;
