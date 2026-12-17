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

package body accelerator_matrix_algebra is
  function accelerator_matrix_multiplication (m: Natural; n: Natural; q: Natural; data: Vector) return Vector is
    result : Vector (0 .. m * n - 1) := (others => 0.0);
    total : Long_Float;
  begin
    if m = 0 or else n = 0 or else q = 0 or else data'First /= 0 or else data'Length /= m * n * q then raise Constraint_Error with "Invalid matrix_multiplication dimensions"; end if;
    for i in 0 .. m - 1 loop
      for j in 0 .. n - 1 loop
        total := 1.0;
        for z in 0 .. q - 1 loop
          total := total * data(((i) * n + j) * q + z);
        end loop;
        result((i) * n + j) := total;
      end loop;
    end loop;
    return result;
  end accelerator_matrix_multiplication;

  function accelerator_matrix_summation (m: Natural; n: Natural; q: Natural; data: Vector) return Vector is
    result : Vector (0 .. m * n - 1) := (others => 0.0);
    total : Long_Float;
  begin
    if m = 0 or else n = 0 or else q = 0 or else data'First /= 0 or else data'Length /= m * n * q then raise Constraint_Error with "Invalid matrix_summation dimensions"; end if;
    for i in 0 .. m - 1 loop
      for j in 0 .. n - 1 loop
        total := 0.0;
        for z in 0 .. q - 1 loop
          total := total + data(((i) * n + j) * q + z);
        end loop;
        result((i) * n + j) := total;
      end loop;
    end loop;
    return result;
  end accelerator_matrix_summation;

  function accelerator_matrix_convolution (m: Natural; n: Natural; left: Vector; right: Vector) return Vector is
    result : Vector (0 .. m * n - 1) := (others => 0.0);
    total : Long_Float;
  begin
    if m = 0 or else n = 0 or else left'First /= 0 or else left'Length /= m * n or else right'First /= 0 or else right'Length /= m * n then raise Constraint_Error with "Invalid matrix_convolution dimensions"; end if;
    for i in 0 .. m - 1 loop
      for j in 0 .. n - 1 loop
        total := 0.0;
        for ui in 0 .. (i + 1) - 1 loop
          for uj in 0 .. (j + 1) - 1 loop
            total := total + (left((ui) * n + uj) * right(((i - ui)) * n + (j - uj)));
          end loop;
        end loop;
        result((i) * n + j) := total;
      end loop;
    end loop;
    return result;
  end accelerator_matrix_convolution;

  function accelerator_matrix_integration (m: Natural; n: Natural; data: Vector; step: Long_Float) return Vector is
    result : Vector (0 .. m * n - 1) := (others => 0.0);
    total : Long_Float;
  begin
    if m = 0 or else n = 0 or else data'First /= 0 or else data'Length /= m * n then raise Constraint_Error with "Invalid matrix_integration dimensions"; end if;
    total := 0.0;
    for i in 0 .. m - 1 loop
      for j in 0 .. n - 1 loop
        total := total + (data((i) * n + j) * step);
        result((i) * n + j) := total;
      end loop;
    end loop;
    return result;
  end accelerator_matrix_integration;

  function accelerator_matrix_differentiation (m: Natural; n: Natural; data: Vector; step0: Long_Float; step1: Long_Float; axis: Natural) return Vector is
    result : Vector (0 .. m * n - 1) := (others => 0.0);
  begin
    if m = 0 or else n = 0 or else data'First /= 0 or else data'Length /= m * n then raise Constraint_Error with "Invalid matrix_differentiation dimensions"; end if;
    if not (axis < 2) then raise Constraint_Error with "matrix_differentiation"; end if;
    for i in 0 .. m - 1 loop
      for j in 0 .. n - 1 loop
        if axis = 0 then
          if not (step0 /= 0.0) then raise Constraint_Error with "matrix_differentiation"; end if;
          if i > 0 then
            result((i) * n + j) := (data((i) * n + j) - data(((i - 1)) * n + j)) / step0;
          end if;
        end if;
        if axis = 1 then
          if not (step1 /= 0.0) then raise Constraint_Error with "matrix_differentiation"; end if;
          if j > 0 then
            result((i) * n + j) := (data((i) * n + j) - data((i) * n + (j - 1))) / step1;
          end if;
        end if;
      end loop;
    end loop;
    return result;
  end accelerator_matrix_differentiation;

  function accelerator_matrix_softmax (m: Natural; n: Natural; data: Vector) return Vector is
    result : Vector (0 .. m * n - 1) := (others => 0.0);
    peak : Long_Float;
    total : Long_Float;
  begin
    if m = 0 or else n = 0 or else data'First /= 0 or else data'Length /= m * n then raise Constraint_Error with "Invalid matrix_softmax dimensions"; end if;
    peak := data((0) * n + 0);
    total := 0.0;
    for i in 0 .. m - 1 loop
      for j in 0 .. n - 1 loop
        if data((i) * n + j) > peak then
          total := total * exp((peak - data((i) * n + j)));
          peak := data((i) * n + j);
        end if;
        result((i) * n + j) := exp((data((i) * n + j) - peak));
        total := total + result((i) * n + j);
        result((i) * n + j) := result((i) * n + j) / total;
      end loop;
    end loop;
    return result;
  end accelerator_matrix_softmax;

  function accelerator_matrix_transpose (m: Natural; n: Natural; data: Vector) return Vector is
    result : Vector (0 .. n * m - 1) := (others => 0.0);
  begin
    if m = 0 or else n = 0 or else data'First /= 0 or else data'Length /= m * n then raise Constraint_Error with "Invalid matrix_transpose dimensions"; end if;
    for i in 0 .. m - 1 loop
      for j in 0 .. n - 1 loop
        result((j) * m + i) := data((i) * n + j);
      end loop;
    end loop;
    return result;
  end accelerator_matrix_transpose;

  function accelerator_matrix_product (m: Natural; n: Natural; p: Natural; left: Vector; right: Vector) return Vector is
    result : Vector (0 .. m * p - 1) := (others => 0.0);
    total : Long_Float;
  begin
    if m = 0 or else n = 0 or else p = 0 or else left'First /= 0 or else left'Length /= m * n or else right'First /= 0 or else right'Length /= n * p then raise Constraint_Error with "Invalid matrix_product dimensions"; end if;
    for i in 0 .. m - 1 loop
      for j in 0 .. p - 1 loop
        total := 0.0;
        for k in 0 .. n - 1 loop
          total := total + (left((i) * n + k) * right((k) * p + j));
        end loop;
        result((i) * p + j) := total;
      end loop;
    end loop;
    return result;
  end accelerator_matrix_product;

  function accelerator_matrix_inverse (n: Natural; data: Vector) return Vector is
    work : Vector (0 .. n * n - 1) := (others => 0.0);
    result : Vector (0 .. n * n - 1) := (others => 0.0);
    pivot : Natural;
    divisor : Long_Float;
    swap : Long_Float;
    factor : Long_Float;
  begin
    if n = 0 or else data'First /= 0 or else data'Length /= n * n then raise Constraint_Error with "Invalid matrix_inverse dimensions"; end if;
    for i in 0 .. n - 1 loop
      for j in 0 .. n - 1 loop
        work((i) * n + j) := data((i) * n + j);
      end loop;
      result((i) * n + i) := 1.0;
    end loop;
    for i in 0 .. n - 1 loop
      pivot := i;
      for j in (i + 1) .. n - 1 loop
        if (abs work((j) * n + i)) > (abs work((pivot) * n + i)) then
          pivot := j;
        end if;
      end loop;
      divisor := work((pivot) * n + i);
      if not (divisor /= 0.0) then raise Constraint_Error with "matrix_inverse"; end if;
      for k in 0 .. n - 1 loop
        swap := work((i) * n + k);
        work((i) * n + k) := work((pivot) * n + k);
        work((pivot) * n + k) := swap;
        swap := result((i) * n + k);
        result((i) * n + k) := result((pivot) * n + k);
        result((pivot) * n + k) := swap;
        work((i) * n + k) := work((i) * n + k) / divisor;
        result((i) * n + k) := result((i) * n + k) / divisor;
      end loop;
      for j in 0 .. n - 1 loop
        if j /= i then
          factor := work((j) * n + i);
          for k in 0 .. n - 1 loop
            work((j) * n + k) := work((j) * n + k) - (factor * work((i) * n + k));
            result((j) * n + k) := result((j) * n + k) - (factor * result((i) * n + k));
          end loop;
        end if;
      end loop;
    end loop;
    return result;
  end accelerator_matrix_inverse;

  function accelerator_transpose_vector_product (m: Natural; n: Natural; left: Vector; right: Vector) return Vector is
    result : Vector (0 .. m * n - 1) := (others => 0.0);
  begin
    if m = 0 or else n = 0 or else left'First /= 0 or else left'Length /= m or else right'First /= 0 or else right'Length /= n then raise Constraint_Error with "Invalid transpose_vector_product dimensions"; end if;
    for i in 0 .. m - 1 loop
      for j in 0 .. n - 1 loop
        result((i) * n + j) := left(i) * right(j);
      end loop;
    end loop;
    return result;
  end accelerator_transpose_vector_product;

  function accelerator_matrix_vector_product (m: Natural; n: Natural; weights: Vector; data: Vector) return Vector is
    result : Vector (0 .. m - 1) := (others => 0.0);
    total : Long_Float;
  begin
    if m = 0 or else n = 0 or else weights'First /= 0 or else weights'Length /= m * n or else data'First /= 0 or else data'Length /= n then raise Constraint_Error with "Invalid matrix_vector_product dimensions"; end if;
    for i in 0 .. m - 1 loop
      total := 0.0;
      for j in 0 .. n - 1 loop
        total := total + (weights((i) * n + j) * data(j));
      end loop;
      result(i) := total;
    end loop;
    return result;
  end accelerator_matrix_vector_product;

  function accelerator_matrix_vector_convolution (m: Natural; n: Natural; weights: Vector; data: Vector) return Vector is
    result : Vector (0 .. m - 1) := (others => 0.0);
    total : Long_Float;
  begin
    if m = 0 or else n = 0 or else weights'First /= 0 or else weights'Length /= m * n or else data'First /= 0 or else data'Length /= n then raise Constraint_Error with "Invalid matrix_vector_convolution dimensions"; end if;
    for i in 0 .. m - 1 loop
      total := 0.0;
      for j in 0 .. n - 1 loop
        for k in 0 .. (i + 1) - 1 loop
          for l in 0 .. (j + 1) - 1 loop
            total := total + (weights((k) * n + l) * data((j - l)));
          end loop;
        end loop;
      end loop;
      result(i) := total;
    end loop;
    return result;
  end accelerator_matrix_vector_convolution;
end accelerator_matrix_algebra;
