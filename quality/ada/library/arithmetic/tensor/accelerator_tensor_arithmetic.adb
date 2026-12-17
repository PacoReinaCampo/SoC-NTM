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

package body accelerator_tensor_arithmetic is
  function accelerator_tensor_adder (b: Natural; m: Natural; n: Natural; left: Vector; right: Vector) return Vector is
    result : Vector (0 .. b * m * n - 1) := (others => 0.0);
  begin
    if b = 0 or else m = 0 or else n = 0 or else left'First /= 0 or else left'Length /= b * m * n or else right'First /= 0 or else right'Length /= b * m * n then raise Constraint_Error with "Invalid tensor_adder dimensions"; end if;
    for i in 0 .. b - 1 loop
      for j in 0 .. m - 1 loop
        for k in 0 .. n - 1 loop
          result(((i) * m + j) * n + k) := left(((i) * m + j) * n + k) + right(((i) * m + j) * n + k);
        end loop;
      end loop;
    end loop;
    return result;
  end accelerator_tensor_adder;

  function accelerator_tensor_subtractor (b: Natural; m: Natural; n: Natural; left: Vector; right: Vector) return Vector is
    result : Vector (0 .. b * m * n - 1) := (others => 0.0);
  begin
    if b = 0 or else m = 0 or else n = 0 or else left'First /= 0 or else left'Length /= b * m * n or else right'First /= 0 or else right'Length /= b * m * n then raise Constraint_Error with "Invalid tensor_subtractor dimensions"; end if;
    for i in 0 .. b - 1 loop
      for j in 0 .. m - 1 loop
        for k in 0 .. n - 1 loop
          result(((i) * m + j) * n + k) := left(((i) * m + j) * n + k) - right(((i) * m + j) * n + k);
        end loop;
      end loop;
    end loop;
    return result;
  end accelerator_tensor_subtractor;

  function accelerator_tensor_multiplier (b: Natural; m: Natural; n: Natural; left: Vector; right: Vector) return Vector is
    result : Vector (0 .. b * m * n - 1) := (others => 0.0);
  begin
    if b = 0 or else m = 0 or else n = 0 or else left'First /= 0 or else left'Length /= b * m * n or else right'First /= 0 or else right'Length /= b * m * n then raise Constraint_Error with "Invalid tensor_multiplier dimensions"; end if;
    for i in 0 .. b - 1 loop
      for j in 0 .. m - 1 loop
        for k in 0 .. n - 1 loop
          result(((i) * m + j) * n + k) := left(((i) * m + j) * n + k) * right(((i) * m + j) * n + k);
        end loop;
      end loop;
    end loop;
    return result;
  end accelerator_tensor_multiplier;

  function accelerator_tensor_divider (b: Natural; m: Natural; n: Natural; left: Vector; right: Vector) return Vector is
    result : Vector (0 .. b * m * n - 1) := (others => 0.0);
  begin
    if b = 0 or else m = 0 or else n = 0 or else left'First /= 0 or else left'Length /= b * m * n or else right'First /= 0 or else right'Length /= b * m * n then raise Constraint_Error with "Invalid tensor_divider dimensions"; end if;
    for i in 0 .. b - 1 loop
      for j in 0 .. m - 1 loop
        for k in 0 .. n - 1 loop
          if not (right(((i) * m + j) * n + k) /= 0.0) then raise Constraint_Error with "tensor_divider"; end if;
          result(((i) * m + j) * n + k) := left(((i) * m + j) * n + k) / right(((i) * m + j) * n + k);
        end loop;
      end loop;
    end loop;
    return result;
  end accelerator_tensor_divider;
end accelerator_tensor_arithmetic;
