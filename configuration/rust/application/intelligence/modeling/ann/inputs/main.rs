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

#[path = "../../../../../library/intelligence/modeling/ann/inputs/accelerator_inputs_vector.rs"]
pub mod unit_ntm_modeling_ann_inputs_inputs_vector;
#[path = "../../../../../library/intelligence/modeling/ann/inputs/accelerator_keys_vector.rs"]
pub mod unit_ntm_modeling_ann_inputs_keys_vector;
#[path = "../../../../../library/intelligence/modeling/ann/inputs/accelerator_queries_vector.rs"]
pub mod unit_ntm_modeling_ann_inputs_queries_vector;
#[path = "../../../../../library/intelligence/modeling/ann/inputs/accelerator_values_vector.rs"]
pub mod unit_ntm_modeling_ann_inputs_values_vector;

#[cfg(test)]
#[test]
fn verify_vectors() {
  main();
}

fn main() {
  {
    let actual = unit_ntm_modeling_ann_inputs_keys_vector::accelerator_keys_vector(
      2,
      2,
      2,
      &[0.5, 0.875, 0.375, 0.75],
      &[0.625, 0.125, 0.5, 0.875],
    );
    let expected = &[0.359375, 0.640625, 0.578125, 1.09375];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "keys_vector");
    }
  }
  {
    let actual = unit_ntm_modeling_ann_inputs_queries_vector::accelerator_queries_vector(
      2,
      2,
      2,
      &[0.5, 0.875, 0.375, 0.75],
      &[0.625, 0.125, 0.5, 0.875],
    );
    let expected = &[0.359375, 0.640625, 0.578125, 1.09375];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "queries_vector");
    }
  }
  {
    let actual = unit_ntm_modeling_ann_inputs_values_vector::accelerator_values_vector(
      2,
      2,
      2,
      &[0.5, 0.875, 0.375, 0.75],
      &[0.625, 0.125, 0.5, 0.875],
    );
    let expected = &[0.359375, 0.640625, 0.578125, 1.09375];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "values_vector");
    }
  }
  {
    let actual = unit_ntm_modeling_ann_inputs_inputs_vector::accelerator_inputs_vector(
      2,
      2,
      2,
      &[0.5, 0.875, 0.375, 0.75],
      &[0.625, 0.125, 0.5, 0.875],
      &[0.75, 0.25],
    );
    let expected = &[1.109375, 0.890625, 1.328125, 1.34375];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "inputs_vector");
    }
  }
}
