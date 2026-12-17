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

package body accelerator_lstm_output_d_trainer is
  function Evaluate (t: Natural; h: Natural; n: Natural; m: Natural; memory: Vector; upstream: Vector; cell: Vector; outputs: Vector) return Vector is
    result : Vector (0 .. m * h * n - 1) := (others => 0.0);
    total : Long_Float;
    gradient : Long_Float;
  begin
    if t = 0 or else h = 0 or else n = 0 or else m = 0 or else memory'First /= 0 or else memory'Length /= t * h * n or else upstream'First /= 0 or else upstream'Length /= t * m or else cell'First /= 0 or else cell'Length /= t * m or else outputs'First /= 0 or else outputs'Length /= t * m then raise Constraint_Error with "Invalid lstm_output_d_trainer dimensions"; end if;
    for i in 0 .. m - 1 loop
      for j in 0 .. h - 1 loop
        for k in 0 .. n - 1 loop
          total := 0.0;
          for z in 0 .. t - 1 loop
            gradient := ((upstream((z) * m + i) * tanh(cell((z) * m + i))) * outputs((z) * m + i)) * (1.0 - outputs((z) * m + i));
            total := total + (gradient * memory(((z) * h + j) * n + k));
          end loop;
          result(((i) * h + j) * n + k) := total;
        end loop;
      end loop;
    end loop;
    return result;
  end Evaluate;
end accelerator_lstm_output_d_trainer;
