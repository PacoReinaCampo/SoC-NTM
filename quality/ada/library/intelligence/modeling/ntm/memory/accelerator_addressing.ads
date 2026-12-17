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

package accelerator_addressing is
  -- Flat row-major storage, indexed from zero.
  type Vector is array (Natural range <>) of Long_Float;

  -- Interpolate, apply the causal shift and normalize each head.
  -- keys[n], strength, gate, shift[m], gamma, memory[m,n], previous[m] -> result[m].
  function Evaluate (n: Natural; m: Natural; keys: Vector; strength: Long_Float; gate: Long_Float; shift: Vector; gamma: Long_Float; memory: Vector; previous: Vector) return Vector;

  -- PU-NTM frame. Use flat row-major arrays and extents from 1 to 4.
  -- Pass N, W, R sizes. Each head has its own shift and previous weights.
  -- Use nonnegative gates, weights, shifts and exponents. Gamma zero resets a head.
  -- keys[heads * width], strength[heads], gate[heads], shift[heads * slots], gamma[heads],
  -- memory[slots * width], previous[heads * slots] -> result[heads * slots].
  function Evaluate_Frame(slots : Natural; width : Natural; heads : Natural; keys : Vector;
      strength : Vector; gate : Vector; shift : Vector; gamma : Vector; memory : Vector;
      previous : Vector) return Vector;
end accelerator_addressing;
