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

package accelerator_tensor_algebra is
  -- Flat row-major storage, indexed from zero.
  type Vector is array (Natural range <>) of Long_Float;

  -- Reduce the last axis by product.
  -- data[b,m,n,q] -> result[b,m,n].
  function accelerator_tensor_multiplication (b: Natural; m: Natural; n: Natural; q: Natural; data: Vector) return Vector;

  -- Reduce the last axis by sum.
  -- data[b,m,n,q] -> result[b,m,n].
  function accelerator_tensor_summation (b: Natural; m: Natural; n: Natural; q: Natural; data: Vector) return Vector;

  -- Causal convolution truncated to the input shape.
  -- left[b,m,n], right[b,m,n] -> result[b,m,n].
  function accelerator_tensor_convolution (b: Natural; m: Natural; n: Natural; left: Vector; right: Vector) return Vector;

  -- Accumulate rectangular samples in row-major stream order.
  -- data[b,m,n], step -> result[b,m,n].
  function accelerator_tensor_integration (b: Natural; m: Natural; n: Natural; data: Vector; step: Long_Float) return Vector;

  -- Backward difference with zero initial sample.
  -- data[b,m,n], step0, step1, step2, axis -> result[b,m,n].
  function accelerator_tensor_differentiation (b: Natural; m: Natural; n: Natural; data: Vector; step0: Long_Float; step1: Long_Float; step2: Long_Float; axis: Natural) return Vector;

  -- Stable prefix softmax in row-major stream order.
  -- data[b,m,n] -> result[b,m,n].
  function accelerator_tensor_softmax (b: Natural; m: Natural; n: Natural; data: Vector) return Vector;

  -- Swap the final two axes.
  -- data[b,m,n] -> result[b,n,m].
  function accelerator_tensor_transpose (b: Natural; m: Natural; n: Natural; data: Vector) return Vector;

  -- Contract the inner matrix dimensions.
  -- left[b,m,n], right[b,n,p] -> result[b,m,p].
  function accelerator_tensor_product (b: Natural; m: Natural; n: Natural; p: Natural; left: Vector; right: Vector) return Vector;

  -- Gauss-Jordan inverse with partial pivoting.
  -- data[b,n,n] -> result[b,n,n].
  function accelerator_tensor_inverse (b: Natural; n: Natural; data: Vector) return Vector;

  -- Apply one matrix per batch to one vector per batch.
  -- weights[b,m,n], data[b,n] -> result[b,m].
  function accelerator_tensor_matrix_product (b: Natural; m: Natural; n: Natural; weights: Vector; data: Vector) return Vector;

  -- Sum causal tensor and matrix convolutions over depth.
  -- weights[b,m,n], data[b,m] -> result[b,m].
  function accelerator_tensor_matrix_convolution (b: Natural; m: Natural; n: Natural; weights: Vector; data: Vector) return Vector;
end accelerator_tensor_algebra;
