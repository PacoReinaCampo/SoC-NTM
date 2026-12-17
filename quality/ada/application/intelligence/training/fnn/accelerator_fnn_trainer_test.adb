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

with accelerator_fnn_w_trainer;
with accelerator_fnn_k_trainer;
with accelerator_fnn_d_trainer;
with accelerator_fnn_v_trainer;
with accelerator_fnn_u_trainer;
with accelerator_fnn_b_trainer;
with accelerator_fnn_trainer;

procedure accelerator_fnn_trainer_test is
begin
  declare
    actual : constant accelerator_fnn_w_trainer.Vector := accelerator_fnn_w_trainer.Evaluate(2, 2, 2, (0.5, 0.875, 0.375, 0.75), (0.625, 0.125, 0.5, 0.875), (0.75, 0.25, 0.625, 0.125));
    expected : constant accelerator_fnn_w_trainer.Vector (0 .. 3) := (0.1025390625, 0.1904296875, 0.047607421875, 0.09228515625);
  begin
    if actual'Length /= expected'Length then raise Program_Error; end if;
    for i in expected'Range loop
      if not (abs (actual(i) - expected(i)) < 1.0E-10) then
        raise Program_Error with "fnn_w_trainer";
      end if;
    end loop;
  end;
  declare
    actual : constant accelerator_fnn_k_trainer.Vector := accelerator_fnn_k_trainer.Evaluate(2, 2, 2, 2, (0.625, 0.125, 0.5, 0.875, 0.375, 0.75, 0.25, 0.625), (0.75, 0.25, 0.625, 0.125), (0.875, 0.375, 0.75, 0.25));
    expected : constant accelerator_fnn_k_trainer.Vector (0 .. 7) := (0.09521484375, 0.09814453125, 0.0703125, 0.14501953125, 0.04541015625, 0.02490234375, 0.03515625, 0.06591796875);
  begin
    if actual'Length /= expected'Length then raise Program_Error; end if;
    for i in expected'Range loop
      if not (abs (actual(i) - expected(i)) < 1.0E-10) then
        raise Program_Error with "fnn_k_trainer";
      end if;
    end loop;
  end;
  declare
    actual : constant accelerator_fnn_d_trainer.Vector := accelerator_fnn_d_trainer.Evaluate(2, 2, 2, 2, (0.625, 0.125, 0.5, 0.875, 0.375, 0.75, 0.25, 0.625), (0.75, 0.25, 0.625, 0.125), (0.875, 0.375, 0.75, 0.25));
    expected : constant accelerator_fnn_d_trainer.Vector (0 .. 7) := (0.09521484375, 0.09814453125, 0.0703125, 0.14501953125, 0.04541015625, 0.02490234375, 0.03515625, 0.06591796875);
  begin
    if actual'Length /= expected'Length then raise Program_Error; end if;
    for i in expected'Range loop
      if not (abs (actual(i) - expected(i)) < 1.0E-10) then
        raise Program_Error with "fnn_d_trainer";
      end if;
    end loop;
  end;
  declare
    actual : constant accelerator_fnn_v_trainer.Vector := accelerator_fnn_v_trainer.Evaluate(2, 2, 2, (0.5, 0.875, 0.375, 0.75), (0.625, 0.125, 0.5, 0.875), (0.75, 0.25, 0.625, 0.125));
    expected : constant accelerator_fnn_v_trainer.Vector (0 .. 3) := (0.1025390625, 0.1904296875, 0.047607421875, 0.09228515625);
  begin
    if actual'Length /= expected'Length then raise Program_Error; end if;
    for i in expected'Range loop
      if not (abs (actual(i) - expected(i)) < 1.0E-10) then
        raise Program_Error with "fnn_v_trainer";
      end if;
    end loop;
  end;
  declare
    actual : constant accelerator_fnn_u_trainer.Vector := accelerator_fnn_u_trainer.Evaluate(2, 2, (0.375, 0.75, 0.25, 0.625), (0.5, 0.875, 0.375, 0.75), (0.625, 0.125, 0.5, 0.875));
    expected : constant accelerator_fnn_u_trainer.Vector (0 .. 3) := (0.0673828125, 0.146484375, 0.056396484375, 0.123046875);
  begin
    if actual'Length /= expected'Length then raise Program_Error; end if;
    for i in expected'Range loop
      if not (abs (actual(i) - expected(i)) < 1.0E-10) then
        raise Program_Error with "fnn_u_trainer";
      end if;
    end loop;
  end;
  declare
    actual : constant accelerator_fnn_b_trainer.Vector := accelerator_fnn_b_trainer.Evaluate(2, 2, (0.375, 0.75, 0.25, 0.625), (0.5, 0.875, 0.375, 0.75));
    expected : constant accelerator_fnn_b_trainer.Vector (0 .. 1) := (0.15234375, 0.19921875);
  begin
    if actual'Length /= expected'Length then raise Program_Error; end if;
    for i in expected'Range loop
      if not (abs (actual(i) - expected(i)) < 1.0E-10) then
        raise Program_Error with "fnn_b_trainer";
      end if;
    end loop;
  end;
  declare
    actual : constant accelerator_fnn_trainer.Vector := accelerator_fnn_trainer.Evaluate(2, 2, 2, (0.5, 0.875, 0.375, 0.75), (0.625, 0.125, 0.5, 0.875), (0.75, 0.25, 0.625, 0.125));
    expected : constant accelerator_fnn_trainer.Vector (0 .. 3) := (0.1025390625, 0.1904296875, 0.047607421875, 0.09228515625);
  begin
    if actual'Length /= expected'Length then raise Program_Error; end if;
    for i in expected'Range loop
      if not (abs (actual(i) - expected(i)) < 1.0E-10) then
        raise Program_Error with "fnn_trainer";
      end if;
    end loop;
  end;
end accelerator_fnn_trainer_test;
