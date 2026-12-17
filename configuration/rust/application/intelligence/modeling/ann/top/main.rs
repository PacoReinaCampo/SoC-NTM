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

#[path = "../../../../../library/intelligence/modeling/ann/top/accelerator_controller.rs"]
pub mod unit_ntm_modeling_ann_top_controller;
#[path = "../../../../../library/intelligence/modeling/ann/top/accelerator_decoder.rs"]
pub mod unit_ntm_modeling_ann_top_decoder;
#[path = "../../../../../library/intelligence/modeling/ann/top/accelerator_encoder.rs"]
pub mod unit_ntm_modeling_ann_top_encoder;

#[cfg(test)]
#[test]
fn verify_vectors() {
  main();
}

fn main() {
  {
    let actual = unit_ntm_modeling_ann_top_encoder::accelerator_encoder(
      2,
      2,
      2,
      &[0.5, 0.875, 0.375, 0.75],
      &[0.625, 0.125, 0.5, 0.875],
      &[0.75, 0.25],
      &[0.875, 0.375, 0.75, 0.25],
      &[0.125, 0.5],
    );
    let expected = &[
      4.362911282202197,
      3.4721621839750583,
      4.019231997924101,
      3.262026850159308,
    ];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "encoder");
    }
  }
  {
    let actual = unit_ntm_modeling_ann_top_decoder::accelerator_decoder(
      2,
      2,
      2,
      2,
      &[0.625, 0.125, 0.5, 0.875],
      &[0.75, 0.25, 0.625, 0.125],
      &[0.875, 0.375, 0.75, 0.25],
      &[0.125, 0.5],
      &[0.25, 0.625, 0.125, 0.5],
      &[0.375, 0.75],
    );
    let expected = &[
      2.2013160959508995,
      2.5448602452282527,
      2.2097321960526215,
      3.652385891703585,
    ];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "decoder");
    }
  }
  {
    let actual = unit_ntm_modeling_ann_top_controller::accelerator_controller(
      2,
      2,
      2,
      2,
      2,
      &[0.75, 0.25, 0.625, 0.125],
      &[0.875, 0.375, 0.75, 0.25],
      &[0.125, 0.5, 0.875, 0.375],
      &[0.25, 0.625],
      &[0.375, 0.75, 0.25, 0.625],
      &[0.5, 0.875],
      &[0.625, 0.125, 0.5, 0.875],
    );
    let expected = &[
      3.3430778363759375,
      3.1158387566631927,
      3.0735327856632733,
      2.8381926251914047,
    ];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "controller");
    }
  }
}
