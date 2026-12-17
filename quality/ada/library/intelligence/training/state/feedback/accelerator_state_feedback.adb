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

package body Accelerator_State_Feedback is
   function Loop_Matrix (K, D : Real_Matrix) return Real_Matrix is
   begin
      if D'Length (1) = 0 or D'Length (2) = 0 or
        K'Length (1) /= D'Length (2) or K'Length (2) /= D'Length (1)
      then
         raise Constraint_Error with "Incompatible feedback dimensions";
      end if;
      return Unit_Matrix (D'Length (1), D'First (1), K'First (2)) + D * K;
   end Loop_Matrix;

   function Accelerator_State_Matrix_Feedforward (K, D : Real_Matrix) return Real_Matrix is
   begin
      return Solve (Loop_Matrix (K, D), D);
   end Accelerator_State_Matrix_Feedforward;

   function Accelerator_State_Matrix_Input (K, B, D : Real_Matrix) return Real_Matrix is
   begin
      return B - B * K * Accelerator_State_Matrix_Feedforward (K, D);
   end Accelerator_State_Matrix_Input;

   function Accelerator_State_Matrix_Output (K, C, D : Real_Matrix) return Real_Matrix is
   begin
      return Solve (Loop_Matrix (K, D), C);
   end Accelerator_State_Matrix_Output;

   function Accelerator_State_Matrix_State (K, A, B, C, D : Real_Matrix) return Real_Matrix is
   begin
      return A - B * K * Accelerator_State_Matrix_Output (K, C, D);
   end Accelerator_State_Matrix_State;

end Accelerator_State_Feedback;
