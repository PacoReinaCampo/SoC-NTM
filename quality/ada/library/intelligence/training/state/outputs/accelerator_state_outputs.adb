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

with Accelerator_State_Feedback; use Accelerator_State_Feedback;

package body Accelerator_State_Outputs is
   procedure Evaluate
     (K, A, B, C, D, U : Real_Matrix;
      Initial_X : Real_Vector; Steps : Natural;
      X, Y : out Real_Vector) is
      N : constant Natural := A'Length (1);
      M : constant Natural := B'Length (2);
      P : constant Natural := C'Length (1);

      function Sample (J : Natural) return Real_Vector is
         Col : constant Integer := U'First (2) + (if U'Length (2) = 1 then 0 else J);
         V : Real_Vector (U'Range (1));
      begin
         for I in V'Range loop
            V (I) := U (I, Col);
         end loop;
         return V;
      end Sample;
   begin
      if N = 0 or A'Length (2) /= N or B'Length (1) /= N or C'Length (2) /= N
        or D'Length (1) /= P or D'Length (2) /= M or U'Length (1) /= M
        or Initial_X'Length /= N or X'Length /= N or Y'Length /= P
        or (U'Length (2) /= 1 and U'Length (2) <= Steps)
      then
         raise Constraint_Error with "Invalid plant or sample dimensions";
      end if;
      declare
         Cy : constant Real_Matrix := Accelerator_State_Matrix_Output (K, C, D);
         Dy : constant Real_Matrix := Accelerator_State_Matrix_Feedforward (K, D);
         Ax : constant Real_Matrix := A - B * K * Cy;
         Bx : constant Real_Matrix := B - B * K * Dy;
         Current : Real_Vector := Initial_X;
      begin
         for J in 1 .. Steps loop
            Current := Ax * Current + Bx * Sample (J - 1);
         end loop;
         X := Current;
         Y := Cy * Current + Dy * Sample (Steps);
      end;
   end Evaluate;

   function Accelerator_State_Vector_State
     (K, A, B, C, D, U : Real_Matrix;
      Initial_X : Real_Vector; Steps : Natural) return Real_Vector is
      X : Real_Vector (A'Range (1));
      Y : Real_Vector (C'Range (1));
   begin
      Evaluate (K, A, B, C, D, U, Initial_X, Steps, X, Y);
      return X;
   end Accelerator_State_Vector_State;

   function Accelerator_State_Vector_Output
     (K, A, B, C, D, U : Real_Matrix;
      Initial_X : Real_Vector; Steps : Natural) return Real_Vector is
      X : Real_Vector (A'Range (1));
      Y : Real_Vector (C'Range (1));
   begin
      Evaluate (K, A, B, C, D, U, Initial_X, Steps, X, Y);
      return Y;
   end Accelerator_State_Vector_Output;
end Accelerator_State_Outputs;
