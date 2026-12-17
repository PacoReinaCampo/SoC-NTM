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

package body accelerator_tensor_algebra is
  function accelerator_tensor_multiplication (b: Natural; m: Natural; n: Natural; q: Natural; data: Vector) return Vector is
    result : Vector (0 .. b * m * n - 1) := (others => 0.0);
    total : Long_Float;
  begin
    if b = 0 or else m = 0 or else n = 0 or else q = 0 or else data'First /= 0 or else data'Length /= b * m * n * q then raise Constraint_Error with "Invalid tensor_multiplication dimensions"; end if;
    for i in 0 .. b - 1 loop
      for j in 0 .. m - 1 loop
        for k in 0 .. n - 1 loop
          total := 1.0;
          for z in 0 .. q - 1 loop
            total := total * data((((i) * m + j) * n + k) * q + z);
          end loop;
          result(((i) * m + j) * n + k) := total;
        end loop;
      end loop;
    end loop;
    return result;
  end accelerator_tensor_multiplication;

  function accelerator_tensor_summation (b: Natural; m: Natural; n: Natural; q: Natural; data: Vector) return Vector is
    result : Vector (0 .. b * m * n - 1) := (others => 0.0);
    total : Long_Float;
  begin
    if b = 0 or else m = 0 or else n = 0 or else q = 0 or else data'First /= 0 or else data'Length /= b * m * n * q then raise Constraint_Error with "Invalid tensor_summation dimensions"; end if;
    for i in 0 .. b - 1 loop
      for j in 0 .. m - 1 loop
        for k in 0 .. n - 1 loop
          total := 0.0;
          for z in 0 .. q - 1 loop
            total := total + data((((i) * m + j) * n + k) * q + z);
          end loop;
          result(((i) * m + j) * n + k) := total;
        end loop;
      end loop;
    end loop;
    return result;
  end accelerator_tensor_summation;

  function accelerator_tensor_convolution (b: Natural; m: Natural; n: Natural; left: Vector; right: Vector) return Vector is
    result : Vector (0 .. b * m * n - 1) := (others => 0.0);
    total : Long_Float;
  begin
    if b = 0 or else m = 0 or else n = 0 or else left'First /= 0 or else left'Length /= b * m * n or else right'First /= 0 or else right'Length /= b * m * n then raise Constraint_Error with "Invalid tensor_convolution dimensions"; end if;
    for i in 0 .. b - 1 loop
      for j in 0 .. m - 1 loop
        for k in 0 .. n - 1 loop
          total := 0.0;
          for ui in 0 .. (i + 1) - 1 loop
            for uj in 0 .. (j + 1) - 1 loop
              for uk in 0 .. (k + 1) - 1 loop
                total := total + (left(((ui) * m + uj) * n + uk) * right((((i - ui)) * m + (j - uj)) * n + (k - uk)));
              end loop;
            end loop;
          end loop;
          result(((i) * m + j) * n + k) := total;
        end loop;
      end loop;
    end loop;
    return result;
  end accelerator_tensor_convolution;

  function accelerator_tensor_integration (b: Natural; m: Natural; n: Natural; data: Vector; step: Long_Float) return Vector is
    result : Vector (0 .. b * m * n - 1) := (others => 0.0);
    total : Long_Float;
  begin
    if b = 0 or else m = 0 or else n = 0 or else data'First /= 0 or else data'Length /= b * m * n then raise Constraint_Error with "Invalid tensor_integration dimensions"; end if;
    total := 0.0;
    for i in 0 .. b - 1 loop
      for j in 0 .. m - 1 loop
        for k in 0 .. n - 1 loop
          total := total + (data(((i) * m + j) * n + k) * step);
          result(((i) * m + j) * n + k) := total;
        end loop;
      end loop;
    end loop;
    return result;
  end accelerator_tensor_integration;

  function accelerator_tensor_differentiation (b: Natural; m: Natural; n: Natural; data: Vector; step0: Long_Float; step1: Long_Float; step2: Long_Float; axis: Natural) return Vector is
    result : Vector (0 .. b * m * n - 1) := (others => 0.0);
  begin
    if b = 0 or else m = 0 or else n = 0 or else data'First /= 0 or else data'Length /= b * m * n then raise Constraint_Error with "Invalid tensor_differentiation dimensions"; end if;
    if not (axis < 3) then raise Constraint_Error with "tensor_differentiation"; end if;
    for i in 0 .. b - 1 loop
      for j in 0 .. m - 1 loop
        for k in 0 .. n - 1 loop
          if axis = 0 then
            if not (step0 /= 0.0) then raise Constraint_Error with "tensor_differentiation"; end if;
            if i > 0 then
              result(((i) * m + j) * n + k) := (data(((i) * m + j) * n + k) - data((((i - 1)) * m + j) * n + k)) / step0;
            end if;
          end if;
          if axis = 1 then
            if not (step1 /= 0.0) then raise Constraint_Error with "tensor_differentiation"; end if;
            if j > 0 then
              result(((i) * m + j) * n + k) := (data(((i) * m + j) * n + k) - data(((i) * m + (j - 1)) * n + k)) / step1;
            end if;
          end if;
          if axis = 2 then
            if not (step2 /= 0.0) then raise Constraint_Error with "tensor_differentiation"; end if;
            if k > 0 then
              result(((i) * m + j) * n + k) := (data(((i) * m + j) * n + k) - data(((i) * m + j) * n + (k - 1))) / step2;
            end if;
          end if;
        end loop;
      end loop;
    end loop;
    return result;
  end accelerator_tensor_differentiation;

  function accelerator_tensor_softmax (b: Natural; m: Natural; n: Natural; data: Vector) return Vector is
    result : Vector (0 .. b * m * n - 1) := (others => 0.0);
    peak : Long_Float;
    total : Long_Float;
  begin
    if b = 0 or else m = 0 or else n = 0 or else data'First /= 0 or else data'Length /= b * m * n then raise Constraint_Error with "Invalid tensor_softmax dimensions"; end if;
    peak := data(((0) * m + 0) * n + 0);
    total := 0.0;
    for i in 0 .. b - 1 loop
      for j in 0 .. m - 1 loop
        for k in 0 .. n - 1 loop
          if data(((i) * m + j) * n + k) > peak then
            total := total * exp((peak - data(((i) * m + j) * n + k)));
            peak := data(((i) * m + j) * n + k);
          end if;
          result(((i) * m + j) * n + k) := exp((data(((i) * m + j) * n + k) - peak));
          total := total + result(((i) * m + j) * n + k);
          result(((i) * m + j) * n + k) := result(((i) * m + j) * n + k) / total;
        end loop;
      end loop;
    end loop;
    return result;
  end accelerator_tensor_softmax;

  function accelerator_tensor_transpose (b: Natural; m: Natural; n: Natural; data: Vector) return Vector is
    result : Vector (0 .. b * n * m - 1) := (others => 0.0);
  begin
    if b = 0 or else m = 0 or else n = 0 or else data'First /= 0 or else data'Length /= b * m * n then raise Constraint_Error with "Invalid tensor_transpose dimensions"; end if;
    for z in 0 .. b - 1 loop
      for i in 0 .. m - 1 loop
        for j in 0 .. n - 1 loop
          result(((z) * n + j) * m + i) := data(((z) * m + i) * n + j);
        end loop;
      end loop;
    end loop;
    return result;
  end accelerator_tensor_transpose;

  function accelerator_tensor_product (b: Natural; m: Natural; n: Natural; p: Natural; left: Vector; right: Vector) return Vector is
    result : Vector (0 .. b * m * p - 1) := (others => 0.0);
    total : Long_Float;
  begin
    if b = 0 or else m = 0 or else n = 0 or else p = 0 or else left'First /= 0 or else left'Length /= b * m * n or else right'First /= 0 or else right'Length /= b * n * p then raise Constraint_Error with "Invalid tensor_product dimensions"; end if;
    for z in 0 .. b - 1 loop
      for i in 0 .. m - 1 loop
        for j in 0 .. p - 1 loop
          total := 0.0;
          for k in 0 .. n - 1 loop
            total := total + (left(((z) * m + i) * n + k) * right(((z) * n + k) * p + j));
          end loop;
          result(((z) * m + i) * p + j) := total;
        end loop;
      end loop;
    end loop;
    return result;
  end accelerator_tensor_product;

  function accelerator_tensor_inverse (b: Natural; n: Natural; data: Vector) return Vector is
    work : Vector (0 .. n * n - 1) := (others => 0.0);
    result : Vector (0 .. b * n * n - 1) := (others => 0.0);
    pivot : Natural;
    divisor : Long_Float;
    swap : Long_Float;
    factor : Long_Float;
  begin
    if b = 0 or else n = 0 or else data'First /= 0 or else data'Length /= b * n * n then raise Constraint_Error with "Invalid tensor_inverse dimensions"; end if;
    for z in 0 .. b - 1 loop
      for i in 0 .. n - 1 loop
        for j in 0 .. n - 1 loop
          work((i) * n + j) := data(((z) * n + i) * n + j);
        end loop;
        result(((z) * n + i) * n + i) := 1.0;
      end loop;
      for i in 0 .. n - 1 loop
        pivot := i;
        for j in (i + 1) .. n - 1 loop
          if (abs work((j) * n + i)) > (abs work((pivot) * n + i)) then
            pivot := j;
          end if;
        end loop;
        divisor := work((pivot) * n + i);
        if not (divisor /= 0.0) then raise Constraint_Error with "tensor_inverse"; end if;
        for k in 0 .. n - 1 loop
          swap := work((i) * n + k);
          work((i) * n + k) := work((pivot) * n + k);
          work((pivot) * n + k) := swap;
          swap := result(((z) * n + i) * n + k);
          result(((z) * n + i) * n + k) := result(((z) * n + pivot) * n + k);
          result(((z) * n + pivot) * n + k) := swap;
          work((i) * n + k) := work((i) * n + k) / divisor;
          result(((z) * n + i) * n + k) := result(((z) * n + i) * n + k) / divisor;
        end loop;
        for j in 0 .. n - 1 loop
          if j /= i then
            factor := work((j) * n + i);
            for k in 0 .. n - 1 loop
              work((j) * n + k) := work((j) * n + k) - (factor * work((i) * n + k));
              result(((z) * n + j) * n + k) := result(((z) * n + j) * n + k) - (factor * result(((z) * n + i) * n + k));
            end loop;
          end if;
        end loop;
      end loop;
    end loop;
    return result;
  end accelerator_tensor_inverse;

  function accelerator_tensor_matrix_product (b: Natural; m: Natural; n: Natural; weights: Vector; data: Vector) return Vector is
    result : Vector (0 .. b * m - 1) := (others => 0.0);
    total : Long_Float;
  begin
    if b = 0 or else m = 0 or else n = 0 or else weights'First /= 0 or else weights'Length /= b * m * n or else data'First /= 0 or else data'Length /= b * n then raise Constraint_Error with "Invalid tensor_matrix_product dimensions"; end if;
    for i in 0 .. b - 1 loop
      for j in 0 .. m - 1 loop
        total := 0.0;
        for k in 0 .. n - 1 loop
          total := total + (weights(((i) * m + j) * n + k) * data((i) * n + k));
        end loop;
        result((i) * m + j) := total;
      end loop;
    end loop;
    return result;
  end accelerator_tensor_matrix_product;

  function accelerator_tensor_matrix_convolution (b: Natural; m: Natural; n: Natural; weights: Vector; data: Vector) return Vector is
    result : Vector (0 .. b * m - 1) := (others => 0.0);
    total : Long_Float;
  begin
    if b = 0 or else m = 0 or else n = 0 or else weights'First /= 0 or else weights'Length /= b * m * n or else data'First /= 0 or else data'Length /= b * m then raise Constraint_Error with "Invalid tensor_matrix_convolution dimensions"; end if;
    for i in 0 .. b - 1 loop
      for j in 0 .. m - 1 loop
        total := 0.0;
        for k in 0 .. n - 1 loop
          for l in 0 .. (i + 1) - 1 loop
            for u in 0 .. (j + 1) - 1 loop
              for v in 0 .. (k + 1) - 1 loop
                total := total + (weights(((l) * m + u) * n + v) * data(((i - l)) * m + (j - u)));
              end loop;
            end loop;
          end loop;
        end loop;
        result((i) * m + j) := total;
      end loop;
    end loop;
    return result;
  end accelerator_tensor_matrix_convolution;
end accelerator_tensor_algebra;
