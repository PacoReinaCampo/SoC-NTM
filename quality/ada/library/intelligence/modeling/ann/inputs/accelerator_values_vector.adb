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

package body accelerator_values_vector is
  function Evaluate (n: Natural; d: Natural; m: Natural; weights: Vector; data: Vector) return Vector is
    result : Vector (0 .. m * d - 1) := (others => 0.0);
  begin
    if n = 0 or else d = 0 or else m = 0 or else weights'First /= 0 or else weights'Length /= n * d or else data'First /= 0 or else data'Length /= m * n then raise Constraint_Error with "Invalid values_vector dimensions"; end if;
    for i in 0 .. m - 1 loop
      for j in 0 .. d - 1 loop
        for k in 0 .. n - 1 loop
          result((i) * d + j) := result((i) * d + j) + (data((i) * n + k) * weights((k) * d + j));
        end loop;
      end loop;
    end loop;
    return result;
  end Evaluate;

  -- PU-NTM frame in row-major order. Dimensions follow SIZE_L, X, R, W, M, S as applicable.
  -- projection[length,channels], xi[channels] -> result[length].
  function Evaluate_Frame(length : Natural; channels : Natural; projection : Vector; xi : Vector) return Vector is
    result : Vector (0 .. length - 1) := (others => 0.0);
    z : Long_Float;
  begin
    if length = 0 or else channels = 0 or else projection'First /= 0 or else
        projection'Length /= length * channels or else xi'First /= 0 or else xi'Length /= channels then
      raise Constraint_Error with "Invalid frame dimensions";
    end if;
    for j in 0 .. length - 1 loop
      z := 0.0;
      for k in 0 .. channels - 1 loop
        z := z + projection(j * channels + k) * xi(k);
      end loop;
      result(j) := z;
    end loop;
    return result;
  end Evaluate_Frame;
end accelerator_values_vector;
