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

with accelerator_keys_vector;
with accelerator_queries_vector;
with accelerator_values_vector;
with accelerator_inputs_vector;

procedure accelerator_inputs_test is
begin
  declare
    actual : constant accelerator_keys_vector.Vector := accelerator_keys_vector.Evaluate(2, 2, 2, (0.5, 0.875, 0.375, 0.75), (0.625, 0.125, 0.5, 0.875));
    expected : constant accelerator_keys_vector.Vector (0 .. 3) := (0.359375, 0.640625, 0.578125, 1.09375);
  begin
    if actual'Length /= expected'Length then raise Program_Error; end if;
    for i in expected'Range loop
      if not (abs (actual(i) - expected(i)) < 1.0E-10) then
        raise Program_Error with "keys_vector";
      end if;
    end loop;
  end;
  declare
    actual : constant accelerator_queries_vector.Vector := accelerator_queries_vector.Evaluate(2, 2, 2, (0.5, 0.875, 0.375, 0.75), (0.625, 0.125, 0.5, 0.875));
    expected : constant accelerator_queries_vector.Vector (0 .. 3) := (0.359375, 0.640625, 0.578125, 1.09375);
  begin
    if actual'Length /= expected'Length then raise Program_Error; end if;
    for i in expected'Range loop
      if not (abs (actual(i) - expected(i)) < 1.0E-10) then
        raise Program_Error with "queries_vector";
      end if;
    end loop;
  end;
  declare
    actual : constant accelerator_values_vector.Vector := accelerator_values_vector.Evaluate(2, 2, 2, (0.5, 0.875, 0.375, 0.75), (0.625, 0.125, 0.5, 0.875));
    expected : constant accelerator_values_vector.Vector (0 .. 3) := (0.359375, 0.640625, 0.578125, 1.09375);
  begin
    if actual'Length /= expected'Length then raise Program_Error; end if;
    for i in expected'Range loop
      if not (abs (actual(i) - expected(i)) < 1.0E-10) then
        raise Program_Error with "values_vector";
      end if;
    end loop;
  end;
  declare
    actual : constant accelerator_inputs_vector.Vector := accelerator_inputs_vector.Evaluate(2, 2, 2, (0.5, 0.875, 0.375, 0.75), (0.625, 0.125, 0.5, 0.875), (0.75, 0.25));
    expected : constant accelerator_inputs_vector.Vector (0 .. 3) := (1.109375, 0.890625, 1.328125, 1.34375);
  begin
    if actual'Length /= expected'Length then raise Program_Error; end if;
    for i in expected'Range loop
      if not (abs (actual(i) - expected(i)) < 1.0E-10) then
        raise Program_Error with "inputs_vector";
      end if;
    end loop;
  end;

  -- Two-position PU-NTM frame.
  declare
    actual : constant accelerator_values_vector.Vector := accelerator_values_vector.Evaluate_Frame
      (2, 2, (0.5, 0.0, 0.0, 0.25), (1.0, -1.0));
    expected : constant accelerator_values_vector.Vector := (0.5, -0.25);
  begin
    for i in expected'Range loop
      if not (abs (actual (i) - expected (i)) < 1.0E-10) then
        raise Program_Error with "values_vector frame";
      end if;
    end loop;
  end;

  -- Two-position PU-NTM frame.
  declare
    actual : constant accelerator_queries_vector.Vector := accelerator_queries_vector.Evaluate_Frame
      (2, (0.0, 1.0, 1.0, 0.0), (0.25, -0.5));
    expected : constant accelerator_queries_vector.Vector := (-0.5, 0.25);
  begin
    for i in expected'Range loop
      if not (abs (actual (i) - expected (i)) < 1.0E-10) then
        raise Program_Error with "queries_vector frame";
      end if;
    end loop;
  end;

  -- Two-position PU-NTM frame.
  declare
    actual : constant accelerator_inputs_vector.Vector := accelerator_inputs_vector.Evaluate_Frame
      (2, 2, (1.0, 0.5, -0.5, 1.0), (1.0, 1.0), (0.5, -0.25));
    expected : constant accelerator_inputs_vector.Vector := (1.375, 0.5);
  begin
    for i in expected'Range loop
      if not (abs (actual (i) - expected (i)) < 1.0E-10) then
        raise Program_Error with "inputs_vector frame";
      end if;
    end loop;
  end;

  -- Two-position PU-NTM frame.
  declare
    actual : constant accelerator_keys_vector.Vector := accelerator_keys_vector.Evaluate_Frame
      (2, 2, (1.0, 0.5, -0.5, 1.0), (0.5, -0.25));
    expected : constant accelerator_keys_vector.Vector := (0.375, -0.5);
  begin
    for i in expected'Range loop
      if not (abs (actual (i) - expected (i)) < 1.0E-10) then
        raise Program_Error with "keys_vector frame";
      end if;
    end loop;
  end;
end accelerator_inputs_test;
