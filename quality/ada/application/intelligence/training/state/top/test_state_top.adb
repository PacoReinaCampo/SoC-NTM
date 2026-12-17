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
with Accelerator_State_Top; use Accelerator_State_Top;
with Ada.Text_IO;

procedure Test_State_Top is
   pragma Assertion_Policy (Check);
   K : constant Real_Matrix := ((1 => 1.0), (1 => -1.0));
   A : constant Real_Matrix := ((1.0, 2.0), (0.0, 1.0));
   B : constant Real_Matrix := ((1.0, 2.0), (3.0, 1.0));
   C : constant Real_Matrix := (1 => (2.0, -1.0));
   D : constant Real_Matrix := (1 => (2.0, 1.0));
   U : constant Real_Matrix := ((1.0, -2.0, 3.0), (2.0, 1.0, 0.0));
   X0 : constant Real_Vector := (1.0, -1.0);
   X : Real_Vector (1 .. 2);
   Y, Scalar : Real_Vector (1 .. 1);
   Pair : Real_Vector (1 .. 2);
   function Cell (V : Long_Float) return Real_Matrix is (1 => (1 => V));
begin
   Accelerator_State_Matrix (K, A, B, C, D, U, X0, 2, X, Y);
   pragma Assert (X = (9.0, -23.0) and Y (1) = 23.5);
   Accelerator_State_Matrix (K, A, B, C, D, U, X0, 0, X, Y);
   pragma Assert (X = X0 and Y (1) = 3.5);
   for Gain in 0 .. 1 loop
      Accelerator_State_Matrix (Cell (Long_Float (Gain)), Cell (2.0), Cell (3.0),
        Cell (4.0), Cell (1.0), Cell (2.0), (1 => 0.0), 2, Scalar, Y);
      pragma Assert (if Gain = 0 then Scalar (1) = 18.0 and Y (1) = 74.0
                     else Scalar (1) = -9.0 and Y (1) = -17.0);
   end loop;
   Accelerator_State_Matrix ((1 => (1.0, 1.0)), Cell (1.0), Cell (2.0),
     ((1 => 1.0), (1 => 3.0)), ((1 => -1.0), (1 => 1.0)),
     (1 => (1.0, 2.0, 3.0)), (1 => 2.0), 2, Scalar, Pair);
   pragma Assert (Scalar (1) = 88.0 and Pair = (437.0, -85.0));
   Ada.Text_IO.Put_Line ("PASS state top");
end Test_State_Top;
