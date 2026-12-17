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

package body accelerator_trained_top is
  function Evaluate (h: Natural; n: Natural; m: Natural; p: Natural; d: Natural; keys: Vector; memory: Vector; projection: Vector; direct: Vector; hidden: Vector; bias: Vector) return Vector is
    reads : Vector (0 .. h * n - 1) := (others => 0.0);
    scores : Vector (0 .. m - 1) := (others => 0.0);
    result : Vector (0 .. p - 1) := (others => 0.0);
    peak : Long_Float;
    total : Long_Float;
    dot : Long_Float;
  begin
    if h = 0 or else n = 0 or else m = 0 or else p = 0 or else d = 0 or else keys'First /= 0 or else keys'Length /= h * n or else memory'First /= 0 or else memory'Length /= m * n or else projection'First /= 0 or else projection'Length /= p * h * n or else direct'First /= 0 or else direct'Length /= p * d or else hidden'First /= 0 or else hidden'Length /= d or else bias'First /= 0 or else bias'Length /= p then raise Constraint_Error with "Invalid trained_top dimensions"; end if;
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
    for i in 0 .. p - 1 loop
      result(i) := result(i) + bias(i);
    end loop;
    return result;
  end Evaluate;
end accelerator_trained_top;
