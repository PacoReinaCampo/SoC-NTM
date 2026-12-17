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

package accelerator_lstm is
  -- Flat row-major storage, indexed from zero.
  type Vector is array (Natural range <>) of Long_Float;

  -- Standard LSTM step with candidate, input, forget and output rows.
  -- weights[4,m,n], recurrent[4,m,m], bias[4,m], previous[m], hidden[m], data[n] -> result[m].
  function Evaluate (m: Natural; n: Natural; weights: Vector; recurrent: Vector; bias: Vector; previous: Vector; hidden: Vector; data: Vector) return Vector;

  -- PU-NTM frame in row-major order. Dimensions follow SIZE_L, X, R, W, M, S as applicable.
  -- weights[length,inputs], keys[heads,length,width], values[heads,length,depth],
  -- recurrent[length,length], projection[length,channels], bias[length], data[inputs],
  -- queries[heads,width], rho[heads,depth], xi[channels], hidden[length], previous[length] ->
  -- result[2 * length].
  -- Mode 0 selects standard products and mode 1 selects causal convolution.
  -- Pass zero previous cells after reset or resize. The result contains H followed by the new cells.
  function Evaluate_Frame(length : Natural; inputs : Natural; heads : Natural; width : Natural;
      depth : Natural; channels : Natural; mode : Natural; weights : Vector; keys : Vector;
      values : Vector; recurrent : Vector; projection : Vector; bias : Vector; data : Vector;
      queries : Vector; rho : Vector; xi : Vector; hidden : Vector; previous : Vector) return Vector;
end accelerator_lstm;
