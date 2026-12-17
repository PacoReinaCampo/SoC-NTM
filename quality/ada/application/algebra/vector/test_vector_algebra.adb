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

with accelerator_vector_algebra;

procedure test_vector_algebra is
begin
  declare
    actual : constant accelerator_vector_algebra.Vector := accelerator_vector_algebra.accelerator_vector_multiplication(2, 2, (0.375, 0.75, 0.25, 0.625));
    expected : constant accelerator_vector_algebra.Vector (0 .. 1) := (0.28125, 0.15625);
  begin
    if actual'Length /= expected'Length then raise Program_Error; end if;
    for i in expected'Range loop
      if not (abs (actual(i) - expected(i)) < 1.0E-10) then
        raise Program_Error with "vector_multiplication";
      end if;
    end loop;
  end;
  declare
    actual : constant accelerator_vector_algebra.Vector := accelerator_vector_algebra.accelerator_vector_summation(2, 2, (0.375, 0.75, 0.25, 0.625));
    expected : constant accelerator_vector_algebra.Vector (0 .. 1) := (1.125, 0.875);
  begin
    if actual'Length /= expected'Length then raise Program_Error; end if;
    for i in expected'Range loop
      if not (abs (actual(i) - expected(i)) < 1.0E-10) then
        raise Program_Error with "vector_summation";
      end if;
    end loop;
  end;
  declare
    actual : constant accelerator_vector_algebra.Vector := accelerator_vector_algebra.accelerator_vector_convolution(2, (0.25, 0.625), (0.375, 0.75));
    expected : constant accelerator_vector_algebra.Vector (0 .. 1) := (0.09375, 0.421875);
  begin
    if actual'Length /= expected'Length then raise Program_Error; end if;
    for i in expected'Range loop
      if not (abs (actual(i) - expected(i)) < 1.0E-10) then
        raise Program_Error with "vector_convolution";
      end if;
    end loop;
  end;
  declare
    actual : constant accelerator_vector_algebra.Vector := accelerator_vector_algebra.accelerator_vector_integration(2, (0.25, 0.625), 0.5);
    expected : constant accelerator_vector_algebra.Vector (0 .. 1) := (0.125, 0.4375);
  begin
    if actual'Length /= expected'Length then raise Program_Error; end if;
    for i in expected'Range loop
      if not (abs (actual(i) - expected(i)) < 1.0E-10) then
        raise Program_Error with "vector_integration";
      end if;
    end loop;
  end;
  declare
    actual : constant accelerator_vector_algebra.Vector := accelerator_vector_algebra.accelerator_vector_differentiation(2, (0.25, 0.625), 0.5);
    expected : constant accelerator_vector_algebra.Vector (0 .. 1) := (0.0, 0.75);
  begin
    if actual'Length /= expected'Length then raise Program_Error; end if;
    for i in expected'Range loop
      if not (abs (actual(i) - expected(i)) < 1.0E-10) then
        raise Program_Error with "vector_differentiation";
      end if;
    end loop;
  end;
  declare
    actual : constant accelerator_vector_algebra.Vector := accelerator_vector_algebra.accelerator_vector_softmax(2, (0.25, 0.625));
    expected : constant accelerator_vector_algebra.Vector (0 .. 1) := (1.0, 0.5926665999540698);
  begin
    if actual'Length /= expected'Length then raise Program_Error; end if;
    for i in expected'Range loop
      if not (abs (actual(i) - expected(i)) < 1.0E-10) then
        raise Program_Error with "vector_softmax";
      end if;
    end loop;
  end;
  declare
    actual : constant accelerator_vector_algebra.Vector := (0 => accelerator_vector_algebra.accelerator_dot_product(2, (0.25, 0.625), (0.375, 0.75)));
    expected : constant accelerator_vector_algebra.Vector (0 .. 0) := (0 => 0.5625);
  begin
    if actual'Length /= expected'Length then raise Program_Error; end if;
    for i in expected'Range loop
      if not (abs (actual(i) - expected(i)) < 1.0E-10) then
        raise Program_Error with "dot_product";
      end if;
    end loop;
  end;
  declare
    actual : constant accelerator_vector_algebra.Vector := (0 => accelerator_vector_algebra.accelerator_vector_module(2, (0.25, 0.625)));
    expected : constant accelerator_vector_algebra.Vector (0 .. 0) := (0 => 0.673145600891813);
  begin
    if actual'Length /= expected'Length then raise Program_Error; end if;
    for i in expected'Range loop
      if not (abs (actual(i) - expected(i)) < 1.0E-10) then
        raise Program_Error with "vector_module";
      end if;
    end loop;
  end;
  declare
    actual : constant accelerator_vector_algebra.Vector := (0 => accelerator_vector_algebra.accelerator_vector_cosine_similarity(2, (0.25, 0.625), (0.375, 0.75)));
    expected : constant accelerator_vector_algebra.Vector (0 .. 0) := (0 => 0.9965457582448797);
  begin
    if actual'Length /= expected'Length then raise Program_Error; end if;
    for i in expected'Range loop
      if not (abs (actual(i) - expected(i)) < 1.0E-10) then
        raise Program_Error with "vector_cosine_similarity";
      end if;
    end loop;
  end;
end test_vector_algebra;
