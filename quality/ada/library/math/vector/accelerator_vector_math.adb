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

package body accelerator_vector_math is
  function accelerator_vector_logistic_function (n: Natural; data: Vector) return Vector is
    result : Vector (0 .. n - 1) := (others => 0.0);
    value : Long_Float;
    decay : Long_Float;
    answer : Long_Float;
  begin
    if n = 0 or else data'First /= 0 or else data'Length /= n then raise Constraint_Error with "Invalid vector_logistic_function dimensions"; end if;
    for i in 0 .. n - 1 loop
      value := data(i);
      decay := exp((-(abs value)));
      if value < 0.0 then
        answer := decay / (1.0 + decay);
      else
        answer := 1.0 / (1.0 + decay);
      end if;
      result(i) := answer;
    end loop;
    return result;
  end accelerator_vector_logistic_function;

  function accelerator_vector_oneplus_function (n: Natural; data: Vector) return Vector is
    result : Vector (0 .. n - 1) := (others => 0.0);
    value : Long_Float;
    answer : Long_Float;
  begin
    if n = 0 or else data'First /= 0 or else data'Length /= n then raise Constraint_Error with "Invalid vector_oneplus_function dimensions"; end if;
    for i in 0 .. n - 1 loop
      value := data(i);
      answer := 1.0 + log((1.0 + exp((-(abs value)))));
      if value > 0.0 then
        answer := answer + value;
      end if;
      result(i) := answer;
    end loop;
    return result;
  end accelerator_vector_oneplus_function;

  function accelerator_vector_cosh_function (n: Natural; data: Vector) return Vector is
    result : Vector (0 .. n - 1) := (others => 0.0);
    value : Long_Float;
    answer : Long_Float;
  begin
    if n = 0 or else data'First /= 0 or else data'Length /= n then raise Constraint_Error with "Invalid vector_cosh_function dimensions"; end if;
    for i in 0 .. n - 1 loop
      value := data(i);
      answer := cosh(value);
      result(i) := answer;
    end loop;
    return result;
  end accelerator_vector_cosh_function;

  function accelerator_vector_sinh_function (n: Natural; data: Vector) return Vector is
    result : Vector (0 .. n - 1) := (others => 0.0);
    value : Long_Float;
    answer : Long_Float;
  begin
    if n = 0 or else data'First /= 0 or else data'Length /= n then raise Constraint_Error with "Invalid vector_sinh_function dimensions"; end if;
    for i in 0 .. n - 1 loop
      value := data(i);
      answer := sinh(value);
      result(i) := answer;
    end loop;
    return result;
  end accelerator_vector_sinh_function;

  function accelerator_vector_tanh_function (n: Natural; data: Vector) return Vector is
    result : Vector (0 .. n - 1) := (others => 0.0);
    value : Long_Float;
    answer : Long_Float;
  begin
    if n = 0 or else data'First /= 0 or else data'Length /= n then raise Constraint_Error with "Invalid vector_tanh_function dimensions"; end if;
    for i in 0 .. n - 1 loop
      value := data(i);
      answer := tanh(value);
      result(i) := answer;
    end loop;
    return result;
  end accelerator_vector_tanh_function;

  function accelerator_vector_exponentiator_function (n: Natural; data: Vector) return Vector is
    result : Vector (0 .. n - 1) := (others => 0.0);
    value : Long_Float;
    answer : Long_Float;
  begin
    if n = 0 or else data'First /= 0 or else data'Length /= n then raise Constraint_Error with "Invalid vector_exponentiator_function dimensions"; end if;
    for i in 0 .. n - 1 loop
      value := data(i);
      answer := exp(value);
      result(i) := answer;
    end loop;
    return result;
  end accelerator_vector_exponentiator_function;

  function accelerator_vector_logarithm_function (n: Natural; data: Vector) return Vector is
    result : Vector (0 .. n - 1) := (others => 0.0);
    value : Long_Float;
    answer : Long_Float;
  begin
    if n = 0 or else data'First /= 0 or else data'Length /= n then raise Constraint_Error with "Invalid vector_logarithm_function dimensions"; end if;
    for i in 0 .. n - 1 loop
      value := data(i);
      if not (value > 0.0) then raise Constraint_Error with "vector_logarithm_function"; end if;
      answer := log(value);
      result(i) := answer;
    end loop;
    return result;
  end accelerator_vector_logarithm_function;

  function accelerator_vector_mean_function (n: Natural; q: Natural; data: Vector) return Vector is
    result : Vector (0 .. n - 1) := (others => 0.0);
    total : Long_Float;
  begin
    if n = 0 or else q = 0 or else data'First /= 0 or else data'Length /= n * q then raise Constraint_Error with "Invalid vector_mean_function dimensions"; end if;
    for i in 0 .. n - 1 loop
      total := 0.0;
      for z in 0 .. q - 1 loop
        total := total + data((i) * q + z);
      end loop;
      result(i) := total / Long_Float (q);
    end loop;
    return result;
  end accelerator_vector_mean_function;

  function accelerator_vector_deviation_function (n: Natural; q: Natural; data: Vector; mean: Vector) return Vector is
    result : Vector (0 .. n - 1) := (others => 0.0);
    total : Long_Float;
    diff : Long_Float;
  begin
    if n = 0 or else q = 0 or else data'First /= 0 or else data'Length /= n * q or else mean'First /= 0 or else mean'Length /= n then raise Constraint_Error with "Invalid vector_deviation_function dimensions"; end if;
    for i in 0 .. n - 1 loop
      total := 0.0;
      for z in 0 .. q - 1 loop
        diff := data((i) * q + z) - mean(i);
        total := total + (diff * diff);
      end loop;
      result(i) := sqrt((total / Long_Float (q)));
    end loop;
    return result;
  end accelerator_vector_deviation_function;
end accelerator_vector_math;
