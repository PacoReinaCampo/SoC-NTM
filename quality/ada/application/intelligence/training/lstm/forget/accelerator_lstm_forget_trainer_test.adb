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

with accelerator_lstm_forget_w_trainer;
with accelerator_lstm_forget_k_trainer;
with accelerator_lstm_forget_d_trainer;
with accelerator_lstm_forget_v_trainer;
with accelerator_lstm_forget_u_trainer;
with accelerator_lstm_forget_b_trainer;
with accelerator_lstm_forget_trainer;

procedure accelerator_lstm_forget_trainer_test is
begin
  declare
    actual : constant accelerator_lstm_forget_w_trainer.Vector := accelerator_lstm_forget_w_trainer.Evaluate(2, 2, 2, (0.5, 0.875, 0.375, 0.75), (0.625, 0.125, 0.5, 0.875), (0.75, 0.25, 0.625, 0.125), (0.875, 0.375, 0.75, 0.25));
    expected : constant accelerator_lstm_forget_w_trainer.Vector (0 .. 3) := (0.047607421875, 0.08880615234375, 0.0113525390625, 0.02178955078125);
  begin
    if actual'Length /= expected'Length then raise Program_Error; end if;
    for i in expected'Range loop
      if not (abs (actual(i) - expected(i)) < 1.0E-10) then
        raise Program_Error with "lstm_forget_w_trainer";
      end if;
    end loop;
  end;
  declare
    actual : constant accelerator_lstm_forget_k_trainer.Vector := accelerator_lstm_forget_k_trainer.Evaluate(2, 2, 2, 2, (0.625, 0.125, 0.5, 0.875, 0.375, 0.75, 0.25, 0.625), (0.75, 0.25, 0.625, 0.125), (0.875, 0.375, 0.75, 0.25), (0.125, 0.5, 0.875, 0.375));
    expected : constant accelerator_lstm_forget_k_trainer.Vector (0 .. 7) := (0.0640869140625, 0.04742431640625, 0.0487060546875, 0.0948486328125, 0.01739501953125, 0.0084228515625, 0.0135498046875, 0.02508544921875);
  begin
    if actual'Length /= expected'Length then raise Program_Error; end if;
    for i in expected'Range loop
      if not (abs (actual(i) - expected(i)) < 1.0E-10) then
        raise Program_Error with "lstm_forget_k_trainer";
      end if;
    end loop;
  end;
  declare
    actual : constant accelerator_lstm_forget_d_trainer.Vector := accelerator_lstm_forget_d_trainer.Evaluate(2, 2, 2, 2, (0.625, 0.125, 0.5, 0.875, 0.375, 0.75, 0.25, 0.625), (0.75, 0.25, 0.625, 0.125), (0.875, 0.375, 0.75, 0.25), (0.125, 0.5, 0.875, 0.375));
    expected : constant accelerator_lstm_forget_d_trainer.Vector (0 .. 7) := (0.0640869140625, 0.04742431640625, 0.0487060546875, 0.0948486328125, 0.01739501953125, 0.0084228515625, 0.0135498046875, 0.02508544921875);
  begin
    if actual'Length /= expected'Length then raise Program_Error; end if;
    for i in expected'Range loop
      if not (abs (actual(i) - expected(i)) < 1.0E-10) then
        raise Program_Error with "lstm_forget_d_trainer";
      end if;
    end loop;
  end;
  declare
    actual : constant accelerator_lstm_forget_v_trainer.Vector := accelerator_lstm_forget_v_trainer.Evaluate(2, 2, 2, (0.5, 0.875, 0.375, 0.75), (0.625, 0.125, 0.5, 0.875), (0.75, 0.25, 0.625, 0.125), (0.875, 0.375, 0.75, 0.25));
    expected : constant accelerator_lstm_forget_v_trainer.Vector (0 .. 3) := (0.047607421875, 0.08880615234375, 0.0113525390625, 0.02178955078125);
  begin
    if actual'Length /= expected'Length then raise Program_Error; end if;
    for i in expected'Range loop
      if not (abs (actual(i) - expected(i)) < 1.0E-10) then
        raise Program_Error with "lstm_forget_v_trainer";
      end if;
    end loop;
  end;
  declare
    actual : constant accelerator_lstm_forget_u_trainer.Vector := accelerator_lstm_forget_u_trainer.Evaluate(2, 2, (0.375, 0.75, 0.25, 0.625), (0.5, 0.875, 0.375, 0.75), (0.625, 0.125, 0.5, 0.875), (0.75, 0.25, 0.625, 0.125));
    expected : constant accelerator_lstm_forget_u_trainer.Vector (0 .. 3) := (0.032958984375, 0.0714111328125, 0.025634765625, 0.06024169921875);
  begin
    if actual'Length /= expected'Length then raise Program_Error; end if;
    for i in expected'Range loop
      if not (abs (actual(i) - expected(i)) < 1.0E-10) then
        raise Program_Error with "lstm_forget_u_trainer";
      end if;
    end loop;
  end;
  declare
    actual : constant accelerator_lstm_forget_b_trainer.Vector := accelerator_lstm_forget_b_trainer.Evaluate(2, 2, (0.375, 0.75, 0.25, 0.625), (0.5, 0.875, 0.375, 0.75), (0.625, 0.125, 0.5, 0.875));
    expected : constant accelerator_lstm_forget_b_trainer.Vector (0 .. 1) := (0.0673828125, 0.123046875);
  begin
    if actual'Length /= expected'Length then raise Program_Error; end if;
    for i in expected'Range loop
      if not (abs (actual(i) - expected(i)) < 1.0E-10) then
        raise Program_Error with "lstm_forget_b_trainer";
      end if;
    end loop;
  end;
  declare
    actual : constant accelerator_lstm_forget_trainer.Vector := accelerator_lstm_forget_trainer.Evaluate(2, 2, 2, (0.5, 0.875, 0.375, 0.75), (0.625, 0.125, 0.5, 0.875), (0.75, 0.25, 0.625, 0.125), (0.875, 0.375, 0.75, 0.25));
    expected : constant accelerator_lstm_forget_trainer.Vector (0 .. 3) := (0.047607421875, 0.08880615234375, 0.0113525390625, 0.02178955078125);
  begin
    if actual'Length /= expected'Length then raise Program_Error; end if;
    for i in expected'Range loop
      if not (abs (actual(i) - expected(i)) < 1.0E-10) then
        raise Program_Error with "lstm_forget_trainer";
      end if;
    end loop;
  end;
end accelerator_lstm_forget_trainer_test;
