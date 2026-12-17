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

package body accelerator_controller is
  function Evaluate (m: Natural; n: Natural; weights: Vector; recurrent: Vector; bias: Vector; previous: Vector; hidden: Vector; data: Vector) return Vector is
    gates : Vector (0 .. 4 - 1) := (others => 0.0);
    result : Vector (0 .. m - 1) := (others => 0.0);
    cell : Long_Float;
    value : Long_Float;
  begin
    if m = 0 or else n = 0 or else weights'First /= 0 or else weights'Length /= 4 * m * n or else recurrent'First /= 0 or else recurrent'Length /= 4 * m * m or else bias'First /= 0 or else bias'Length /= 4 * m or else previous'First /= 0 or else previous'Length /= m or else hidden'First /= 0 or else hidden'Length /= m or else data'First /= 0 or else data'Length /= n then raise Constraint_Error with "Invalid controller dimensions"; end if;
    for i in 0 .. m - 1 loop
      for z in 0 .. 4 - 1 loop
        value := bias((z) * m + i);
        for j in 0 .. n - 1 loop
          value := value + (weights(((z) * m + i) * n + j) * data((((i + n) - j) mod n)));
        end loop;
        for j in 0 .. m - 1 loop
          value := value + (recurrent(((z) * m + i) * m + j) * hidden((((i + m) - j) mod m)));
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
end accelerator_controller;
