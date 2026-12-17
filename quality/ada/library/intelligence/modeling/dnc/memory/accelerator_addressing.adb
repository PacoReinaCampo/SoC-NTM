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
  function Evaluate (n: Natural; m: Natural; keys: Vector; strength: Long_Float; memory: Vector; usage: Vector; allocation_gate: Long_Float; write_gate: Long_Float) return Vector is
    scores : Vector (0 .. m - 1) := (others => 0.0);
    lookup : Vector (0 .. m - 1) := (others => 0.0);
    order : array (0 .. m - 1) of Natural := (others => 0);
    result : Vector (0 .. m - 1) := (others => 0.0);
    peak : Long_Float;
    total : Long_Float;
    prefix : Long_Float;
    dot : Long_Float;
    aa : Long_Float;
    bb : Long_Float;
    position : Natural;
    slot : Natural;
  begin
    if n = 0 or else m = 0 or else keys'First /= 0 or else keys'Length /= n or else memory'First /= 0 or else memory'Length /= m * n or else usage'First /= 0 or else usage'Length /= m then raise Constraint_Error with "Invalid addressing dimensions"; end if;
    for i in 0 .. m - 1 loop
      dot := 0.0;
      aa := 0.0;
      bb := 0.0;
      for j in 0 .. n - 1 loop
        dot := dot + (keys(j) * memory((i) * n + j));
        aa := aa + (keys(j) * keys(j));
        bb := bb + (memory((i) * n + j) * memory((i) * n + j));
      end loop;
      scores(i) := (strength * dot) / (sqrt((aa * bb)) + 1.0e-08);
    end loop;
    peak := scores(0);
    for i in 0 .. m - 1 loop
      if scores(i) > peak then
        peak := scores(i);
      end if;
    end loop;
    total := 0.0;
    for i in 0 .. m - 1 loop
      scores(i) := exp((scores(i) - peak));
      total := total + scores(i);
    end loop;
    for i in 0 .. m - 1 loop
      lookup(i) := scores(i) / total;
    end loop;
    for i in 0 .. m - 1 loop
      position := 0;
      for j in 0 .. m - 1 loop
        if (usage(j) < usage(i) or else (usage(j) = usage(i) and then j < i)) then
          position := position + 1;
        end if;
      end loop;
      order(position) := i;
    end loop;
    prefix := 1.0;
    for i in 0 .. m - 1 loop
      slot := order(i);
      result(slot) := (1.0 - usage(slot)) * prefix;
      prefix := prefix * usage(slot);
    end loop;
    for i in 0 .. m - 1 loop
      result(i) := write_gate * ((allocation_gate * result(i)) + ((1.0 - allocation_gate) * lookup(i)));
    end loop;
    return result;
  end Evaluate;
end accelerator_addressing;
