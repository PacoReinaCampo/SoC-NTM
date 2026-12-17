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
with accelerator_sort_vector;
with accelerator_allocation_weighting;
with accelerator_addressing;
with accelerator_forward_weighting;
with accelerator_backward_weighting;
with accelerator_memory_matrix;
with accelerator_memory_retention_vector;
with accelerator_precedence_weighting;
with accelerator_temporal_link_matrix;
with accelerator_usage_vector;

procedure accelerator_memory_test is
begin
  declare
    actual : constant accelerator_vector_content_based_addressing.Vector := accelerator_vector_content_based_addressing.Evaluate(2, 2, (0.375, 0.75), 0.5, (0.625, 0.125, 0.5, 0.875));
    expected : constant accelerator_vector_content_based_addressing.Vector (0 .. 1) := (0.4520825428991534, 0.5479174571008466);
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
    expected : constant accelerator_matrix_content_based_addressing.Vector (0 .. 3) := (0.5138184442206989, 0.4861815557793012, 0.5029114098607035, 0.4970885901392965);
  begin
    if actual'Length /= expected'Length then raise Program_Error; end if;
    for i in expected'Range loop
      if not (abs (actual(i) - expected(i)) < 1.0E-10) then
        raise Program_Error with "matrix_content_based_addressing";
      end if;
    end loop;
  end;
  declare
    actual : constant accelerator_sort_vector.Vector := accelerator_sort_vector.Evaluate(2, (0.25, 0.625));
    expected : constant accelerator_sort_vector.Vector (0 .. 1) := (0.0, 1.0);
  begin
    if actual'Length /= expected'Length then raise Program_Error; end if;
    for i in expected'Range loop
      if not (abs (actual(i) - expected(i)) < 1.0E-10) then
        raise Program_Error with "sort_vector";
      end if;
    end loop;
  end;
  declare
    actual : constant accelerator_allocation_weighting.Vector := accelerator_allocation_weighting.Evaluate(2, (0.25, 0.625));
    expected : constant accelerator_allocation_weighting.Vector (0 .. 1) := (0.75, 0.09375);
  begin
    if actual'Length /= expected'Length then raise Program_Error; end if;
    for i in expected'Range loop
      if not (abs (actual(i) - expected(i)) < 1.0E-10) then
        raise Program_Error with "allocation_weighting";
      end if;
    end loop;
  end;
  declare
    actual : constant accelerator_addressing.Vector := accelerator_addressing.Evaluate(2, 2, (0.375, 0.75), 0.5, (0.625, 0.125, 0.5, 0.875), (0.75, 0.25), 0.5, 0.5);
    expected : constant accelerator_addressing.Vector (0 .. 1) := (0.12864563572478835, 0.3244793642752116);
  begin
    if actual'Length /= expected'Length then raise Program_Error; end if;
    for i in expected'Range loop
      if not (abs (actual(i) - expected(i)) < 1.0E-10) then
        raise Program_Error with "addressing";
      end if;
    end loop;
  end;
  declare
    actual : constant accelerator_forward_weighting.Vector := accelerator_forward_weighting.Evaluate(2, 2, (0.375, 0.75, 0.25, 0.625), (0.5, 0.875, 0.375, 0.75));
    expected : constant accelerator_forward_weighting.Vector (0 .. 3) := (0.84375, 0.671875, 0.703125, 0.5625);
  begin
    if actual'Length /= expected'Length then raise Program_Error; end if;
    for i in expected'Range loop
      if not (abs (actual(i) - expected(i)) < 1.0E-10) then
        raise Program_Error with "forward_weighting";
      end if;
    end loop;
  end;
  declare
    actual : constant accelerator_backward_weighting.Vector := accelerator_backward_weighting.Evaluate(2, 2, (0.375, 0.75, 0.25, 0.625), (0.5, 0.875, 0.375, 0.75));
    expected : constant accelerator_backward_weighting.Vector (0 .. 3) := (0.40625, 0.921875, 0.328125, 0.75);
  begin
    if actual'Length /= expected'Length then raise Program_Error; end if;
    for i in expected'Range loop
      if not (abs (actual(i) - expected(i)) < 1.0E-10) then
        raise Program_Error with "backward_weighting";
      end if;
    end loop;
  end;
  declare
    actual : constant accelerator_memory_matrix.Vector := accelerator_memory_matrix.Evaluate(2, 2, (0.375, 0.75, 0.25, 0.625), (0.5, 0.875), (0.625, 0.125), (0.75, 0.25));
    expected : constant accelerator_memory_matrix.Vector (0 .. 3) := (0.546875, 0.71875, 0.6328125, 0.59765625);
  begin
    if actual'Length /= expected'Length then raise Program_Error; end if;
    for i in expected'Range loop
      if not (abs (actual(i) - expected(i)) < 1.0E-10) then
        raise Program_Error with "memory_matrix";
      end if;
    end loop;
  end;
  declare
    actual : constant accelerator_memory_retention_vector.Vector := accelerator_memory_retention_vector.Evaluate(2, 2, (0.375, 0.75, 0.25, 0.625), (0.5, 0.875));
    expected : constant accelerator_memory_retention_vector.Vector (0 .. 1) := (0.634765625, 0.283203125);
  begin
    if actual'Length /= expected'Length then raise Program_Error; end if;
    for i in expected'Range loop
      if not (abs (actual(i) - expected(i)) < 1.0E-10) then
        raise Program_Error with "memory_retention_vector";
      end if;
    end loop;
  end;
  declare
    actual : constant accelerator_precedence_weighting.Vector := accelerator_precedence_weighting.Evaluate(2, (0.25, 0.625), (0.375, 0.75));
    expected : constant accelerator_precedence_weighting.Vector (0 .. 1) := (0.296875, 0.71875);
  begin
    if actual'Length /= expected'Length then raise Program_Error; end if;
    for i in expected'Range loop
      if not (abs (actual(i) - expected(i)) < 1.0E-10) then
        raise Program_Error with "precedence_weighting";
      end if;
    end loop;
  end;
  declare
    actual : constant accelerator_temporal_link_matrix.Vector := accelerator_temporal_link_matrix.Evaluate(2, (0.25, 0.625, 0.125, 0.5), (0.375, 0.75), (0.5, 0.875));
    expected : constant accelerator_temporal_link_matrix.Vector (0 .. 3) := (0.0, 0.25, 0.359375, 0.0);
  begin
    if actual'Length /= expected'Length then raise Program_Error; end if;
    for i in expected'Range loop
      if not (abs (actual(i) - expected(i)) < 1.0E-10) then
        raise Program_Error with "temporal_link_matrix";
      end if;
    end loop;
  end;
  declare
    actual : constant accelerator_usage_vector.Vector := accelerator_usage_vector.Evaluate(2, (0.25, 0.625), (0.375, 0.75), (0.5, 0.875));
    expected : constant accelerator_usage_vector.Vector (0 .. 1) := (0.265625, 0.79296875);
  begin
    if actual'Length /= expected'Length then raise Program_Error; end if;
    for i in expected'Range loop
      if not (abs (actual(i) - expected(i)) < 1.0E-10) then
        raise Program_Error with "usage_vector";
      end if;
    end loop;
  end;
end accelerator_memory_test;
