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

package accelerator_matrix_algebra is
  -- Flat row-major storage, indexed from zero.
  type Vector is array (Natural range <>) of Long_Float;

  -- Reduce the last axis by product.
  -- data[m,n,q] -> result[m,n].
  function accelerator_matrix_multiplication (m: Natural; n: Natural; q: Natural; data: Vector) return Vector;

  -- Reduce the last axis by sum.
  -- data[m,n,q] -> result[m,n].
  function accelerator_matrix_summation (m: Natural; n: Natural; q: Natural; data: Vector) return Vector;

  -- Causal convolution truncated to the input shape.
  -- left[m,n], right[m,n] -> result[m,n].
  function accelerator_matrix_convolution (m: Natural; n: Natural; left: Vector; right: Vector) return Vector;

  -- Accumulate rectangular samples in row-major stream order.
  -- data[m,n], step -> result[m,n].
  function accelerator_matrix_integration (m: Natural; n: Natural; data: Vector; step: Long_Float) return Vector;

  -- Backward difference with zero initial sample.
  -- data[m,n], step0, step1, axis -> result[m,n].
  function accelerator_matrix_differentiation (m: Natural; n: Natural; data: Vector; step0: Long_Float; step1: Long_Float; axis: Natural) return Vector;

  -- Stable prefix softmax in row-major stream order.
  -- data[m,n] -> result[m,n].
  function accelerator_matrix_softmax (m: Natural; n: Natural; data: Vector) return Vector;

  -- Swap the final two axes.
  -- data[m,n] -> result[n,m].
  function accelerator_matrix_transpose (m: Natural; n: Natural; data: Vector) return Vector;

  -- Contract the inner matrix dimensions.
  -- left[m,n], right[n,p] -> result[m,p].
  function accelerator_matrix_product (m: Natural; n: Natural; p: Natural; left: Vector; right: Vector) return Vector;

  -- Gauss-Jordan inverse with partial pivoting.
  -- data[n,n] -> result[n,n].
  function accelerator_matrix_inverse (n: Natural; data: Vector) return Vector;

  -- Outer product of two vectors.
  -- left[m], right[n] -> result[m,n].
  function accelerator_transpose_vector_product (m: Natural; n: Natural; left: Vector; right: Vector) return Vector;

  -- Matrix by column vector.
  -- weights[m,n], data[n] -> result[m].
  function accelerator_matrix_vector_product (m: Natural; n: Natural; weights: Vector; data: Vector) return Vector;

  -- Sum causal matrix and vector convolutions over columns.
  -- weights[m,n], data[n] -> result[m].
  function accelerator_matrix_vector_convolution (m: Natural; n: Natural; weights: Vector; data: Vector) return Vector;
end accelerator_matrix_algebra;
