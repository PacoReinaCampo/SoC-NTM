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

package body accelerator_layer_norm is
  function Evaluate (m: Natural; n: Natural; data: Vector; gain: Vector; bias: Vector) return Vector is
    result : Vector (0 .. m * n - 1) := (others => 0.0);
    total : Long_Float;
    mean : Long_Float;
    variance : Long_Float;
    scale : Long_Float;
    diff : Long_Float;
  begin
    if m = 0 or else n = 0 or else data'First /= 0 or else data'Length /= m * n or else gain'First /= 0 or else gain'Length /= n or else bias'First /= 0 or else bias'Length /= n then raise Constraint_Error with "Invalid layer_norm dimensions"; end if;
    for i in 0 .. m - 1 loop
      total := 0.0;
      for j in 0 .. n - 1 loop
        total := total + data((i) * n + j);
      end loop;
      mean := total / Long_Float (n);
      variance := 0.0;
      for j in 0 .. n - 1 loop
        diff := data((i) * n + j) - mean;
        variance := variance + (diff * diff);
      end loop;
      scale := sqrt(((variance / Long_Float (n)) + 1.0e-05));
      for j in 0 .. n - 1 loop
        result((i) * n + j) := (((data((i) * n + j) - mean) / scale) * gain(j)) + bias(j);
      end loop;
    end loop;
    return result;
  end Evaluate;

  -- PU-NTM frame in row-major order. Dimensions follow SIZE_L, X, R, W, M, S as applicable.
  -- bias[length], xi[length], hidden[length] -> result[length].
  function Evaluate_Frame(length : Natural; bias : Vector; xi : Vector; hidden : Vector) return Vector is
    result : Vector (0 .. length - 1) := (others => 0.0);
    mean, variance, diff, scale : Long_Float;
  begin
    if length = 0 or else bias'First /= 0 or else bias'Length /= length or else xi'First /= 0 or else
        xi'Length /= length or else hidden'First /= 0 or else hidden'Length /= length then
      raise Constraint_Error with "Invalid frame dimensions";
    end if;
    mean := 0.0;
    for j in 0 .. length - 1 loop
      mean := mean + hidden(j);
    end loop;
    mean := mean / Long_Float (length);
    variance := 0.0;
    for j in 0 .. length - 1 loop
      diff := hidden(j) - mean;
      variance := variance + diff * diff;
    end loop;
    scale := 1.0 / sqrt(variance / Long_Float (length) + 0.00001);
    for j in 0 .. length - 1 loop
      result(j) := (hidden(j) - mean) * scale * xi(j) + bias(j);
    end loop;
    return result;
  end Evaluate_Frame;
end accelerator_layer_norm;
