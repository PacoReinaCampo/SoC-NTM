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

package body accelerator_matrix_content_based_addressing is
  function Evaluate (h: Natural; n: Natural; m: Natural; keys: Vector; strength: Vector; memory: Vector) return Vector is
    scores : Vector (0 .. m - 1) := (others => 0.0);
    result : Vector (0 .. h * m - 1) := (others => 0.0);
    peak : Long_Float;
    total : Long_Float;
    dot : Long_Float;
    aa : Long_Float;
    bb : Long_Float;
  begin
    if h = 0 or else n = 0 or else m = 0 or else keys'First /= 0 or else keys'Length /= h * n or else strength'First /= 0 or else strength'Length /= h or else memory'First /= 0 or else memory'Length /= m * n then raise Constraint_Error with "Invalid matrix_content_based_addressing dimensions"; end if;
    peak := 0.0;
    total := 0.0;
    for z in 0 .. h - 1 loop
      for i in 0 .. m - 1 loop
        dot := 0.0;
        aa := 0.0;
        bb := 0.0;
        for j in 0 .. n - 1 loop
          dot := dot + (keys((z) * n + j) * memory((i) * n + j));
          aa := aa + (keys((z) * n + j) * keys((z) * n + j));
          bb := bb + (memory((i) * n + j) * memory((i) * n + j));
        end loop;
        scores(i) := 0.0;
        if (aa > 0.0 and then bb > 0.0) then
          scores(i) := strength(z) * (dot / (sqrt(aa) * sqrt(bb)));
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
        result((z) * m + i) := scores(i) / total;
      end loop;
    end loop;
    return result;
  end Evaluate;
end accelerator_matrix_content_based_addressing;
