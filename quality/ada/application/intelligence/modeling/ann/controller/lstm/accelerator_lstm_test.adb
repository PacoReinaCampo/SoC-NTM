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

with accelerator_lstm;

procedure accelerator_lstm_test is
begin
  declare
    actual : constant accelerator_lstm.Vector := accelerator_lstm.Evaluate(2, 2, (0.375, 0.75, 0.25, 0.625, 0.125, 0.5, 0.875, 0.375, 0.75, 0.25, 0.625, 0.125, 0.5, 0.875, 0.375, 0.75), (0.5, 0.875, 0.375, 0.75, 0.25, 0.625, 0.125, 0.5, 0.875, 0.375, 0.75, 0.25, 0.625, 0.125, 0.5, 0.875), (0.625, 0.125, 0.5, 0.875, 0.375, 0.75, 0.25, 0.625), (0.75, 0.25), (0.875, 0.375), (0.125, 0.5));
    expected : constant accelerator_lstm.Vector (0 .. 1) := (0.6922681498165542, 0.5957021855465491);
  begin
    if actual'Length /= expected'Length then raise Program_Error; end if;
    for i in expected'Range loop
      if not (abs (actual(i) - expected(i)) < 1.0E-10) then
        raise Program_Error with "lstm";
      end if;
    end loop;
  end;

  -- Two-position PU-NTM frame with standard products.
  declare
    actual : constant accelerator_lstm.Vector := accelerator_lstm.Evaluate_Frame
      (2, 2, 1, 1, 2, 2, 0, (1.0, 0.5, -0.5, 1.0), (1.0, -1.0), (1.0, 0.0, 0.0, 1.0), (0.0,
       1.0, 1.0, 0.0), (0.5, 0.0, 0.0, 0.25), (1.0, 1.0), (0.5, -0.25), (0 => 0.5), (1.0,
       -1.0), (1.0, -1.0), (0.25, -0.5), (0.0, 0.0));
    expected : constant accelerator_lstm.Vector := (0.6962154964367854, -0.05432809051647356, 0.9405901681715804, -0.20482421480982513);
  begin
    for i in expected'Range loop
      if not (abs (actual (i) - expected (i)) < 1.0E-10) then
        raise Program_Error with "lstm frame";
      end if;
    end loop;
  end;

  -- Two-position PU-NTM frame with causal convolution.
  declare
    actual : constant accelerator_lstm.Vector := accelerator_lstm.Evaluate_Frame
      (2, 2, 1, 1, 2, 2, 1, (1.0, 0.5, -0.5, 1.0), (1.0, -1.0), (1.0, 0.0, 0.0, 1.0), (0.0,
       1.0, 1.0, 0.0), (0.5, 0.0, 0.0, 0.25), (1.0, 1.0), (0.5, -0.25), (0 => 0.5), (1.0,
       -1.0), (1.0, -1.0), (0.25, -0.5), (0.0, 0.0));
    expected : constant accelerator_lstm.Vector := (0.7400965990008489, -0.02729747882334623, 0.9813551531326903, -0.058295521623360984);
  begin
    for i in expected'Range loop
      if not (abs (actual (i) - expected (i)) < 1.0E-10) then
        raise Program_Error with "lstm frame";
      end if;
    end loop;
  end;
end accelerator_lstm_test;
