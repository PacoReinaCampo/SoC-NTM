///////////////////////////////////////////////////////////////////////////////////
//                                            __ _      _     _                  //
//                                           / _(_)    | |   | |                 //
//                __ _ _   _  ___  ___ _ __ | |_ _  ___| | __| |                 //
//               / _` | | | |/ _ \/ _ \ '_ \|  _| |/ _ \ |/ _` |                 //
//              | (_| | |_| |  __/  __/ | | | | | |  __/ | (_| |                 //
//               \__, |\__,_|\___|\___|_| |_|_| |_|\___|_|\__,_|                 //
//                  | |                                                          //
//                  |_|                                                          //
//                                                                               //
//                                                                               //
//              PU-NTM                                                           //
//              Numerical accelerator model                                      //
//                                                                               //
///////////////////////////////////////////////////////////////////////////////////

///////////////////////////////////////////////////////////////////////////////////
//                                                                               //
// Copyright (c) 2020-2024 by the author(s)                                      //
//                                                                               //
// Permission is hereby granted, free of charge, to any person obtaining a copy  //
// of this software and associated documentation files (the "Software"), to deal //
// in the Software without restriction, including without limitation the rights  //
// to use, copy, modify, merge, publish, distribute, sublicense, and/or sell     //
// copies of the Software, and to permit persons to whom the Software is         //
// furnished to do so, subject to the following conditions:                      //
//                                                                               //
// The above copyright notice and this permission notice shall be included in    //
// all copies or substantial portions of the Software.                           //
//                                                                               //
// THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR    //
// IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,      //
// FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE   //
// AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER        //
// LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, //
// OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN     //
// THE SOFTWARE.                                                                 //
//                                                                               //
// ============================================================================= //
// Author(s):                                                                    //
//   Paco Reina Campo <pacoreinacampo@queenfield.tech>                           //
//                                                                               //
///////////////////////////////////////////////////////////////////////////////////

package ntm.application.intelligence.modeling.dnc.memory;

public final class accelerator_memory {
  public static void main(String[] args) {
    {
      double[] actual =
          ntm.library.intelligence.modeling.dnc.memory.accelerator_vector_content_based_addressing
              .accelerator_vector_content_based_addressing(
                  2, 2, new double[] {0.375, 0.75}, 0.5, new double[] {0.625, 0.125, 0.5, 0.875});
      double[] expected = new double[] {0.4520825428991534, 0.5479174571008466};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("vector_content_based_addressing");
    }
    {
      double[] actual =
          ntm.library.intelligence.modeling.dnc.memory.accelerator_matrix_content_based_addressing
              .accelerator_matrix_content_based_addressing(2, 2, 2, new double[] {0.5, 0.875, 0.375, 0.75},
                  new double[] {0.625, 0.125}, new double[] {0.75, 0.25, 0.625, 0.125});
      double[] expected =
          new double[] {0.5138184442206989, 0.4861815557793012, 0.5029114098607035, 0.4970885901392965};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("matrix_content_based_addressing");
    }
    {
      double[] actual =
          ntm.library.intelligence.modeling.dnc.memory.accelerator_sort_vector.accelerator_sort_vector(
              2, new double[] {0.25, 0.625});
      double[] expected = new double[] {0.0, 1.0};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("sort_vector");
    }
    {
      double[] actual = ntm.library.intelligence.modeling.dnc.memory.accelerator_allocation_weighting
                            .accelerator_allocation_weighting(2, new double[] {0.25, 0.625});
      double[] expected = new double[] {0.75, 0.09375};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("allocation_weighting");
    }
    {
      double[] actual =
          ntm.library.intelligence.modeling.dnc.memory.accelerator_addressing.accelerator_addressing(2, 2,
              new double[] {0.375, 0.75}, 0.5, new double[] {0.625, 0.125, 0.5, 0.875},
              new double[] {0.75, 0.25}, 0.5, 0.5);
      double[] expected = new double[] {0.12864563572478835, 0.3244793642752116};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("addressing");
    }
    {
      double[] actual = ntm.library.intelligence.modeling.dnc.memory.accelerator_forward_weighting
                            .accelerator_forward_weighting(2, 2, new double[] {0.375, 0.75, 0.25, 0.625},
                                new double[] {0.5, 0.875, 0.375, 0.75});
      double[] expected = new double[] {0.84375, 0.671875, 0.703125, 0.5625};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("forward_weighting");
    }
    {
      double[] actual = ntm.library.intelligence.modeling.dnc.memory.accelerator_backward_weighting
                            .accelerator_backward_weighting(2, 2, new double[] {0.375, 0.75, 0.25, 0.625},
                                new double[] {0.5, 0.875, 0.375, 0.75});
      double[] expected = new double[] {0.40625, 0.921875, 0.328125, 0.75};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("backward_weighting");
    }
    {
      double[] actual =
          ntm.library.intelligence.modeling.dnc.memory.accelerator_memory_matrix.accelerator_memory_matrix(2,
              2, new double[] {0.375, 0.75, 0.25, 0.625}, new double[] {0.5, 0.875},
              new double[] {0.625, 0.125}, new double[] {0.75, 0.25});
      double[] expected = new double[] {0.546875, 0.71875, 0.6328125, 0.59765625};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("memory_matrix");
    }
    {
      double[] actual = ntm.library.intelligence.modeling.dnc.memory.accelerator_memory_retention_vector
                            .accelerator_memory_retention_vector(
                                2, 2, new double[] {0.375, 0.75, 0.25, 0.625}, new double[] {0.5, 0.875});
      double[] expected = new double[] {0.634765625, 0.283203125};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("memory_retention_vector");
    }
    {
      double[] actual =
          ntm.library.intelligence.modeling.dnc.memory.accelerator_precedence_weighting
              .accelerator_precedence_weighting(2, new double[] {0.25, 0.625}, new double[] {0.375, 0.75});
      double[] expected = new double[] {0.296875, 0.71875};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("precedence_weighting");
    }
    {
      double[] actual = ntm.library.intelligence.modeling.dnc.memory.accelerator_temporal_link_matrix
                            .accelerator_temporal_link_matrix(2, new double[] {0.25, 0.625, 0.125, 0.5},
                                new double[] {0.375, 0.75}, new double[] {0.5, 0.875});
      double[] expected = new double[] {0.0, 0.25, 0.359375, 0.0};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("temporal_link_matrix");
    }
    {
      double[] actual =
          ntm.library.intelligence.modeling.dnc.memory.accelerator_usage_vector.accelerator_usage_vector(
              2, new double[] {0.25, 0.625}, new double[] {0.375, 0.75}, new double[] {0.5, 0.875});
      double[] expected = new double[] {0.265625, 0.79296875};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("usage_vector");
    }
  }
}
