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

#[path = "memory/accelerator_addressing.rs"]
pub mod unit_ntm_modeling_dnc_memory_addressing;
#[path = "memory/accelerator_allocation_weighting.rs"]
pub mod unit_ntm_modeling_dnc_memory_allocation_weighting;
#[path = "memory/accelerator_backward_weighting.rs"]
pub mod unit_ntm_modeling_dnc_memory_backward_weighting;
#[path = "memory/accelerator_forward_weighting.rs"]
pub mod unit_ntm_modeling_dnc_memory_forward_weighting;
#[path = "memory/accelerator_matrix_content_based_addressing.rs"]
pub mod unit_ntm_modeling_dnc_memory_matrix_content_based_addressing;
#[path = "memory/accelerator_memory_matrix.rs"]
pub mod unit_ntm_modeling_dnc_memory_memory_matrix;
#[path = "memory/accelerator_memory_retention_vector.rs"]
pub mod unit_ntm_modeling_dnc_memory_memory_retention_vector;
#[path = "memory/accelerator_precedence_weighting.rs"]
pub mod unit_ntm_modeling_dnc_memory_precedence_weighting;
#[path = "memory/accelerator_sort_vector.rs"]
pub mod unit_ntm_modeling_dnc_memory_sort_vector;
#[path = "memory/accelerator_temporal_link_matrix.rs"]
pub mod unit_ntm_modeling_dnc_memory_temporal_link_matrix;
#[path = "memory/accelerator_usage_vector.rs"]
pub mod unit_ntm_modeling_dnc_memory_usage_vector;
#[path = "memory/accelerator_vector_content_based_addressing.rs"]
pub mod unit_ntm_modeling_dnc_memory_vector_content_based_addressing;
#[path = "read_heads/accelerator_read_content_weighting.rs"]
pub mod unit_ntm_modeling_dnc_read_heads_read_content_weighting;
#[path = "read_heads/accelerator_read_vectors.rs"]
pub mod unit_ntm_modeling_dnc_read_heads_read_vectors;
#[path = "read_heads/accelerator_read_weighting.rs"]
pub mod unit_ntm_modeling_dnc_read_heads_read_weighting;
#[path = "top/accelerator_interface_matrix.rs"]
pub mod unit_ntm_modeling_dnc_top_interface_matrix;
#[path = "top/accelerator_interface_top.rs"]
pub mod unit_ntm_modeling_dnc_top_interface_top;
#[path = "top/accelerator_interface_vector.rs"]
pub mod unit_ntm_modeling_dnc_top_interface_vector;
#[path = "top/accelerator_output_vector.rs"]
pub mod unit_ntm_modeling_dnc_top_output_vector;
#[path = "top/accelerator_top.rs"]
pub mod unit_ntm_modeling_dnc_top_top;
#[path = "trained/accelerator_trained_top.rs"]
pub mod unit_ntm_modeling_dnc_trained_trained_top;
#[path = "write_heads/accelerator_write_content_weighting.rs"]
pub mod unit_ntm_modeling_dnc_write_heads_write_content_weighting;
#[path = "write_heads/accelerator_write_weighting.rs"]
pub mod unit_ntm_modeling_dnc_write_heads_write_weighting;

#[test]
fn check_model() {
  {
    let actual = unit_ntm_modeling_dnc_memory_vector_content_based_addressing::accelerator_vector_content_based_addressing(2, 2, &[0.375, 0.75], 0.5, &[0.625, 0.125, 0.5, 0.875]);
    let expected = &[0.4520825428991534, 0.5479174571008466];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "vector_content_based_addressing");
    }
  }
  {
    let actual = unit_ntm_modeling_dnc_memory_matrix_content_based_addressing::accelerator_matrix_content_based_addressing(2, 2, 2, &[0.5, 0.875, 0.375, 0.75], &[0.625, 0.125], &[0.75, 0.25, 0.625, 0.125]);
    let expected = &[
      0.5138184442206989,
      0.4861815557793012,
      0.5029114098607035,
      0.4970885901392965,
    ];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "matrix_content_based_addressing");
    }
  }
  {
    let actual = unit_ntm_modeling_dnc_memory_sort_vector::accelerator_sort_vector(2, &[0.25, 0.625]);
    let expected = &[0.0, 1.0];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "sort_vector");
    }
  }
  {
    let actual =
      unit_ntm_modeling_dnc_memory_allocation_weighting::accelerator_allocation_weighting(2, &[0.25, 0.625]);
    let expected = &[0.75, 0.09375];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "allocation_weighting");
    }
  }
  {
    let actual = unit_ntm_modeling_dnc_memory_addressing::accelerator_addressing(
      2,
      2,
      &[0.375, 0.75],
      0.5,
      &[0.625, 0.125, 0.5, 0.875],
      &[0.75, 0.25],
      0.5,
      0.5,
    );
    let expected = &[0.12864563572478835, 0.3244793642752116];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "addressing");
    }
  }
  {
    let actual = unit_ntm_modeling_dnc_memory_forward_weighting::accelerator_forward_weighting(
      2,
      2,
      &[0.375, 0.75, 0.25, 0.625],
      &[0.5, 0.875, 0.375, 0.75],
    );
    let expected = &[0.84375, 0.671875, 0.703125, 0.5625];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "forward_weighting");
    }
  }
  {
    let actual = unit_ntm_modeling_dnc_memory_backward_weighting::accelerator_backward_weighting(
      2,
      2,
      &[0.375, 0.75, 0.25, 0.625],
      &[0.5, 0.875, 0.375, 0.75],
    );
    let expected = &[0.40625, 0.921875, 0.328125, 0.75];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "backward_weighting");
    }
  }
  {
    let actual = unit_ntm_modeling_dnc_memory_memory_matrix::accelerator_memory_matrix(
      2,
      2,
      &[0.375, 0.75, 0.25, 0.625],
      &[0.5, 0.875],
      &[0.625, 0.125],
      &[0.75, 0.25],
    );
    let expected = &[0.546875, 0.71875, 0.6328125, 0.59765625];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "memory_matrix");
    }
  }
  {
    let actual = unit_ntm_modeling_dnc_memory_memory_retention_vector::accelerator_memory_retention_vector(
      2,
      2,
      &[0.375, 0.75, 0.25, 0.625],
      &[0.5, 0.875],
    );
    let expected = &[0.634765625, 0.283203125];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "memory_retention_vector");
    }
  }
  {
    let actual = unit_ntm_modeling_dnc_memory_precedence_weighting::accelerator_precedence_weighting(
      2,
      &[0.25, 0.625],
      &[0.375, 0.75],
    );
    let expected = &[0.296875, 0.71875];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "precedence_weighting");
    }
  }
  {
    let actual = unit_ntm_modeling_dnc_memory_temporal_link_matrix::accelerator_temporal_link_matrix(
      2,
      &[0.25, 0.625, 0.125, 0.5],
      &[0.375, 0.75],
      &[0.5, 0.875],
    );
    let expected = &[0.0, 0.25, 0.359375, 0.0];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "temporal_link_matrix");
    }
  }
  {
    let actual = unit_ntm_modeling_dnc_memory_usage_vector::accelerator_usage_vector(
      2,
      &[0.25, 0.625],
      &[0.375, 0.75],
      &[0.5, 0.875],
    );
    let expected = &[0.265625, 0.79296875];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "usage_vector");
    }
  }
  {
    let actual = unit_ntm_modeling_dnc_read_heads_read_content_weighting::accelerator_read_content_weighting(
      2,
      2,
      2,
      &[0.5, 0.875, 0.375, 0.75],
      &[0.625, 0.125],
      &[0.75, 0.25, 0.625, 0.125],
    );
    let expected = &[
      0.5138184442206989,
      0.4861815557793012,
      0.5029114098607035,
      0.4970885901392965,
    ];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "read_content_weighting");
    }
  }
  {
    let actual = unit_ntm_modeling_dnc_read_heads_read_weighting::accelerator_read_weighting(
      2,
      2,
      &[0.375, 0.75, 0.25, 0.625, 0.125, 0.5],
      &[0.5, 0.875, 0.375, 0.75],
      &[0.625, 0.125, 0.5, 0.875],
      &[0.75, 0.25, 0.625, 0.125],
    );
    let expected = &[0.84375, 0.484375, 0.609375, 0.640625];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "read_weighting");
    }
  }
  {
    let actual = unit_ntm_modeling_dnc_read_heads_read_vectors::accelerator_read_vectors(
      2,
      2,
      2,
      &[0.5, 0.875, 0.375, 0.75],
      &[0.625, 0.125, 0.5, 0.875],
    );
    let expected = &[0.359375, 0.640625, 0.578125, 1.09375];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "read_vectors");
    }
  }
  {
    let actual =
      unit_ntm_modeling_dnc_write_heads_write_content_weighting::accelerator_write_content_weighting(
        2,
        2,
        &[0.375, 0.75],
        0.5,
        &[0.625, 0.125, 0.5, 0.875],
      );
    let expected = &[0.4520825428991534, 0.5479174571008466];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "write_content_weighting");
    }
  }
  {
    let actual = unit_ntm_modeling_dnc_write_heads_write_weighting::accelerator_write_weighting(
      2,
      &[0.25, 0.625],
      &[0.375, 0.75],
      0.5,
      0.5,
    );
    let expected = &[0.15625, 0.34375];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "write_weighting");
    }
  }
  {
    let actual = unit_ntm_modeling_dnc_top_interface_vector::accelerator_interface_vector(
      2,
      2,
      &[0.375, 0.75, 0.25, 0.625],
      &[0.5, 0.875],
    );
    let expected = &[0.84375, 0.671875];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "interface_vector");
    }
  }
  {
    let actual = unit_ntm_modeling_dnc_top_interface_matrix::accelerator_interface_matrix(
      2,
      2,
      2,
      &[0.5, 0.875, 0.375, 0.75, 0.25, 0.625, 0.125, 0.5],
      &[0.625, 0.125],
    );
    let expected = &[0.421875, 0.328125, 0.234375, 0.140625];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "interface_matrix");
    }
  }
  {
    let actual = unit_ntm_modeling_dnc_top_output_vector::accelerator_output_vector(
      2,
      2,
      2,
      2,
      &[0.625, 0.125, 0.5, 0.875, 0.375, 0.75, 0.25, 0.625],
      &[0.75, 0.25, 0.625, 0.125],
      &[0.875, 0.375, 0.75, 0.25],
      &[0.125, 0.5],
    );
    let expected = &[1.21875, 0.921875];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "output_vector");
    }
  }
  {
    let actual = unit_ntm_modeling_dnc_top_interface_top::accelerator_interface_top(
      2,
      2,
      2,
      &[0.5, 0.875, 0.375, 0.75],
      &[0.625, 0.125, 0.5, 0.875],
    );
    let expected = &[
      0.5495692405381538,
      0.5775845567710773,
      0.551230753215612,
      0.5676154807063281,
    ];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "interface_top");
    }
  }
  {
    let actual = unit_ntm_modeling_dnc_top_top::accelerator_top(
      2,
      2,
      2,
      2,
      2,
      &[0.75, 0.25, 0.625, 0.125],
      &[0.875, 0.375, 0.75, 0.25],
      &[0.125, 0.5, 0.875, 0.375, 0.75, 0.25, 0.625, 0.125],
      &[0.25, 0.625, 0.125, 0.5],
      &[0.375, 0.75],
    );
    let expected = &[1.6527512663613795, 1.6605634716932394];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "top");
    }
  }
  {
    let actual = unit_ntm_modeling_dnc_trained_trained_top::accelerator_trained_top(
      2,
      2,
      2,
      2,
      2,
      &[0.75, 0.25, 0.625, 0.125],
      &[0.875, 0.375, 0.75, 0.25],
      &[0.125, 0.5, 0.875, 0.375, 0.75, 0.25, 0.625, 0.125],
      &[0.25, 0.625, 0.125, 0.5],
      &[0.375, 0.75],
      &[0.5, 0.875],
    );
    let expected = &[2.1527512663613795, 2.5355634716932394];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "trained_top");
    }
  }
}
