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

with accelerator_scalar_arithmetic;

procedure test_scalar_arithmetic is
begin
  declare
    actual : constant accelerator_scalar_arithmetic.Vector := (0 => accelerator_scalar_arithmetic.accelerator_scalar_adder(0.5, 0.5));
    expected : constant accelerator_scalar_arithmetic.Vector (0 .. 0) := (0 => 1.0);
  begin
    if actual'Length /= expected'Length then raise Program_Error; end if;
    for i in expected'Range loop
      if not (abs (actual(i) - expected(i)) < 1.0E-10) then
        raise Program_Error with "scalar_adder";
      end if;
    end loop;
  end;
  declare
    actual : constant accelerator_scalar_arithmetic.Vector := (0 => accelerator_scalar_arithmetic.accelerator_scalar_subtractor(0.5, 0.5));
    expected : constant accelerator_scalar_arithmetic.Vector (0 .. 0) := (0 => 0.0);
  begin
    if actual'Length /= expected'Length then raise Program_Error; end if;
    for i in expected'Range loop
      if not (abs (actual(i) - expected(i)) < 1.0E-10) then
        raise Program_Error with "scalar_subtractor";
      end if;
    end loop;
  end;
  declare
    actual : constant accelerator_scalar_arithmetic.Vector := (0 => accelerator_scalar_arithmetic.accelerator_scalar_multiplier(0.5, 0.5));
    expected : constant accelerator_scalar_arithmetic.Vector (0 .. 0) := (0 => 0.25);
  begin
    if actual'Length /= expected'Length then raise Program_Error; end if;
    for i in expected'Range loop
      if not (abs (actual(i) - expected(i)) < 1.0E-10) then
        raise Program_Error with "scalar_multiplier";
      end if;
    end loop;
  end;
  declare
    actual : constant accelerator_scalar_arithmetic.Vector := (0 => accelerator_scalar_arithmetic.accelerator_scalar_divider(0.5, 0.5));
    expected : constant accelerator_scalar_arithmetic.Vector (0 .. 0) := (0 => 1.0);
  begin
    if actual'Length /= expected'Length then raise Program_Error; end if;
    for i in expected'Range loop
      if not (abs (actual(i) - expected(i)) < 1.0E-10) then
        raise Program_Error with "scalar_divider";
      end if;
    end loop;
  end;
end test_scalar_arithmetic;
