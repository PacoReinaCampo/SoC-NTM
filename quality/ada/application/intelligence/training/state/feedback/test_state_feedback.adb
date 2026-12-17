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
--              Discrete-time state-space model                                  --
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

with Ada.Numerics.Long_Real_Arrays; use Ada.Numerics.Long_Real_Arrays;
with Accelerator_State_Feedback; use Accelerator_State_Feedback;
with Ada.Text_IO;

procedure Test_State_Feedback is
   pragma Assertion_Policy (Check);
   K : constant Real_Matrix := ((1 => 1.0), (1 => -1.0));
   A : constant Real_Matrix := ((1.0, 2.0), (0.0, 1.0));
   B : constant Real_Matrix := ((1.0, 2.0), (3.0, 1.0));
   C : constant Real_Matrix := (1 => (2.0, -1.0));
   D : constant Real_Matrix := (1 => (2.0, 1.0));
begin
   pragma Assert (Accelerator_State_Matrix_State (K, A, B, C, D) = ((2.0, 1.5), (-2.0, 2.0)));
   pragma Assert (Accelerator_State_Matrix_Input (K, B, D) = ((2.0, 2.5), (1.0, 0.0)));
   pragma Assert (Accelerator_State_Matrix_Output (K, C, D) = (1 => (1.0, -0.5)));
   pragma Assert (Accelerator_State_Matrix_Feedforward (K, D) = (1 => (1.0, 0.5)));
   begin
      pragma Assert (Accelerator_State_Matrix_Feedforward (((1 => 0.0), (1 => -1.0)), D) = D);
      raise Program_Error with "Singular loop accepted";
   exception
      when Constraint_Error => null;
   end;
   Ada.Text_IO.Put_Line ("PASS state feedback");
end Test_State_Feedback;
