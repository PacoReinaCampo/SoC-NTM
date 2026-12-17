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

package body accelerator_vector_algebra is
  function accelerator_vector_multiplication (n: Natural; q: Natural; data: Vector) return Vector is
    result : Vector (0 .. n - 1) := (others => 0.0);
    total : Long_Float;
  begin
    if n = 0 or else q = 0 or else data'First /= 0 or else data'Length /= n * q then raise Constraint_Error with "Invalid vector_multiplication dimensions"; end if;
    for i in 0 .. n - 1 loop
      total := 1.0;
      for z in 0 .. q - 1 loop
        total := total * data((i) * q + z);
      end loop;
      result(i) := total;
    end loop;
    return result;
  end accelerator_vector_multiplication;

  function accelerator_vector_summation (n: Natural; q: Natural; data: Vector) return Vector is
    result : Vector (0 .. n - 1) := (others => 0.0);
    total : Long_Float;
  begin
    if n = 0 or else q = 0 or else data'First /= 0 or else data'Length /= n * q then raise Constraint_Error with "Invalid vector_summation dimensions"; end if;
    for i in 0 .. n - 1 loop
      total := 0.0;
      for z in 0 .. q - 1 loop
        total := total + data((i) * q + z);
      end loop;
      result(i) := total;
    end loop;
    return result;
  end accelerator_vector_summation;

  function accelerator_vector_convolution (n: Natural; left: Vector; right: Vector) return Vector is
    result : Vector (0 .. n - 1) := (others => 0.0);
    total : Long_Float;
  begin
    if n = 0 or else left'First /= 0 or else left'Length /= n or else right'First /= 0 or else right'Length /= n then raise Constraint_Error with "Invalid vector_convolution dimensions"; end if;
    for i in 0 .. n - 1 loop
      total := 0.0;
      for ui in 0 .. (i + 1) - 1 loop
        total := total + (left(ui) * right((i - ui)));
      end loop;
      result(i) := total;
    end loop;
    return result;
  end accelerator_vector_convolution;

  function accelerator_vector_integration (n: Natural; data: Vector; step: Long_Float) return Vector is
    result : Vector (0 .. n - 1) := (others => 0.0);
    total : Long_Float;
  begin
    if n = 0 or else data'First /= 0 or else data'Length /= n then raise Constraint_Error with "Invalid vector_integration dimensions"; end if;
    total := 0.0;
    for i in 0 .. n - 1 loop
      total := total + (data(i) * step);
      result(i) := total;
    end loop;
    return result;
  end accelerator_vector_integration;

  function accelerator_vector_differentiation (n: Natural; data: Vector; step0: Long_Float) return Vector is
    result : Vector (0 .. n - 1) := (others => 0.0);
  begin
    if n = 0 or else data'First /= 0 or else data'Length /= n then raise Constraint_Error with "Invalid vector_differentiation dimensions"; end if;
    for i in 0 .. n - 1 loop
      if not (step0 /= 0.0) then raise Constraint_Error with "vector_differentiation"; end if;
      if i > 0 then
        result(i) := (data(i) - data((i - 1))) / step0;
      end if;
    end loop;
    return result;
  end accelerator_vector_differentiation;

  function accelerator_vector_softmax (n: Natural; data: Vector) return Vector is
    result : Vector (0 .. n - 1) := (others => 0.0);
    peak : Long_Float;
    total : Long_Float;
  begin
    if n = 0 or else data'First /= 0 or else data'Length /= n then raise Constraint_Error with "Invalid vector_softmax dimensions"; end if;
    peak := data(0);
    total := 0.0;
    for i in 0 .. n - 1 loop
      if data(i) > peak then
        total := total * exp((peak - data(i)));
        peak := data(i);
      end if;
      result(i) := exp((data(i) - peak));
      total := total + result(i);
      result(i) := result(i) / total;
    end loop;
    return result;
  end accelerator_vector_softmax;

  function accelerator_dot_product (n: Natural; left: Vector; right: Vector) return Long_Float is
    result : Long_Float;
  begin
    if n = 0 or else left'First /= 0 or else left'Length /= n or else right'First /= 0 or else right'Length /= n then raise Constraint_Error with "Invalid dot_product dimensions"; end if;
    result := 0.0;
    for i in 0 .. n - 1 loop
      result := result + (left(i) * right(i));
    end loop;
    return result;
  end accelerator_dot_product;

  function accelerator_vector_module (n: Natural; data: Vector) return Long_Float is
    result : Long_Float;
    total : Long_Float;
  begin
    if n = 0 or else data'First /= 0 or else data'Length /= n then raise Constraint_Error with "Invalid vector_module dimensions"; end if;
    total := 0.0;
    for i in 0 .. n - 1 loop
      total := total + (data(i) * data(i));
    end loop;
    result := sqrt(total);
    return result;
  end accelerator_vector_module;

  function accelerator_vector_cosine_similarity (n: Natural; left: Vector; right: Vector) return Long_Float is
    result : Long_Float;
    dot : Long_Float;
    aa : Long_Float;
    bb : Long_Float;
  begin
    if n = 0 or else left'First /= 0 or else left'Length /= n or else right'First /= 0 or else right'Length /= n then raise Constraint_Error with "Invalid vector_cosine_similarity dimensions"; end if;
    dot := 0.0;
    aa := 0.0;
    bb := 0.0;
    for i in 0 .. n - 1 loop
      dot := dot + (left(i) * right(i));
      aa := aa + (left(i) * left(i));
      bb := bb + (right(i) * right(i));
    end loop;
    result := 0.0;
    if (aa > 0.0 and then bb > 0.0) then
      result := (dot / sqrt(aa)) / sqrt(bb);
    end if;
    return result;
  end accelerator_vector_cosine_similarity;
end accelerator_vector_algebra;
