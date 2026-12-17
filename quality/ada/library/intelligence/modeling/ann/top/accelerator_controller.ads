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

package accelerator_controller is
  -- Flat row-major storage, indexed from zero.
  type Vector is array (Natural range <>) of Long_Float;

  -- Cross attention with residual feed-forward block and output projection.
  -- data[m,n], context[p,n], first[n,h], bias1[h], second[h,n], bias2[n], projection[n,d] -> result[m,d].
  function Evaluate (m: Natural; n: Natural; p: Natural; h: Natural; d: Natural; data: Vector; context: Vector; first: Vector; bias1: Vector; second: Vector; bias2: Vector; projection: Vector) return Vector;

  -- PU-NTM frame in row-major order. Dimensions follow SIZE_L, X, R, W, M, S as applicable.
  -- weights[length,inputs], keys[heads,length,width], values[heads,length,depth],
  -- recurrent[length,length], projection[length,channels], bias[length], data[inputs],
  -- queries[heads,width], rho[heads,depth], xi[channels], hidden[length] -> result[length].
  function Evaluate_Frame(length : Natural; inputs : Natural; heads : Natural; width : Natural;
      depth : Natural; channels : Natural; weights : Vector; keys : Vector; values : Vector;
      recurrent : Vector; projection : Vector; bias : Vector; data : Vector; queries : Vector;
      rho : Vector; xi : Vector; hidden : Vector) return Vector;
end accelerator_controller;
