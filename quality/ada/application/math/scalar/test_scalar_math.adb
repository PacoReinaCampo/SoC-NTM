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

with accelerator_scalar_math;

procedure test_scalar_math is
begin
  declare
    actual : constant accelerator_scalar_math.Vector := (0 => accelerator_scalar_math.accelerator_scalar_logistic_function(0.5));
    expected : constant accelerator_scalar_math.Vector (0 .. 0) := (0 => 0.6224593312018546);
  begin
    if actual'Length /= expected'Length then raise Program_Error; end if;
    for i in expected'Range loop
      if not (abs (actual(i) - expected(i)) < 1.0E-10) then
        raise Program_Error with "scalar_logistic_function";
      end if;
    end loop;
  end;
  declare
    actual : constant accelerator_scalar_math.Vector := (0 => accelerator_scalar_math.accelerator_scalar_oneplus_function(0.5));
    expected : constant accelerator_scalar_math.Vector (0 .. 0) := (0 => 1.9740769841801067);
  begin
    if actual'Length /= expected'Length then raise Program_Error; end if;
    for i in expected'Range loop
      if not (abs (actual(i) - expected(i)) < 1.0E-10) then
        raise Program_Error with "scalar_oneplus_function";
      end if;
    end loop;
  end;
  declare
    actual : constant accelerator_scalar_math.Vector := (0 => accelerator_scalar_math.accelerator_scalar_cosh_function(0.5));
    expected : constant accelerator_scalar_math.Vector (0 .. 0) := (0 => 1.1276259652063807);
  begin
    if actual'Length /= expected'Length then raise Program_Error; end if;
    for i in expected'Range loop
      if not (abs (actual(i) - expected(i)) < 1.0E-10) then
        raise Program_Error with "scalar_cosh_function";
      end if;
    end loop;
  end;
  declare
    actual : constant accelerator_scalar_math.Vector := (0 => accelerator_scalar_math.accelerator_scalar_sinh_function(0.5));
    expected : constant accelerator_scalar_math.Vector (0 .. 0) := (0 => 0.5210953054937474);
  begin
    if actual'Length /= expected'Length then raise Program_Error; end if;
    for i in expected'Range loop
      if not (abs (actual(i) - expected(i)) < 1.0E-10) then
        raise Program_Error with "scalar_sinh_function";
      end if;
    end loop;
  end;
  declare
    actual : constant accelerator_scalar_math.Vector := (0 => accelerator_scalar_math.accelerator_scalar_tanh_function(0.5));
    expected : constant accelerator_scalar_math.Vector (0 .. 0) := (0 => 0.46211715726000974);
  begin
    if actual'Length /= expected'Length then raise Program_Error; end if;
    for i in expected'Range loop
      if not (abs (actual(i) - expected(i)) < 1.0E-10) then
        raise Program_Error with "scalar_tanh_function";
      end if;
    end loop;
  end;
  declare
    actual : constant accelerator_scalar_math.Vector := (0 => accelerator_scalar_math.accelerator_scalar_exponentiator_function(0.5));
    expected : constant accelerator_scalar_math.Vector (0 .. 0) := (0 => 1.6487212707001282);
  begin
    if actual'Length /= expected'Length then raise Program_Error; end if;
    for i in expected'Range loop
      if not (abs (actual(i) - expected(i)) < 1.0E-10) then
        raise Program_Error with "scalar_exponentiator_function";
      end if;
    end loop;
  end;
  declare
    actual : constant accelerator_scalar_math.Vector := (0 => accelerator_scalar_math.accelerator_scalar_logarithm_function(0.5));
    expected : constant accelerator_scalar_math.Vector (0 .. 0) := (0 => (-0.6931471805599453));
  begin
    if actual'Length /= expected'Length then raise Program_Error; end if;
    for i in expected'Range loop
      if not (abs (actual(i) - expected(i)) < 1.0E-10) then
        raise Program_Error with "scalar_logarithm_function";
      end if;
    end loop;
  end;
  declare
    actual : constant accelerator_scalar_math.Vector := (0 => accelerator_scalar_math.accelerator_scalar_mean_function(2, (0.25, 0.625)));
    expected : constant accelerator_scalar_math.Vector (0 .. 0) := (0 => 0.4375);
  begin
    if actual'Length /= expected'Length then raise Program_Error; end if;
    for i in expected'Range loop
      if not (abs (actual(i) - expected(i)) < 1.0E-10) then
        raise Program_Error with "scalar_mean_function";
      end if;
    end loop;
  end;
  declare
    actual : constant accelerator_scalar_math.Vector := (0 => accelerator_scalar_math.accelerator_scalar_deviation_function(2, (0.25, 0.625), 0.5));
    expected : constant accelerator_scalar_math.Vector (0 .. 0) := (0 => 0.19764235376052372);
  begin
    if actual'Length /= expected'Length then raise Program_Error; end if;
    for i in expected'Range loop
      if not (abs (actual(i) - expected(i)) < 1.0E-10) then
        raise Program_Error with "scalar_deviation_function";
      end if;
    end loop;
  end;
end test_scalar_math;
