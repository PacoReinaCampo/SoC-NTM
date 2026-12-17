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

with accelerator_interface_vector;
with accelerator_interface_matrix;
with accelerator_output_vector;
with accelerator_interface_top;
with accelerator_top;

procedure accelerator_top_test is
begin
  declare
    actual : constant accelerator_interface_vector.Vector := accelerator_interface_vector.Evaluate(2, 2, (0.375, 0.75, 0.25, 0.625), (0.5, 0.875));
    expected : constant accelerator_interface_vector.Vector (0 .. 1) := (0.84375, 0.671875);
  begin
    if actual'Length /= expected'Length then raise Program_Error; end if;
    for i in expected'Range loop
      if not (abs (actual(i) - expected(i)) < 1.0E-10) then
        raise Program_Error with "interface_vector";
      end if;
    end loop;
  end;
  declare
    actual : constant accelerator_interface_matrix.Vector := accelerator_interface_matrix.Evaluate(2, 2, 2, (0.5, 0.875, 0.375, 0.75, 0.25, 0.625, 0.125, 0.5), (0.625, 0.125));
    expected : constant accelerator_interface_matrix.Vector (0 .. 3) := (0.421875, 0.328125, 0.234375, 0.140625);
  begin
    if actual'Length /= expected'Length then raise Program_Error; end if;
    for i in expected'Range loop
      if not (abs (actual(i) - expected(i)) < 1.0E-10) then
        raise Program_Error with "interface_matrix";
      end if;
    end loop;
  end;
  declare
    actual : constant accelerator_output_vector.Vector := accelerator_output_vector.Evaluate(2, 2, 2, 2, (0.625, 0.125, 0.5, 0.875, 0.375, 0.75, 0.25, 0.625), (0.75, 0.25, 0.625, 0.125), (0.875, 0.375, 0.75, 0.25), (0.125, 0.5));
    expected : constant accelerator_output_vector.Vector (0 .. 1) := (1.21875, 0.921875);
  begin
    if actual'Length /= expected'Length then raise Program_Error; end if;
    for i in expected'Range loop
      if not (abs (actual(i) - expected(i)) < 1.0E-10) then
        raise Program_Error with "output_vector";
      end if;
    end loop;
  end;
  declare
    actual : constant accelerator_interface_top.Vector := accelerator_interface_top.Evaluate(2, 2, 2, (0.5, 0.875, 0.375, 0.75), (0.625, 0.125, 0.5, 0.875));
    expected : constant accelerator_interface_top.Vector (0 .. 3) := (0.5495692405381538, 0.5775845567710773, 0.551230753215612, 0.5676154807063281);
  begin
    if actual'Length /= expected'Length then raise Program_Error; end if;
    for i in expected'Range loop
      if not (abs (actual(i) - expected(i)) < 1.0E-10) then
        raise Program_Error with "interface_top";
      end if;
    end loop;
  end;
  declare
    actual : constant accelerator_top.Vector := accelerator_top.Evaluate(2, 2, 2, 2, 2, (0.75, 0.25, 0.625, 0.125), (0.875, 0.375, 0.75, 0.25), (0.125, 0.5, 0.875, 0.375, 0.75, 0.25, 0.625, 0.125), (0.25, 0.625, 0.125, 0.5), (0.375, 0.75));
    expected : constant accelerator_top.Vector (0 .. 1) := (1.6527512663613795, 1.6605634716932394);
  begin
    if actual'Length /= expected'Length then raise Program_Error; end if;
    for i in expected'Range loop
      if not (abs (actual(i) - expected(i)) < 1.0E-10) then
        raise Program_Error with "top";
      end if;
    end loop;
  end;

  -- PU-NTM reset case.
  declare
    actual : constant accelerator_top.Vector := accelerator_top.Evaluate_Frame
      (1, 1, 1, 1, 1, 1, (0 => 0.0), (0 => 0.0), (0 => 0.0), (1.0, 1.0), (0.0, 0.0, 0.0, 0.0,
       0.0), (0 => 0.0), (0 => 0.0), (0 => 1.0), (0 => 0.0));
    expected : constant accelerator_top.Vector := (0 => 0.5);
  begin
    for i in expected'Range loop
      if not (abs (actual (i) - expected (i)) < 1.0E-10) then
        raise Program_Error with "top frame";
      end if;
    end loop;
  end;

  -- PU-NTM asymmetric multi-head case.
  declare
    actual : constant accelerator_top.Vector := accelerator_top.Evaluate_Frame
      (2, 1, 2, 1, 2, 2, (0.25, 0.375, -0.125, 0.5), (-0.25, -0.25, -0.5, 0.25), (-0.375,
       0.125, 0.25, 0.25), (0.25, 0.5, -0.375, -0.125), (-0.25, -0.125, -0.125, 0.0,
       0.125, 0.0, -0.375, -0.125, 0.0, -0.5, 0.375, 0.0, 0.5, 0.5, -0.125, -0.25, 0.25,
       0.25, -0.25, 0.125, 0.0, -0.125, -0.125, -0.125), (-0.25, -0.25), (0.125, -0.25),
       (0.125, 0.375), (0.125, 0.0));
    expected : constant accelerator_top.Vector := (0 => 0.04124624017575229);
  begin
    for i in expected'Range loop
      if not (abs (actual (i) - expected (i)) < 1.0E-10) then
        raise Program_Error with "top frame";
      end if;
    end loop;
  end;
end accelerator_top_test;
