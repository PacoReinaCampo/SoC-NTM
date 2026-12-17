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

package body accelerator_controller is
  function Evaluate (m: Natural; n: Natural; p: Natural; h: Natural; d: Natural; data: Vector; context: Vector; first: Vector; bias1: Vector; second: Vector; bias2: Vector; projection: Vector) return Vector is
    scores : Vector (0 .. p - 1) := (others => 0.0);
    attended : Vector (0 .. m * n - 1) := (others => 0.0);
    hidden : Vector (0 .. h - 1) := (others => 0.0);
    layer : Vector (0 .. m * n - 1) := (others => 0.0);
    result : Vector (0 .. m * d - 1) := (others => 0.0);
    peak : Long_Float;
    total : Long_Float;
    dot : Long_Float;
    weighted : Long_Float;
  begin
    if m = 0 or else n = 0 or else p = 0 or else h = 0 or else d = 0 or else data'First /= 0 or else data'Length /= m * n or else context'First /= 0 or else context'Length /= p * n or else first'First /= 0 or else first'Length /= n * h or else bias1'First /= 0 or else bias1'Length /= h or else second'First /= 0 or else second'Length /= h * n or else bias2'First /= 0 or else bias2'Length /= n or else projection'First /= 0 or else projection'Length /= n * d then raise Constraint_Error with "Invalid controller dimensions"; end if;
    for i in 0 .. m - 1 loop
      for j in 0 .. p - 1 loop
        dot := 0.0;
        for k in 0 .. n - 1 loop
          dot := dot + (data((i) * n + k) * context((j) * n + k));
        end loop;
        scores(j) := dot / sqrt(Long_Float (n));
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
      for k in 0 .. n - 1 loop
        weighted := 0.0;
        for j in 0 .. p - 1 loop
          weighted := weighted + (scores(j) * context((j) * n + k));
        end loop;
        attended((i) * n + k) := data((i) * n + k) + (weighted / total);
      end loop;
    end loop;
    for i in 0 .. m - 1 loop
      for j in 0 .. h - 1 loop
        hidden(j) := bias1(j);
        for k in 0 .. n - 1 loop
          hidden(j) := hidden(j) + (attended((i) * n + k) * first((k) * h + j));
        end loop;
        if hidden(j) < 0.0 then
          hidden(j) := 0.0;
        end if;
      end loop;
      for j in 0 .. n - 1 loop
        layer((i) * n + j) := attended((i) * n + j) + bias2(j);
        for k in 0 .. h - 1 loop
          layer((i) * n + j) := layer((i) * n + j) + (hidden(k) * second((k) * n + j));
        end loop;
      end loop;
    end loop;
    for i in 0 .. m - 1 loop
      for j in 0 .. d - 1 loop
        for k in 0 .. n - 1 loop
          result((i) * d + j) := result((i) * d + j) + (layer((i) * n + k) * projection((k) * d + j));
        end loop;
      end loop;
    end loop;
    return result;
  end Evaluate;

  -- PU-NTM frame in row-major order. Dimensions follow SIZE_L, X, R, W, M, S as applicable.
  -- weights[length,inputs], keys[heads,length,width], values[heads,length,depth],
  -- recurrent[length,length], projection[length,channels], bias[length], data[inputs],
  -- queries[heads,width], rho[heads,depth], xi[channels], hidden[length] -> result[length].
  function Evaluate_Frame(length : Natural; inputs : Natural; heads : Natural; width : Natural;
      depth : Natural; channels : Natural; weights : Vector; keys : Vector; values : Vector;
      recurrent : Vector; projection : Vector; bias : Vector; data : Vector; queries : Vector;
      rho : Vector; xi : Vector; hidden : Vector) return Vector is
    scores : Vector (0 .. length - 1) := (others => 0.0);
    result : Vector (0 .. length - 1) := (others => 0.0);
    peak, active, score, total, z, gate : Long_Float;
  begin
    if length = 0 or else inputs = 0 or else heads = 0 or else width = 0 or else depth = 0 or else
        channels = 0 or else weights'First /= 0 or else weights'Length /= length * inputs or else
        keys'First /= 0 or else keys'Length /= heads * length * width or else values'First /= 0 or else
        values'Length /= heads * length * depth or else recurrent'First /= 0 or else
        recurrent'Length /= length * length or else projection'First /= 0 or else
        projection'Length /= length * channels or else bias'First /= 0 or else bias'Length /= length or else
        data'First /= 0 or else data'Length /= inputs or else queries'First /= 0 or else
        queries'Length /= heads * width or else rho'First /= 0 or else rho'Length /= heads * depth or else
        xi'First /= 0 or else xi'Length /= channels or else hidden'First /= 0 or else
        hidden'Length /= length then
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
        if active = 0.0 or else scores(j) > peak then
          peak := scores(j);
        end if;
        active := 1.0;
      end loop;
      total := 0.0;
      for j in 0 .. length - 1 loop
        scores(j) := exp(scores(j) - peak);
        total := total + scores(j);
      end loop;
      if total > 0.0 then
        for j in 0 .. length - 1 loop
          scores(j) := scores(j) / total;
        end loop;
      end if;
      for j in 0 .. length - 1 loop
        for k in 0 .. depth - 1 loop
          result(j) := result(j) + scores(j) * (values((i * length + j) * depth + k) * rho(i * depth + k));
        end loop;
      end loop;
    end loop;
    for j in 0 .. length - 1 loop
      z := bias(j);
      for k in 0 .. inputs - 1 loop
        z := z + weights(j * inputs + k) * data(k);
      end loop;
      for k in 0 .. length - 1 loop
        z := z + recurrent(j * length + k) * hidden(k);
      end loop;
      for k in 0 .. channels - 1 loop
        z := z + projection(j * channels + k) * xi(k);
      end loop;
      z := z + result(j);
      gate := 0.0;
      if z >= 0.0 then
        gate := 1.0 / (1.0 + exp(-z));
      end if;
      if z < 0.0 then
        gate := exp(z) / (1.0 + exp(z));
      end if;
      result(j) := gate;
    end loop;
    return result;
  end Evaluate_Frame;
end accelerator_controller;
