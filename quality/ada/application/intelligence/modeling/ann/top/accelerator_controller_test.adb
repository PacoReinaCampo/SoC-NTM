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

with accelerator_encoder;
with accelerator_decoder;
with accelerator_controller;

procedure accelerator_controller_test is
begin
  declare
    actual : constant accelerator_encoder.Vector := accelerator_encoder.Evaluate(2, 2, 2, (0.5, 0.875, 0.375, 0.75), (0.625, 0.125, 0.5, 0.875), (0.75, 0.25), (0.875, 0.375, 0.75, 0.25), (0.125, 0.5));
    expected : constant accelerator_encoder.Vector (0 .. 3) := (4.362911282202197, 3.4721621839750583, 4.019231997924101, 3.262026850159308);
  begin
    if actual'Length /= expected'Length then raise Program_Error; end if;
    for i in expected'Range loop
      if not (abs (actual(i) - expected(i)) < 1.0E-10) then
        raise Program_Error with "encoder";
      end if;
    end loop;
  end;
  declare
    actual : constant accelerator_decoder.Vector := accelerator_decoder.Evaluate(2, 2, 2, 2, (0.625, 0.125, 0.5, 0.875), (0.75, 0.25, 0.625, 0.125), (0.875, 0.375, 0.75, 0.25), (0.125, 0.5), (0.25, 0.625, 0.125, 0.5), (0.375, 0.75));
    expected : constant accelerator_decoder.Vector (0 .. 3) := (2.2013160959508995, 2.5448602452282527, 2.2097321960526215, 3.652385891703585);
  begin
    if actual'Length /= expected'Length then raise Program_Error; end if;
    for i in expected'Range loop
      if not (abs (actual(i) - expected(i)) < 1.0E-10) then
        raise Program_Error with "decoder";
      end if;
    end loop;
  end;
  declare
    actual : constant accelerator_controller.Vector := accelerator_controller.Evaluate(2, 2, 2, 2, 2, (0.75, 0.25, 0.625, 0.125), (0.875, 0.375, 0.75, 0.25), (0.125, 0.5, 0.875, 0.375), (0.25, 0.625), (0.375, 0.75, 0.25, 0.625), (0.5, 0.875), (0.625, 0.125, 0.5, 0.875));
    expected : constant accelerator_controller.Vector (0 .. 3) := (3.3430778363759375, 3.1158387566631927, 3.0735327856632733, 2.8381926251914047);
  begin
    if actual'Length /= expected'Length then raise Program_Error; end if;
    for i in expected'Range loop
      if not (abs (actual(i) - expected(i)) < 1.0E-10) then
        raise Program_Error with "controller";
      end if;
    end loop;
  end;

  -- Two-position PU-NTM frame.
  declare
    actual : constant accelerator_controller.Vector := accelerator_controller.Evaluate_Frame
      (2, 2, 1, 1, 2, 2, (1.0, 0.5, -0.5, 1.0), (1.0, -1.0), (1.0, 0.0, 0.0, 1.0), (0.0, 1.0,
       1.0, 0.0), (0.5, 0.0, 0.0, 0.25), (1.0, 1.0), (0.5, -0.25), (0 => 0.5), (1.0,
       -1.0), (1.0, -1.0), (0.25, -0.5));
    expected : constant accelerator_controller.Vector := (0.8914906474564809, 0.5575090141074612);
  begin
    for i in expected'Range loop
      if not (abs (actual (i) - expected (i)) < 1.0E-10) then
        raise Program_Error with "controller frame";
      end if;
    end loop;
  end;

  -- Two-position PU-NTM frame.
  declare
    actual : constant accelerator_decoder.Vector := accelerator_decoder.Evaluate_Frame
      (2, 2, 1, 1, 2, 2, (1.0, 0.5, -0.5, 1.0), (1.0, -1.0), (1.0, 0.0, 0.0, 1.0), (0.0, 1.0,
       1.0, 0.0), (0.5, 0.0, 0.0, 0.25), (0.5, -0.25), (0 => 0.5), (1.0, -1.0), (1.0,
       -1.0), (0.25, -0.5), (1.0, 1.0));
    expected : constant accelerator_decoder.Vector := (0.7513935786809519, 0.3167081425530559);
  begin
    for i in expected'Range loop
      if not (abs (actual (i) - expected (i)) < 1.0E-10) then
        raise Program_Error with "decoder frame";
      end if;
    end loop;
  end;

  -- Two-position PU-NTM frame.
  declare
    actual : constant accelerator_encoder.Vector := accelerator_encoder.Evaluate_Frame
      (2, 2, 1, 1, 2, 2, (1.0, 0.5, -0.5, 1.0), (1.0, -1.0), (1.0, 0.0, 0.0, 1.0), (0.0, 1.0,
       1.0, 0.0), (0.5, 0.0, 0.0, 0.25), (1.0, 1.0), (0.5, -0.25), (0 => 0.5), (1.0,
       -1.0), (1.0, -1.0), (0.25, -0.5));
    expected : constant accelerator_encoder.Vector := (0.9708026193210854, 0.22703260871745434);
  begin
    for i in expected'Range loop
      if not (abs (actual (i) - expected (i)) < 1.0E-10) then
        raise Program_Error with "encoder frame";
      end if;
    end loop;
  end;

  -- Two-position PU-NTM frame with all positions masked.
  declare
    actual : constant accelerator_decoder.Vector := accelerator_decoder.Evaluate_Frame
      (2, 2, 1, 1, 2, 2, (1.0, 0.5, -0.5, 1.0), (1.0, -1.0), (1.0, 0.0, 0.0, 1.0), (0.0, 1.0,
       1.0, 0.0), (0.5, 0.0, 0.0, 0.25), (0.75, -0.25), (0 => 0.75), (1.0, -1.0), (1.0,
       -1.0), (0.25, -0.5), (0.0, 0.0));
    expected : constant accelerator_decoder.Vector := (0.6513548646660543, 0.34864513533394575);
  begin
    for i in expected'Range loop
      if not (abs (actual (i) - expected (i)) < 1.0E-10) then
        raise Program_Error with "decoder frame";
      end if;
    end loop;
  end;
end accelerator_controller_test;
