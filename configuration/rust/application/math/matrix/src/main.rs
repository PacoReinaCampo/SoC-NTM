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

#[cfg(test)]
#[test]
fn verify_vectors() {
  main();
}

fn main() {
  {
    let actual = math::matrix::accelerator_matrix_logistic_function(2, 2, &[0.375, 0.75, 0.25, 0.625]);
    let expected = &[
      0.5926665999540697,
      0.679178699175393,
      0.5621765008857981,
      0.6513548646660542,
    ];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "matrix_logistic_function");
    }
  }
  {
    let actual = math::matrix::accelerator_matrix_oneplus_function(2, 2, &[0.375, 0.75, 0.25, 0.625]);
    let expected = &[
      1.8981232641398402,
      2.1368710061149,
      1.8259394198788437,
      2.0537006782765186,
    ];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "matrix_oneplus_function");
    }
  }
  {
    let actual = math::matrix::accelerator_matrix_cosh_function(2, 2, &[0.375, 0.75, 0.25, 0.625]);
    let expected = &[
      1.0711403467045868,
      1.2946832846768448,
      1.0314130998795732,
      1.2017536929756063,
    ];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "matrix_cosh_function");
    }
  }
  {
    let actual = math::matrix::accelerator_matrix_sinh_function(2, 2, &[0.375, 0.75, 0.25, 0.625]);
    let expected = &[
      0.38385106791361456,
      0.82231673193583,
      0.2526123168081683,
      0.666492264456616,
    ];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "matrix_sinh_function");
    }
  }
  {
    let actual = math::matrix::accelerator_matrix_tanh_function(2, 2, &[0.375, 0.75, 0.25, 0.625]);
    let expected = &[
      0.35835739835078595,
      0.6351489523872873,
      0.24491866240370913,
      0.5545997223493823,
    ];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "matrix_tanh_function");
    }
  }
  {
    let actual = math::matrix::accelerator_matrix_exponentiator_function(2, 2, &[0.375, 0.75, 0.25, 0.625]);
    let expected = &[
      1.4549914146182013,
      2.117000016612675,
      1.2840254166877414,
      1.8682459574322223,
    ];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "matrix_exponentiator_function");
    }
  }
  {
    let actual = math::matrix::accelerator_matrix_logarithm_function(2, 2, &[0.375, 0.75, 0.25, 0.625]);
    let expected = &[
      -0.9808292530117262,
      -0.2876820724517809,
      -1.3862943611198906,
      -0.4700036292457356,
    ];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "matrix_logarithm_function");
    }
  }
  {
    let actual = math::matrix::accelerator_matrix_mean_function(
      2,
      2,
      2,
      &[0.5, 0.875, 0.375, 0.75, 0.25, 0.625, 0.125, 0.5],
    );
    let expected = &[0.6875, 0.5625, 0.4375, 0.3125];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "matrix_mean_function");
    }
  }
  {
    let actual = math::matrix::accelerator_matrix_deviation_function(
      2,
      2,
      2,
      &[0.5, 0.875, 0.375, 0.75, 0.25, 0.625, 0.125, 0.5],
      &[0.625, 0.125, 0.5, 0.875],
    );
    let expected = &[
      0.19764235376052372,
      0.4759858191164943,
      0.19764235376052372,
      0.5929270612815711,
    ];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "matrix_deviation_function");
    }
  }
}
