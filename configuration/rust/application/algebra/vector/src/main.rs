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
    let actual = algebra::vector::accelerator_vector_multiplication(2, 2, &[0.375, 0.75, 0.25, 0.625]);
    let expected = &[0.28125, 0.15625];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "vector_multiplication");
    }
  }
  {
    let actual = algebra::vector::accelerator_vector_summation(2, 2, &[0.375, 0.75, 0.25, 0.625]);
    let expected = &[1.125, 0.875];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "vector_summation");
    }
  }
  {
    let actual = algebra::vector::accelerator_vector_convolution(2, &[0.25, 0.625], &[0.375, 0.75]);
    let expected = &[0.09375, 0.421875];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "vector_convolution");
    }
  }
  {
    let actual = algebra::vector::accelerator_vector_integration(2, &[0.25, 0.625], 0.5);
    let expected = &[0.125, 0.4375];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "vector_integration");
    }
  }
  {
    let actual = algebra::vector::accelerator_vector_differentiation(2, &[0.25, 0.625], 0.5);
    let expected = &[0.0, 0.75];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "vector_differentiation");
    }
  }
  {
    let actual = algebra::vector::accelerator_vector_softmax(2, &[0.25, 0.625]);
    let expected = &[1.0, 0.5926665999540698];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "vector_softmax");
    }
  }
  {
    let actual = vec![algebra::vector::accelerator_dot_product(
      2,
      &[0.25, 0.625],
      &[0.375, 0.75],
    )];
    let expected = &[0.5625];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "dot_product");
    }
  }
  {
    let actual = vec![algebra::vector::accelerator_vector_module(2, &[0.25, 0.625])];
    let expected = &[0.673145600891813];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "vector_module");
    }
  }
  {
    let actual = vec![algebra::vector::accelerator_vector_cosine_similarity(
      2,
      &[0.25, 0.625],
      &[0.375, 0.75],
    )];
    let expected = &[0.9965457582448797];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "vector_cosine_similarity");
    }
  }
}
