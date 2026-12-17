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

with accelerator_vector_arithmetic;

procedure test_vector_arithmetic is
begin
  declare
    actual : constant accelerator_vector_arithmetic.Vector := accelerator_vector_arithmetic.accelerator_vector_adder(2, (0.25, 0.625), (0.375, 0.75));
    expected : constant accelerator_vector_arithmetic.Vector (0 .. 1) := (0.625, 1.375);
  begin
    if actual'Length /= expected'Length then raise Program_Error; end if;
    for i in expected'Range loop
      if not (abs (actual(i) - expected(i)) < 1.0E-10) then
        raise Program_Error with "vector_adder";
      end if;
    end loop;
  end;
  declare
    actual : constant accelerator_vector_arithmetic.Vector := accelerator_vector_arithmetic.accelerator_vector_subtractor(2, (0.25, 0.625), (0.375, 0.75));
    expected : constant accelerator_vector_arithmetic.Vector (0 .. 1) := ((-0.125), (-0.125));
  begin
    if actual'Length /= expected'Length then raise Program_Error; end if;
    for i in expected'Range loop
      if not (abs (actual(i) - expected(i)) < 1.0E-10) then
        raise Program_Error with "vector_subtractor";
      end if;
    end loop;
  end;
  declare
    actual : constant accelerator_vector_arithmetic.Vector := accelerator_vector_arithmetic.accelerator_vector_multiplier(2, (0.25, 0.625), (0.375, 0.75));
    expected : constant accelerator_vector_arithmetic.Vector (0 .. 1) := (0.09375, 0.46875);
  begin
    if actual'Length /= expected'Length then raise Program_Error; end if;
    for i in expected'Range loop
      if not (abs (actual(i) - expected(i)) < 1.0E-10) then
        raise Program_Error with "vector_multiplier";
      end if;
    end loop;
  end;
  declare
    actual : constant accelerator_vector_arithmetic.Vector := accelerator_vector_arithmetic.accelerator_vector_divider(2, (0.25, 0.625), (0.375, 0.75));
    expected : constant accelerator_vector_arithmetic.Vector (0 .. 1) := (0.6666666666666666, 0.8333333333333334);
  begin
    if actual'Length /= expected'Length then raise Program_Error; end if;
    for i in expected'Range loop
      if not (abs (actual(i) - expected(i)) < 1.0E-10) then
        raise Program_Error with "vector_divider";
      end if;
    end loop;
  end;
end test_vector_arithmetic;
