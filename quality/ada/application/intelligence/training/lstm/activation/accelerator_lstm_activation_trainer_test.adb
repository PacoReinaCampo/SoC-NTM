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

with accelerator_lstm_activation_w_trainer;
with accelerator_lstm_activation_k_trainer;
with accelerator_lstm_activation_d_trainer;
with accelerator_lstm_activation_v_trainer;
with accelerator_lstm_activation_u_trainer;
with accelerator_lstm_activation_b_trainer;
with accelerator_lstm_activation_trainer;

procedure accelerator_lstm_activation_trainer_test is
begin
  declare
    actual : constant accelerator_lstm_activation_w_trainer.Vector := accelerator_lstm_activation_w_trainer.Evaluate(2, 2, 2, (0.5, 0.875, 0.375, 0.75), (0.625, 0.125, 0.5, 0.875), (0.75, 0.25, 0.625, 0.125), (0.875, 0.375, 0.75, 0.25));
    expected : constant accelerator_lstm_activation_w_trainer.Vector (0 .. 3) := (0.106201171875, 0.19866943359375, 0.0518798828125, 0.10040283203125);
  begin
    if actual'Length /= expected'Length then raise Program_Error; end if;
    for i in expected'Range loop
      if not (abs (actual(i) - expected(i)) < 1.0E-10) then
        raise Program_Error with "lstm_activation_w_trainer";
      end if;
    end loop;
  end;
  declare
    actual : constant accelerator_lstm_activation_k_trainer.Vector := accelerator_lstm_activation_k_trainer.Evaluate(2, 2, 2, 2, (0.625, 0.125, 0.5, 0.875, 0.375, 0.75, 0.25, 0.625), (0.75, 0.25, 0.625, 0.125), (0.875, 0.375, 0.75, 0.25), (0.125, 0.5, 0.875, 0.375));
    expected : constant accelerator_lstm_activation_k_trainer.Vector (0 .. 7) := (0.4449462890625, 0.16314697265625, 0.3504638671875, 0.6339111328125, 0.05401611328125, 0.0289306640625, 0.0418701171875, 0.07830810546875);
  begin
    if actual'Length /= expected'Length then raise Program_Error; end if;
    for i in expected'Range loop
      if not (abs (actual(i) - expected(i)) < 1.0E-10) then
        raise Program_Error with "lstm_activation_k_trainer";
      end if;
    end loop;
  end;
  declare
    actual : constant accelerator_lstm_activation_d_trainer.Vector := accelerator_lstm_activation_d_trainer.Evaluate(2, 2, 2, 2, (0.625, 0.125, 0.5, 0.875, 0.375, 0.75, 0.25, 0.625), (0.75, 0.25, 0.625, 0.125), (0.875, 0.375, 0.75, 0.25), (0.125, 0.5, 0.875, 0.375));
    expected : constant accelerator_lstm_activation_d_trainer.Vector (0 .. 7) := (0.4449462890625, 0.16314697265625, 0.3504638671875, 0.6339111328125, 0.05401611328125, 0.0289306640625, 0.0418701171875, 0.07830810546875);
  begin
    if actual'Length /= expected'Length then raise Program_Error; end if;
    for i in expected'Range loop
      if not (abs (actual(i) - expected(i)) < 1.0E-10) then
        raise Program_Error with "lstm_activation_d_trainer";
      end if;
    end loop;
  end;
  declare
    actual : constant accelerator_lstm_activation_v_trainer.Vector := accelerator_lstm_activation_v_trainer.Evaluate(2, 2, 2, (0.5, 0.875, 0.375, 0.75), (0.625, 0.125, 0.5, 0.875), (0.75, 0.25, 0.625, 0.125), (0.875, 0.375, 0.75, 0.25));
    expected : constant accelerator_lstm_activation_v_trainer.Vector (0 .. 3) := (0.106201171875, 0.19866943359375, 0.0518798828125, 0.10040283203125);
  begin
    if actual'Length /= expected'Length then raise Program_Error; end if;
    for i in expected'Range loop
      if not (abs (actual(i) - expected(i)) < 1.0E-10) then
        raise Program_Error with "lstm_activation_v_trainer";
      end if;
    end loop;
  end;
  declare
    actual : constant accelerator_lstm_activation_u_trainer.Vector := accelerator_lstm_activation_u_trainer.Evaluate(2, 2, (0.375, 0.75, 0.25, 0.625), (0.5, 0.875, 0.375, 0.75), (0.625, 0.125, 0.5, 0.875), (0.75, 0.25, 0.625, 0.125));
    expected : constant accelerator_lstm_activation_u_trainer.Vector (0 .. 3) := (0.079833984375, 0.1739501953125, 0.199951171875, 0.48065185546875);
  begin
    if actual'Length /= expected'Length then raise Program_Error; end if;
    for i in expected'Range loop
      if not (abs (actual(i) - expected(i)) < 1.0E-10) then
        raise Program_Error with "lstm_activation_u_trainer";
      end if;
    end loop;
  end;
  declare
    actual : constant accelerator_lstm_activation_b_trainer.Vector := accelerator_lstm_activation_b_trainer.Evaluate(2, 2, (0.375, 0.75, 0.25, 0.625), (0.5, 0.875, 0.375, 0.75), (0.625, 0.125, 0.5, 0.875));
    expected : constant accelerator_lstm_activation_b_trainer.Vector (0 .. 1) := (0.1845703125, 0.755859375);
  begin
    if actual'Length /= expected'Length then raise Program_Error; end if;
    for i in expected'Range loop
      if not (abs (actual(i) - expected(i)) < 1.0E-10) then
        raise Program_Error with "lstm_activation_b_trainer";
      end if;
    end loop;
  end;
  declare
    actual : constant accelerator_lstm_activation_trainer.Vector := accelerator_lstm_activation_trainer.Evaluate(2, 2, 2, (0.5, 0.875, 0.375, 0.75), (0.625, 0.125, 0.5, 0.875), (0.75, 0.25, 0.625, 0.125), (0.875, 0.375, 0.75, 0.25));
    expected : constant accelerator_lstm_activation_trainer.Vector (0 .. 3) := (0.106201171875, 0.19866943359375, 0.0518798828125, 0.10040283203125);
  begin
    if actual'Length /= expected'Length then raise Program_Error; end if;
    for i in expected'Range loop
      if not (abs (actual(i) - expected(i)) < 1.0E-10) then
        raise Program_Error with "lstm_activation_trainer";
      end if;
    end loop;
  end;
end accelerator_lstm_activation_trainer_test;
