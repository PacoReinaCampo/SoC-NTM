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

package body accelerator_vector_arithmetic is
  function accelerator_vector_adder (n: Natural; left: Vector; right: Vector) return Vector is
    result : Vector (0 .. n - 1) := (others => 0.0);
  begin
    if n = 0 or else left'First /= 0 or else left'Length /= n or else right'First /= 0 or else right'Length /= n then raise Constraint_Error with "Invalid vector_adder dimensions"; end if;
    for i in 0 .. n - 1 loop
      result(i) := left(i) + right(i);
    end loop;
    return result;
  end accelerator_vector_adder;

  function accelerator_vector_subtractor (n: Natural; left: Vector; right: Vector) return Vector is
    result : Vector (0 .. n - 1) := (others => 0.0);
  begin
    if n = 0 or else left'First /= 0 or else left'Length /= n or else right'First /= 0 or else right'Length /= n then raise Constraint_Error with "Invalid vector_subtractor dimensions"; end if;
    for i in 0 .. n - 1 loop
      result(i) := left(i) - right(i);
    end loop;
    return result;
  end accelerator_vector_subtractor;

  function accelerator_vector_multiplier (n: Natural; left: Vector; right: Vector) return Vector is
    result : Vector (0 .. n - 1) := (others => 0.0);
  begin
    if n = 0 or else left'First /= 0 or else left'Length /= n or else right'First /= 0 or else right'Length /= n then raise Constraint_Error with "Invalid vector_multiplier dimensions"; end if;
    for i in 0 .. n - 1 loop
      result(i) := left(i) * right(i);
    end loop;
    return result;
  end accelerator_vector_multiplier;

  function accelerator_vector_divider (n: Natural; left: Vector; right: Vector) return Vector is
    result : Vector (0 .. n - 1) := (others => 0.0);
  begin
    if n = 0 or else left'First /= 0 or else left'Length /= n or else right'First /= 0 or else right'Length /= n then raise Constraint_Error with "Invalid vector_divider dimensions"; end if;
    for i in 0 .. n - 1 loop
      if not (right(i) /= 0.0) then raise Constraint_Error with "vector_divider"; end if;
      result(i) := left(i) / right(i);
    end loop;
    return result;
  end accelerator_vector_divider;
end accelerator_vector_arithmetic;
