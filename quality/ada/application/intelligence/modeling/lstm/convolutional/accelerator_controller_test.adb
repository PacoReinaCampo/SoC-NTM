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

with accelerator_activation_gate_vector;
with accelerator_forget_gate_vector;
with accelerator_input_gate_vector;
with accelerator_output_gate_vector;
with accelerator_state_gate_vector;
with accelerator_hidden_gate_vector;
with accelerator_controller;

procedure accelerator_controller_test is
begin
  declare
    actual : constant accelerator_activation_gate_vector.Vector := accelerator_activation_gate_vector.Evaluate(2, 2, (0.375, 0.75, 0.25, 0.625), (0.5, 0.875, 0.375, 0.75), (0.625, 0.125), (0.75, 0.25), (0.875, 0.375));
    expected : constant accelerator_activation_gate_vector.Vector (0 .. 1) := (0.9496423165987963, 0.8899894234130917);
  begin
    if actual'Length /= expected'Length then raise Program_Error; end if;
    for i in expected'Range loop
      if not (abs (actual(i) - expected(i)) < 1.0E-10) then
        raise Program_Error with "activation_gate_vector";
      end if;
    end loop;
  end;
  declare
    actual : constant accelerator_forget_gate_vector.Vector := accelerator_forget_gate_vector.Evaluate(2, 2, (0.375, 0.75, 0.25, 0.625), (0.5, 0.875, 0.375, 0.75), (0.625, 0.125), (0.75, 0.25), (0.875, 0.375));
    expected : constant accelerator_forget_gate_vector.Vector (0 .. 1) := (0.8615382094310357, 0.8056321889812553);
  begin
    if actual'Length /= expected'Length then raise Program_Error; end if;
    for i in expected'Range loop
      if not (abs (actual(i) - expected(i)) < 1.0E-10) then
        raise Program_Error with "forget_gate_vector";
      end if;
    end loop;
  end;
  declare
    actual : constant accelerator_input_gate_vector.Vector := accelerator_input_gate_vector.Evaluate(2, 2, (0.375, 0.75, 0.25, 0.625), (0.5, 0.875, 0.375, 0.75), (0.625, 0.125), (0.75, 0.25), (0.875, 0.375));
    expected : constant accelerator_input_gate_vector.Vector (0 .. 1) := (0.8615382094310357, 0.8056321889812553);
  begin
    if actual'Length /= expected'Length then raise Program_Error; end if;
    for i in expected'Range loop
      if not (abs (actual(i) - expected(i)) < 1.0E-10) then
        raise Program_Error with "input_gate_vector";
      end if;
    end loop;
  end;
  declare
    actual : constant accelerator_output_gate_vector.Vector := accelerator_output_gate_vector.Evaluate(2, 2, (0.375, 0.75, 0.25, 0.625), (0.5, 0.875, 0.375, 0.75), (0.625, 0.125), (0.75, 0.25), (0.875, 0.375));
    expected : constant accelerator_output_gate_vector.Vector (0 .. 1) := (0.8615382094310357, 0.8056321889812553);
  begin
    if actual'Length /= expected'Length then raise Program_Error; end if;
    for i in expected'Range loop
      if not (abs (actual(i) - expected(i)) < 1.0E-10) then
        raise Program_Error with "output_gate_vector";
      end if;
    end loop;
  end;
  declare
    actual : constant accelerator_state_gate_vector.Vector := accelerator_state_gate_vector.Evaluate(2, (0.25, 0.625), (0.375, 0.75), (0.5, 0.875), (0.625, 0.125));
    expected : constant accelerator_state_gate_vector.Vector (0 .. 1) := (0.359375, 0.640625);
  begin
    if actual'Length /= expected'Length then raise Program_Error; end if;
    for i in expected'Range loop
      if not (abs (actual(i) - expected(i)) < 1.0E-10) then
        raise Program_Error with "state_gate_vector";
      end if;
    end loop;
  end;
  declare
    actual : constant accelerator_hidden_gate_vector.Vector := accelerator_hidden_gate_vector.Evaluate(2, (0.25, 0.625), (0.375, 0.75));
    expected : constant accelerator_hidden_gate_vector.Vector (0 .. 1) := (0.09184449840139092, 0.4159497917620367);
  begin
    if actual'Length /= expected'Length then raise Program_Error; end if;
    for i in expected'Range loop
      if not (abs (actual(i) - expected(i)) < 1.0E-10) then
        raise Program_Error with "hidden_gate_vector";
      end if;
    end loop;
  end;
  declare
    actual : constant accelerator_controller.Vector := accelerator_controller.Evaluate(2, 2, (0.375, 0.75, 0.25, 0.625, 0.125, 0.5, 0.875, 0.375, 0.75, 0.25, 0.625, 0.125, 0.5, 0.875, 0.375, 0.75), (0.5, 0.875, 0.375, 0.75, 0.25, 0.625, 0.125, 0.5, 0.875, 0.375, 0.75, 0.25, 0.625, 0.125, 0.5, 0.875), (0.625, 0.125, 0.5, 0.875, 0.375, 0.75, 0.25, 0.625), (0.75, 0.25), (0.875, 0.375), (0.125, 0.5));
    expected : constant accelerator_controller.Vector (0 .. 1) := (0.6922681498165542, 0.6222660774038885);
  begin
    if actual'Length /= expected'Length then raise Program_Error; end if;
    for i in expected'Range loop
      if not (abs (actual(i) - expected(i)) < 1.0E-10) then
        raise Program_Error with "controller";
      end if;
    end loop;
  end;
end accelerator_controller_test;
