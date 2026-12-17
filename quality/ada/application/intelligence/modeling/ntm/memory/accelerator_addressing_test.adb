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

with accelerator_vector_content_based_addressing;
with accelerator_matrix_content_based_addressing;
with accelerator_addressing;

procedure accelerator_addressing_test is
begin
  declare
    actual : constant accelerator_vector_content_based_addressing.Vector := accelerator_vector_content_based_addressing.Evaluate(2, 2, (0.375, 0.75), 0.5, (0.625, 0.125, 0.5, 0.875));
    expected : constant accelerator_vector_content_based_addressing.Vector (0 .. 1) := (1.0, 0.5479174571414954);
  begin
    if actual'Length /= expected'Length then raise Program_Error; end if;
    for i in expected'Range loop
      if not (abs (actual(i) - expected(i)) < 1.0E-10) then
        raise Program_Error with "vector_content_based_addressing";
      end if;
    end loop;
  end;
  declare
    actual : constant accelerator_matrix_content_based_addressing.Vector := accelerator_matrix_content_based_addressing.Evaluate(2, 2, 2, (0.5, 0.875, 0.375, 0.75), (0.625, 0.125), (0.75, 0.25, 0.625, 0.125));
    expected : constant accelerator_matrix_content_based_addressing.Vector (0 .. 3) := (1.0, 0.48618155591529183, 0.2605190043801861, 0.20477305243769692);
  begin
    if actual'Length /= expected'Length then raise Program_Error; end if;
    for i in expected'Range loop
      if not (abs (actual(i) - expected(i)) < 1.0E-10) then
        raise Program_Error with "matrix_content_based_addressing";
      end if;
    end loop;
  end;
  declare
    actual : constant accelerator_addressing.Vector := accelerator_addressing.Evaluate(2, 2, (0.375, 0.75), 0.5, 0.5, (0.75, 0.25), 1.25, (0.125, 0.5, 0.875, 0.375), (0.25, 0.625));
    expected : constant accelerator_addressing.Vector (0 .. 1) := (0.4401839684682953, 0.5598160315317047);
  begin
    if actual'Length /= expected'Length then raise Program_Error; end if;
    for i in expected'Range loop
      if not (abs (actual(i) - expected(i)) < 1.0E-10) then
        raise Program_Error with "addressing";
      end if;
    end loop;
  end;

  -- PU-NTM reset case.
  declare
    actual : constant accelerator_addressing.Vector := accelerator_addressing.Evaluate_Frame
      (2, 1, 1, (0 => 0.375), (0 => 0.0), (0 => 0.25), (0.375, 0.125), (0 => 0.0), (0.25,
       0.125), (0.375, 0.375));
    expected : constant accelerator_addressing.Vector := (0.5, 0.5);
  begin
    for i in expected'Range loop
      if not (abs (actual (i) - expected (i)) < 1.0E-10) then
        raise Program_Error with "addressing frame";
      end if;
    end loop;
  end;

  -- PU-NTM asymmetric multi-head case.
  declare
    actual : constant accelerator_addressing.Vector := accelerator_addressing.Evaluate_Frame
      (3, 2, 2, (0.25, 0.25, 0.375, 0.0), (0.25, 0.125), (0.5, 0.5), (0.0, 0.25, 0.5, 0.0, 0.5,
       0.0), (1.0, 1.25), (0.375, 0.125, 0.375, 0.5, 0.5, 0.0), (0.375, 0.0, 0.0, 0.25,
       0.375, 0.25));
    expected : constant accelerator_addressing.Vector := (0.0, 0.29691404641046865, 0.7030859535895313, 0.0, 0.4551059056587813, 0.5448940943412186);
  begin
    for i in expected'Range loop
      if not (abs (actual (i) - expected (i)) < 1.0E-10) then
        raise Program_Error with "addressing frame";
      end if;
    end loop;
  end;
end accelerator_addressing_test;
