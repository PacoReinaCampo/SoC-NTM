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

#[path = "differentiation/accelerator_matrix_controller_differentiation.rs"]
pub mod unit_ntm_training_differentiation_matrix_controller_differentiation;
#[path = "differentiation/accelerator_vector_controller_differentiation.rs"]
pub mod unit_ntm_training_differentiation_vector_controller_differentiation;
#[path = "fnn/accelerator_fnn_b_trainer.rs"]
pub mod unit_ntm_training_fnn_fnn_b_trainer;
#[path = "fnn/accelerator_fnn_d_trainer.rs"]
pub mod unit_ntm_training_fnn_fnn_d_trainer;
#[path = "fnn/accelerator_fnn_k_trainer.rs"]
pub mod unit_ntm_training_fnn_fnn_k_trainer;
#[path = "fnn/accelerator_fnn_trainer.rs"]
pub mod unit_ntm_training_fnn_fnn_trainer;
#[path = "fnn/accelerator_fnn_u_trainer.rs"]
pub mod unit_ntm_training_fnn_fnn_u_trainer;
#[path = "fnn/accelerator_fnn_v_trainer.rs"]
pub mod unit_ntm_training_fnn_fnn_v_trainer;
#[path = "fnn/accelerator_fnn_w_trainer.rs"]
pub mod unit_ntm_training_fnn_fnn_w_trainer;

#[test]
fn check_model() {
  {
    let actual = unit_ntm_training_differentiation_vector_controller_differentiation::accelerator_vector_controller_differentiation(2, 2, &[0.375, 0.75, 0.25, 0.625], 0.5);
    let expected = &[0.0, 0.0, -0.25, -0.25];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "vector_controller_differentiation");
    }
  }
  {
    let actual = unit_ntm_training_differentiation_matrix_controller_differentiation::accelerator_matrix_controller_differentiation(2, 2, 2, &[0.5, 0.875, 0.375, 0.75, 0.25, 0.625, 0.125, 0.5], 0.5);
    let expected = &[0.0, 0.0, 0.0, 0.0, -0.5, -0.5, -0.5, -0.5];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "matrix_controller_differentiation");
    }
  }
  {
    let actual = unit_ntm_training_fnn_fnn_w_trainer::accelerator_fnn_w_trainer(
      2,
      2,
      2,
      &[0.5, 0.875, 0.375, 0.75],
      &[0.625, 0.125, 0.5, 0.875],
      &[0.75, 0.25, 0.625, 0.125],
    );
    let expected = &[0.1025390625, 0.1904296875, 0.047607421875, 0.09228515625];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "fnn_w_trainer");
    }
  }
  {
    let actual = unit_ntm_training_fnn_fnn_k_trainer::accelerator_fnn_k_trainer(
      2,
      2,
      2,
      2,
      &[0.625, 0.125, 0.5, 0.875, 0.375, 0.75, 0.25, 0.625],
      &[0.75, 0.25, 0.625, 0.125],
      &[0.875, 0.375, 0.75, 0.25],
    );
    let expected = &[
      0.09521484375,
      0.09814453125,
      0.0703125,
      0.14501953125,
      0.04541015625,
      0.02490234375,
      0.03515625,
      0.06591796875,
    ];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "fnn_k_trainer");
    }
  }
  {
    let actual = unit_ntm_training_fnn_fnn_d_trainer::accelerator_fnn_d_trainer(
      2,
      2,
      2,
      2,
      &[0.625, 0.125, 0.5, 0.875, 0.375, 0.75, 0.25, 0.625],
      &[0.75, 0.25, 0.625, 0.125],
      &[0.875, 0.375, 0.75, 0.25],
    );
    let expected = &[
      0.09521484375,
      0.09814453125,
      0.0703125,
      0.14501953125,
      0.04541015625,
      0.02490234375,
      0.03515625,
      0.06591796875,
    ];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "fnn_d_trainer");
    }
  }
  {
    let actual = unit_ntm_training_fnn_fnn_v_trainer::accelerator_fnn_v_trainer(
      2,
      2,
      2,
      &[0.5, 0.875, 0.375, 0.75],
      &[0.625, 0.125, 0.5, 0.875],
      &[0.75, 0.25, 0.625, 0.125],
    );
    let expected = &[0.1025390625, 0.1904296875, 0.047607421875, 0.09228515625];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "fnn_v_trainer");
    }
  }
  {
    let actual = unit_ntm_training_fnn_fnn_u_trainer::accelerator_fnn_u_trainer(
      2,
      2,
      &[0.375, 0.75, 0.25, 0.625],
      &[0.5, 0.875, 0.375, 0.75],
      &[0.625, 0.125, 0.5, 0.875],
    );
    let expected = &[0.0673828125, 0.146484375, 0.056396484375, 0.123046875];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "fnn_u_trainer");
    }
  }
  {
    let actual = unit_ntm_training_fnn_fnn_b_trainer::accelerator_fnn_b_trainer(
      2,
      2,
      &[0.375, 0.75, 0.25, 0.625],
      &[0.5, 0.875, 0.375, 0.75],
    );
    let expected = &[0.15234375, 0.19921875];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "fnn_b_trainer");
    }
  }
  {
    let actual = unit_ntm_training_fnn_fnn_trainer::accelerator_fnn_trainer(
      2,
      2,
      2,
      &[0.5, 0.875, 0.375, 0.75],
      &[0.625, 0.125, 0.5, 0.875],
      &[0.75, 0.25, 0.625, 0.125],
    );
    let expected = &[0.1025390625, 0.1904296875, 0.047607421875, 0.09228515625];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "fnn_trainer");
    }
  }
}
