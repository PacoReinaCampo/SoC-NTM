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

package accelerator_scalar_math is
  -- Flat row-major storage, indexed from zero.
  type Vector is array (Natural range <>) of Long_Float;

  -- Apply logistic to each element.
  -- data -> scalar.
  function accelerator_scalar_logistic_function (data: Long_Float) return Long_Float;

  -- Apply one plus softplus to each element.
  -- data -> scalar.
  function accelerator_scalar_oneplus_function (data: Long_Float) return Long_Float;

  -- Apply cosh to each element.
  -- data -> scalar.
  function accelerator_scalar_cosh_function (data: Long_Float) return Long_Float;

  -- Apply sinh to each element.
  -- data -> scalar.
  function accelerator_scalar_sinh_function (data: Long_Float) return Long_Float;

  -- Apply tanh to each element.
  -- data -> scalar.
  function accelerator_scalar_tanh_function (data: Long_Float) return Long_Float;

  -- Apply exponentiator to each element.
  -- data -> scalar.
  function accelerator_scalar_exponentiator_function (data: Long_Float) return Long_Float;

  -- Apply logarithm to each element.
  -- data -> scalar.
  function accelerator_scalar_logarithm_function (data: Long_Float) return Long_Float;

  -- Population mean along the last axis.
  -- data[q] -> scalar.
  function accelerator_scalar_mean_function (q: Natural; data: Vector) return Long_Float;

  -- Population standard deviation along the last axis.
  -- data[q], mean -> scalar.
  function accelerator_scalar_deviation_function (q: Natural; data: Vector; mean: Long_Float) return Long_Float;
end accelerator_scalar_math;
