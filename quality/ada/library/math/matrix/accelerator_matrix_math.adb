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

package body accelerator_matrix_math is
  function accelerator_matrix_logistic_function (m: Natural; n: Natural; data: Vector) return Vector is
    result : Vector (0 .. m * n - 1) := (others => 0.0);
    value : Long_Float;
    decay : Long_Float;
    answer : Long_Float;
  begin
    if m = 0 or else n = 0 or else data'First /= 0 or else data'Length /= m * n then raise Constraint_Error with "Invalid matrix_logistic_function dimensions"; end if;
    for i in 0 .. m - 1 loop
      for j in 0 .. n - 1 loop
        value := data((i) * n + j);
        decay := exp((-(abs value)));
        if value < 0.0 then
          answer := decay / (1.0 + decay);
        else
          answer := 1.0 / (1.0 + decay);
        end if;
        result((i) * n + j) := answer;
      end loop;
    end loop;
    return result;
  end accelerator_matrix_logistic_function;

  function accelerator_matrix_oneplus_function (m: Natural; n: Natural; data: Vector) return Vector is
    result : Vector (0 .. m * n - 1) := (others => 0.0);
    value : Long_Float;
    answer : Long_Float;
  begin
    if m = 0 or else n = 0 or else data'First /= 0 or else data'Length /= m * n then raise Constraint_Error with "Invalid matrix_oneplus_function dimensions"; end if;
    for i in 0 .. m - 1 loop
      for j in 0 .. n - 1 loop
        value := data((i) * n + j);
        answer := 1.0 + log((1.0 + exp((-(abs value)))));
        if value > 0.0 then
          answer := answer + value;
        end if;
        result((i) * n + j) := answer;
      end loop;
    end loop;
    return result;
  end accelerator_matrix_oneplus_function;

  function accelerator_matrix_cosh_function (m: Natural; n: Natural; data: Vector) return Vector is
    result : Vector (0 .. m * n - 1) := (others => 0.0);
    value : Long_Float;
    answer : Long_Float;
  begin
    if m = 0 or else n = 0 or else data'First /= 0 or else data'Length /= m * n then raise Constraint_Error with "Invalid matrix_cosh_function dimensions"; end if;
    for i in 0 .. m - 1 loop
      for j in 0 .. n - 1 loop
        value := data((i) * n + j);
        answer := cosh(value);
        result((i) * n + j) := answer;
      end loop;
    end loop;
    return result;
  end accelerator_matrix_cosh_function;

  function accelerator_matrix_sinh_function (m: Natural; n: Natural; data: Vector) return Vector is
    result : Vector (0 .. m * n - 1) := (others => 0.0);
    value : Long_Float;
    answer : Long_Float;
  begin
    if m = 0 or else n = 0 or else data'First /= 0 or else data'Length /= m * n then raise Constraint_Error with "Invalid matrix_sinh_function dimensions"; end if;
    for i in 0 .. m - 1 loop
      for j in 0 .. n - 1 loop
        value := data((i) * n + j);
        answer := sinh(value);
        result((i) * n + j) := answer;
      end loop;
    end loop;
    return result;
  end accelerator_matrix_sinh_function;

  function accelerator_matrix_tanh_function (m: Natural; n: Natural; data: Vector) return Vector is
    result : Vector (0 .. m * n - 1) := (others => 0.0);
    value : Long_Float;
    answer : Long_Float;
  begin
    if m = 0 or else n = 0 or else data'First /= 0 or else data'Length /= m * n then raise Constraint_Error with "Invalid matrix_tanh_function dimensions"; end if;
    for i in 0 .. m - 1 loop
      for j in 0 .. n - 1 loop
        value := data((i) * n + j);
        answer := tanh(value);
        result((i) * n + j) := answer;
      end loop;
    end loop;
    return result;
  end accelerator_matrix_tanh_function;

  function accelerator_matrix_exponentiator_function (m: Natural; n: Natural; data: Vector) return Vector is
    result : Vector (0 .. m * n - 1) := (others => 0.0);
    value : Long_Float;
    answer : Long_Float;
  begin
    if m = 0 or else n = 0 or else data'First /= 0 or else data'Length /= m * n then raise Constraint_Error with "Invalid matrix_exponentiator_function dimensions"; end if;
    for i in 0 .. m - 1 loop
      for j in 0 .. n - 1 loop
        value := data((i) * n + j);
        answer := exp(value);
        result((i) * n + j) := answer;
      end loop;
    end loop;
    return result;
  end accelerator_matrix_exponentiator_function;

  function accelerator_matrix_logarithm_function (m: Natural; n: Natural; data: Vector) return Vector is
    result : Vector (0 .. m * n - 1) := (others => 0.0);
    value : Long_Float;
    answer : Long_Float;
  begin
    if m = 0 or else n = 0 or else data'First /= 0 or else data'Length /= m * n then raise Constraint_Error with "Invalid matrix_logarithm_function dimensions"; end if;
    for i in 0 .. m - 1 loop
      for j in 0 .. n - 1 loop
        value := data((i) * n + j);
        if not (value > 0.0) then raise Constraint_Error with "matrix_logarithm_function"; end if;
        answer := log(value);
        result((i) * n + j) := answer;
      end loop;
    end loop;
    return result;
  end accelerator_matrix_logarithm_function;

  function accelerator_matrix_mean_function (m: Natural; n: Natural; q: Natural; data: Vector) return Vector is
    result : Vector (0 .. m * n - 1) := (others => 0.0);
    total : Long_Float;
  begin
    if m = 0 or else n = 0 or else q = 0 or else data'First /= 0 or else data'Length /= m * n * q then raise Constraint_Error with "Invalid matrix_mean_function dimensions"; end if;
    for i in 0 .. m - 1 loop
      for j in 0 .. n - 1 loop
        total := 0.0;
        for z in 0 .. q - 1 loop
          total := total + data(((i) * n + j) * q + z);
        end loop;
        result((i) * n + j) := total / Long_Float (q);
      end loop;
    end loop;
    return result;
  end accelerator_matrix_mean_function;

  function accelerator_matrix_deviation_function (m: Natural; n: Natural; q: Natural; data: Vector; mean: Vector) return Vector is
    result : Vector (0 .. m * n - 1) := (others => 0.0);
    total : Long_Float;
    diff : Long_Float;
  begin
    if m = 0 or else n = 0 or else q = 0 or else data'First /= 0 or else data'Length /= m * n * q or else mean'First /= 0 or else mean'Length /= m * n then raise Constraint_Error with "Invalid matrix_deviation_function dimensions"; end if;
    for i in 0 .. m - 1 loop
      for j in 0 .. n - 1 loop
        total := 0.0;
        for z in 0 .. q - 1 loop
          diff := data(((i) * n + j) * q + z) - mean((i) * n + j);
          total := total + (diff * diff);
        end loop;
        result((i) * n + j) := sqrt((total / Long_Float (q)));
      end loop;
    end loop;
    return result;
  end accelerator_matrix_deviation_function;
end accelerator_matrix_math;
