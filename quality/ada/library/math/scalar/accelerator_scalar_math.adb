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

package body accelerator_scalar_math is
  function accelerator_scalar_logistic_function (data: Long_Float) return Long_Float is
    result : Long_Float;
    value : Long_Float;
    decay : Long_Float;
    answer : Long_Float;
  begin
    value := data;
    decay := exp((-(abs value)));
    if value < 0.0 then
      answer := decay / (1.0 + decay);
    else
      answer := 1.0 / (1.0 + decay);
    end if;
    result := answer;
    return result;
  end accelerator_scalar_logistic_function;

  function accelerator_scalar_oneplus_function (data: Long_Float) return Long_Float is
    result : Long_Float;
    value : Long_Float;
    answer : Long_Float;
  begin
    value := data;
    answer := 1.0 + log((1.0 + exp((-(abs value)))));
    if value > 0.0 then
      answer := answer + value;
    end if;
    result := answer;
    return result;
  end accelerator_scalar_oneplus_function;

  function accelerator_scalar_cosh_function (data: Long_Float) return Long_Float is
    result : Long_Float;
    value : Long_Float;
    answer : Long_Float;
  begin
    value := data;
    answer := cosh(value);
    result := answer;
    return result;
  end accelerator_scalar_cosh_function;

  function accelerator_scalar_sinh_function (data: Long_Float) return Long_Float is
    result : Long_Float;
    value : Long_Float;
    answer : Long_Float;
  begin
    value := data;
    answer := sinh(value);
    result := answer;
    return result;
  end accelerator_scalar_sinh_function;

  function accelerator_scalar_tanh_function (data: Long_Float) return Long_Float is
    result : Long_Float;
    value : Long_Float;
    answer : Long_Float;
  begin
    value := data;
    answer := tanh(value);
    result := answer;
    return result;
  end accelerator_scalar_tanh_function;

  function accelerator_scalar_exponentiator_function (data: Long_Float) return Long_Float is
    result : Long_Float;
    value : Long_Float;
    answer : Long_Float;
  begin
    value := data;
    answer := exp(value);
    result := answer;
    return result;
  end accelerator_scalar_exponentiator_function;

  function accelerator_scalar_logarithm_function (data: Long_Float) return Long_Float is
    result : Long_Float;
    value : Long_Float;
    answer : Long_Float;
  begin
    value := data;
    if not (value > 0.0) then raise Constraint_Error with "scalar_logarithm_function"; end if;
    answer := log(value);
    result := answer;
    return result;
  end accelerator_scalar_logarithm_function;

  function accelerator_scalar_mean_function (q: Natural; data: Vector) return Long_Float is
    result : Long_Float;
    total : Long_Float;
  begin
    if q = 0 or else data'First /= 0 or else data'Length /= q then raise Constraint_Error with "Invalid scalar_mean_function dimensions"; end if;
    total := 0.0;
    for z in 0 .. q - 1 loop
      total := total + data(z);
    end loop;
    result := total / Long_Float (q);
    return result;
  end accelerator_scalar_mean_function;

  function accelerator_scalar_deviation_function (q: Natural; data: Vector; mean: Long_Float) return Long_Float is
    result : Long_Float;
    total : Long_Float;
    diff : Long_Float;
  begin
    if q = 0 or else data'First /= 0 or else data'Length /= q then raise Constraint_Error with "Invalid scalar_deviation_function dimensions"; end if;
    total := 0.0;
    for z in 0 .. q - 1 loop
      diff := data(z) - mean;
      total := total + (diff * diff);
    end loop;
    result := sqrt((total / Long_Float (q)));
    return result;
  end accelerator_scalar_deviation_function;
end accelerator_scalar_math;
