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

package accelerator_matrix_math is
  -- Flat row-major storage, indexed from zero.
  type Vector is array (Natural range <>) of Long_Float;

  -- Apply logistic to each element.
  -- data[m,n] -> result[m,n].
  function accelerator_matrix_logistic_function (m: Natural; n: Natural; data: Vector) return Vector;

  -- Apply one plus softplus to each element.
  -- data[m,n] -> result[m,n].
  function accelerator_matrix_oneplus_function (m: Natural; n: Natural; data: Vector) return Vector;

  -- Apply cosh to each element.
  -- data[m,n] -> result[m,n].
  function accelerator_matrix_cosh_function (m: Natural; n: Natural; data: Vector) return Vector;

  -- Apply sinh to each element.
  -- data[m,n] -> result[m,n].
  function accelerator_matrix_sinh_function (m: Natural; n: Natural; data: Vector) return Vector;

  -- Apply tanh to each element.
  -- data[m,n] -> result[m,n].
  function accelerator_matrix_tanh_function (m: Natural; n: Natural; data: Vector) return Vector;

  -- Apply exponentiator to each element.
  -- data[m,n] -> result[m,n].
  function accelerator_matrix_exponentiator_function (m: Natural; n: Natural; data: Vector) return Vector;

  -- Apply logarithm to each element.
  -- data[m,n] -> result[m,n].
  function accelerator_matrix_logarithm_function (m: Natural; n: Natural; data: Vector) return Vector;

  -- Population mean along the last axis.
  -- data[m,n,q] -> result[m,n].
  function accelerator_matrix_mean_function (m: Natural; n: Natural; q: Natural; data: Vector) return Vector;

  -- Population standard deviation along the last axis.
  -- data[m,n,q], mean[m,n] -> result[m,n].
  function accelerator_matrix_deviation_function (m: Natural; n: Natural; q: Natural; data: Vector; mean: Vector) return Vector;
end accelerator_matrix_math;
