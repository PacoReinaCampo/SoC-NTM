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

package accelerator_vector_algebra is
  -- Flat row-major storage, indexed from zero.
  type Vector is array (Natural range <>) of Long_Float;

  -- Reduce the last axis by product.
  -- data[n,q] -> result[n].
  function accelerator_vector_multiplication (n: Natural; q: Natural; data: Vector) return Vector;

  -- Reduce the last axis by sum.
  -- data[n,q] -> result[n].
  function accelerator_vector_summation (n: Natural; q: Natural; data: Vector) return Vector;

  -- Causal convolution truncated to the input shape.
  -- left[n], right[n] -> result[n].
  function accelerator_vector_convolution (n: Natural; left: Vector; right: Vector) return Vector;

  -- Accumulate rectangular samples in row-major stream order.
  -- data[n], step -> result[n].
  function accelerator_vector_integration (n: Natural; data: Vector; step: Long_Float) return Vector;

  -- Backward difference with zero initial sample.
  -- data[n], step0 -> result[n].
  function accelerator_vector_differentiation (n: Natural; data: Vector; step0: Long_Float) return Vector;

  -- Stable prefix softmax in row-major stream order.
  -- data[n] -> result[n].
  function accelerator_vector_softmax (n: Natural; data: Vector) return Vector;

  -- Inner product.
  -- left[n], right[n] -> scalar.
  function accelerator_dot_product (n: Natural; left: Vector; right: Vector) return Long_Float;

  -- Euclidean norm.
  -- data[n] -> scalar.
  function accelerator_vector_module (n: Natural; data: Vector) return Long_Float;

  -- Normalized inner product with zero for a zero norm.
  -- left[n], right[n] -> scalar.
  function accelerator_vector_cosine_similarity (n: Natural; left: Vector; right: Vector) return Long_Float;
end accelerator_vector_algebra;
