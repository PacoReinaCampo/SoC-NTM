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
    let actual = math::vector::accelerator_vector_logistic_function(2, &[0.25, 0.625]);
    let expected = &[0.5621765008857981, 0.6513548646660542];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "vector_logistic_function");
    }
  }
  {
    let actual = math::vector::accelerator_vector_oneplus_function(2, &[0.25, 0.625]);
    let expected = &[1.8259394198788437, 2.0537006782765186];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "vector_oneplus_function");
    }
  }
  {
    let actual = math::vector::accelerator_vector_cosh_function(2, &[0.25, 0.625]);
    let expected = &[1.0314130998795732, 1.2017536929756063];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "vector_cosh_function");
    }
  }
  {
    let actual = math::vector::accelerator_vector_sinh_function(2, &[0.25, 0.625]);
    let expected = &[0.2526123168081683, 0.666492264456616];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "vector_sinh_function");
    }
  }
  {
    let actual = math::vector::accelerator_vector_tanh_function(2, &[0.25, 0.625]);
    let expected = &[0.24491866240370913, 0.5545997223493823];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "vector_tanh_function");
    }
  }
  {
    let actual = math::vector::accelerator_vector_exponentiator_function(2, &[0.25, 0.625]);
    let expected = &[1.2840254166877414, 1.8682459574322223];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "vector_exponentiator_function");
    }
  }
  {
    let actual = math::vector::accelerator_vector_logarithm_function(2, &[0.25, 0.625]);
    let expected = &[-1.3862943611198906, -0.4700036292457356];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "vector_logarithm_function");
    }
  }
  {
    let actual = math::vector::accelerator_vector_mean_function(2, 2, &[0.375, 0.75, 0.25, 0.625]);
    let expected = &[0.5625, 0.4375];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "vector_mean_function");
    }
  }
  {
    let actual =
      math::vector::accelerator_vector_deviation_function(2, 2, &[0.375, 0.75, 0.25, 0.625], &[0.5, 0.875]);
    let expected = &[0.19764235376052372, 0.4759858191164943];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "vector_deviation_function");
    }
  }
}
