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
pub mod unit_ntm_modeling_ntm_memory_addressing;
#[path = "memory/accelerator_matrix_content_based_addressing.rs"]
pub mod unit_ntm_modeling_ntm_memory_matrix_content_based_addressing;
#[path = "memory/accelerator_vector_content_based_addressing.rs"]
pub mod unit_ntm_modeling_ntm_memory_vector_content_based_addressing;
#[path = "read_heads/accelerator_reading.rs"]
pub mod unit_ntm_modeling_ntm_read_heads_reading;
#[path = "top/accelerator_interface_matrix.rs"]
pub mod unit_ntm_modeling_ntm_top_interface_matrix;
#[path = "top/accelerator_interface_top.rs"]
pub mod unit_ntm_modeling_ntm_top_interface_top;
#[path = "top/accelerator_interface_vector.rs"]
pub mod unit_ntm_modeling_ntm_top_interface_vector;
#[path = "top/accelerator_output_vector.rs"]
pub mod unit_ntm_modeling_ntm_top_output_vector;
#[path = "top/accelerator_top.rs"]
pub mod unit_ntm_modeling_ntm_top_top;
#[path = "trained/accelerator_trained_top.rs"]
pub mod unit_ntm_modeling_ntm_trained_trained_top;
#[path = "write_heads/accelerator_erasing.rs"]
pub mod unit_ntm_modeling_ntm_write_heads_erasing;
#[path = "write_heads/accelerator_writing.rs"]
pub mod unit_ntm_modeling_ntm_write_heads_writing;

#[test]
fn check_model() {
  {
    let actual = unit_ntm_modeling_ntm_memory_vector_content_based_addressing::accelerator_vector_content_based_addressing(2, 2, &[0.375, 0.75], 0.5, &[0.625, 0.125, 0.5, 0.875]);
    let expected = &[1.0, 0.5479174571414954];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "vector_content_based_addressing");
    }
  }
  {
    let actual = unit_ntm_modeling_ntm_memory_matrix_content_based_addressing::accelerator_matrix_content_based_addressing(2, 2, 2, &[0.5, 0.875, 0.375, 0.75], &[0.625, 0.125], &[0.75, 0.25, 0.625, 0.125]);
    let expected = &[
      1.0,
      0.48618155591529183,
      0.2605190043801861,
      0.20477305243769692,
    ];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "matrix_content_based_addressing");
    }
  }
  {
    let actual = unit_ntm_modeling_ntm_memory_addressing::accelerator_addressing(
      2,
      2,
      &[0.375, 0.75],
      0.5,
      0.5,
      &[0.75, 0.25],
      1.25,
      &[0.125, 0.5, 0.875, 0.375],
      &[0.25, 0.625],
    );
    let expected = &[0.4401839684682953, 0.5598160315317047];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "addressing");
    }
  }
  {
    let actual = unit_ntm_modeling_ntm_read_heads_reading::accelerator_reading(
      2,
      2,
      2,
      &[0.5, 0.875, 0.375, 0.75],
      &[0.625, 0.125, 0.5, 0.875],
    );
    let expected = &[0.75, 0.828125, 0.609375, 0.703125];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "reading");
    }
  }
  {
    let actual = unit_ntm_modeling_ntm_write_heads_erasing::accelerator_erasing(
      2,
      2,
      2,
      &[0.5, 0.875, 0.375, 0.75],
      &[0.625, 0.125, 0.5, 0.875],
      &[0.75, 0.25, 0.625, 0.125],
    );
    let expected = &[0.109375, 0.68359375, 0.134765625, 0.64453125];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "erasing");
    }
  }
  {
    let actual = unit_ntm_modeling_ntm_write_heads_writing::accelerator_writing(
      2,
      2,
      2,
      &[0.5, 0.875, 0.375, 0.75],
      &[0.625, 0.125, 0.5, 0.875],
      &[0.75, 0.25, 0.625, 0.125],
    );
    let expected = &[1.28125, 1.09375, 1.015625, 0.890625];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "writing");
    }
  }
  {
    let actual = unit_ntm_modeling_ntm_top_interface_vector::accelerator_interface_vector(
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
    let actual = unit_ntm_modeling_ntm_top_interface_matrix::accelerator_interface_matrix(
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
    let actual = unit_ntm_modeling_ntm_top_output_vector::accelerator_output_vector(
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
    let actual = unit_ntm_modeling_ntm_top_interface_top::accelerator_interface_top(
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
    let actual = unit_ntm_modeling_ntm_top_top::accelerator_top(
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
    let actual = unit_ntm_modeling_ntm_trained_trained_top::accelerator_trained_top(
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

  // PU-NTM reset case.
  {
    let actual = unit_ntm_modeling_ntm_top_top::accelerator_top_frame(
        1, 1, 1, 1, 1, 1, &[0.0], &[0.0], &[0.0], &[1.0, 1.0], &[0.0, 0.0, 0.0, 0.0, 0.0],
        &[0.0], &[0.0], &[1.0], &[0.0]);
    let expected = &[0.5];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "top frame");
    }
  }

  // PU-NTM asymmetric multi-head case.
  {
    let actual = unit_ntm_modeling_ntm_top_top::accelerator_top_frame(
        2, 1, 2, 1, 2, 2, &[0.25, 0.375, -0.125, 0.5], &[-0.25, -0.25, -0.5, 0.25], &[-0.375,
        0.125, 0.25, 0.25], &[0.25, 0.5, -0.375, -0.125], &[-0.25, -0.125, -0.125, 0.0,
        0.125, 0.0, -0.375, -0.125, 0.0, -0.5, 0.375, 0.0, 0.5, 0.5, -0.125, -0.25, 0.25,
        0.25, -0.25, 0.125, 0.0, -0.125, -0.125, -0.125], &[-0.25, -0.25], &[0.125,
        -0.25], &[0.125, 0.375], &[0.125, 0.0]);
    let expected = &[0.04124624017575229];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "top frame");
    }
  }

  // PU-NTM reset case.
  {
    let actual = unit_ntm_modeling_ntm_memory_addressing::accelerator_addressing_frame(
        2, 1, 1, &[0.375], &[0.0], &[0.25], &[0.375, 0.125], &[0.0], &[0.25, 0.125], &[0.375,
        0.375]);
    let expected = &[0.5, 0.5];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "addressing frame");
    }
  }

  // PU-NTM asymmetric multi-head case.
  {
    let actual = unit_ntm_modeling_ntm_memory_addressing::accelerator_addressing_frame(
        3, 2, 2, &[0.25, 0.25, 0.375, 0.0], &[0.25, 0.125], &[0.5, 0.5], &[0.0, 0.25, 0.5, 0.0,
        0.5, 0.0], &[1.0, 1.25], &[0.375, 0.125, 0.375, 0.5, 0.5, 0.0], &[0.375, 0.0, 0.0,
        0.25, 0.375, 0.25]);
    let expected = &[0.0, 0.29691404641046865, 0.7030859535895313, 0.0, 0.4551059056587813, 0.5448940943412186];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "addressing frame");
    }
  }
}
