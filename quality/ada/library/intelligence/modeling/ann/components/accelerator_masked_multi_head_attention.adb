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

package body accelerator_masked_multi_head_attention is
  function Evaluate (h: Natural; p: Natural; n: Natural; m: Natural; d: Natural; keys: Vector; queries: Vector; values: Vector; mask: Vector) return Vector is
    scores : Vector (0 .. p - 1) := (others => 0.0);
    result : Vector (0 .. h * m * d - 1) := (others => 0.0);
    peak : Long_Float;
    total : Long_Float;
    dot : Long_Float;
    weighted : Long_Float;
  begin
    if h = 0 or else p = 0 or else n = 0 or else m = 0 or else d = 0 or else keys'First /= 0 or else keys'Length /= h * p * n or else queries'First /= 0 or else queries'Length /= h * m * n or else values'First /= 0 or else values'Length /= h * p * d or else mask'First /= 0 or else mask'Length /= m * p then raise Constraint_Error with "Invalid masked_multi_head_attention dimensions"; end if;
    for z in 0 .. h - 1 loop
      for i in 0 .. m - 1 loop
        for j in 0 .. p - 1 loop
          dot := 0.0;
          for k in 0 .. n - 1 loop
            dot := dot + (queries(((z) * m + i) * n + k) * keys(((z) * p + j) * n + k));
          end loop;
          scores(j) := (dot / sqrt(Long_Float (n))) + mask((i) * p + j);
        end loop;
        peak := scores(0);
        for j in 0 .. p - 1 loop
          if scores(j) > peak then
            peak := scores(j);
          end if;
        end loop;
        total := 0.0;
        for j in 0 .. p - 1 loop
          scores(j) := exp((scores(j) - peak));
          total := total + scores(j);
        end loop;
        for k in 0 .. d - 1 loop
          weighted := 0.0;
          for j in 0 .. p - 1 loop
            weighted := weighted + (scores(j) * values(((z) * p + j) * d + k));
          end loop;
          result(((z) * m + i) * d + k) := weighted / total;
        end loop;
      end loop;
    end loop;
    return result;
  end Evaluate;

  -- PU-NTM frame in row-major order. Dimensions follow SIZE_L, X, R, W, M, S as applicable.
  -- weights[length,heads,depth], keys[heads,length,width], values[heads,length,depth],
  -- queries[heads,width], mask[length] -> result[length].
  function Evaluate_Frame(length : Natural; heads : Natural; width : Natural; depth : Natural;
      weights : Vector; keys : Vector; values : Vector; queries : Vector; mask : Vector) return Vector is
    scores : Vector (0 .. length - 1) := (others => 0.0);
    attended : Vector (0 .. heads * depth - 1) := (others => 0.0);
    result : Vector (0 .. length - 1) := (others => 0.0);
    peak, active, score, total, weighted, z : Long_Float;
  begin
    if length = 0 or else heads = 0 or else width = 0 or else depth = 0 or else weights'First /= 0 or else
        weights'Length /= length * heads * depth or else keys'First /= 0 or else
        keys'Length /= heads * length * width or else values'First /= 0 or else
        values'Length /= heads * length * depth or else queries'First /= 0 or else
        queries'Length /= heads * width or else mask'First /= 0 or else mask'Length /= length then
      raise Constraint_Error with "Invalid frame dimensions";
    end if;
    -- Normalize each head over positions. Excluded positions keep zero weight.
    for i in 0 .. heads - 1 loop
      peak := 0.0;
      active := 0.0;
      for j in 0 .. length - 1 loop
        score := 0.0;
        for k in 0 .. width - 1 loop
          score := score + keys((i * length + j) * width + k) * queries(i * width + k);
        end loop;
        scores(j) := score / sqrt(Long_Float (width));
        if mask(j) /= 0.0 then
          if active = 0.0 or else scores(j) > peak then
            peak := scores(j);
          end if;
          active := 1.0;
        end if;
      end loop;
      total := 0.0;
      for j in 0 .. length - 1 loop
        if mask(j) = 0.0 then
          scores(j) := 0.0;
        end if;
        if mask(j) /= 0.0 then
          scores(j) := exp(scores(j) - peak);
        end if;
        total := total + scores(j);
      end loop;
      if total > 0.0 then
        for j in 0 .. length - 1 loop
          scores(j) := scores(j) / total;
        end loop;
      end if;
      for k in 0 .. depth - 1 loop
        weighted := 0.0;
        for j in 0 .. length - 1 loop
          weighted := weighted + scores(j) * values((i * length + j) * depth + k);
        end loop;
        attended(i * depth + k) := weighted;
      end loop;
    end loop;
    for j in 0 .. length - 1 loop
      z := 0.0;
      for k in 0 .. heads * depth - 1 loop
        z := z + weights(j * heads * depth + k) * attended(k);
      end loop;
      result(j) := z;
    end loop;
    return result;
  end Evaluate_Frame;
end accelerator_masked_multi_head_attention;
