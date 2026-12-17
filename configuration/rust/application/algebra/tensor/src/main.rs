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
    let actual = algebra::tensor::accelerator_tensor_multiplication(
      2,
      2,
      2,
      2,
      &[
        0.625, 0.125, 0.5, 0.875, 0.375, 0.75, 0.25, 0.625, 0.125, 0.5, 0.875, 0.375, 0.75, 0.25, 0.625,
        0.125,
      ],
    );
    let expected = &[
      0.078125, 0.4375, 0.28125, 0.15625, 0.0625, 0.328125, 0.1875, 0.078125,
    ];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "tensor_multiplication");
    }
  }
  {
    let actual = algebra::tensor::accelerator_tensor_summation(
      2,
      2,
      2,
      2,
      &[
        0.625, 0.125, 0.5, 0.875, 0.375, 0.75, 0.25, 0.625, 0.125, 0.5, 0.875, 0.375, 0.75, 0.25, 0.625,
        0.125,
      ],
    );
    let expected = &[0.75, 1.375, 1.125, 0.875, 0.625, 1.25, 1.0, 0.75];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "tensor_summation");
    }
  }
  {
    let actual = algebra::tensor::accelerator_tensor_convolution(
      2,
      2,
      2,
      &[0.5, 0.875, 0.375, 0.75, 0.25, 0.625, 0.125, 0.5],
      &[0.625, 0.125, 0.5, 0.875, 0.375, 0.75, 0.25, 0.625],
    );
    let expected = &[
      0.3125, 0.609375, 0.484375, 1.390625, 0.34375, 1.125, 0.46875, 1.953125,
    ];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "tensor_convolution");
    }
  }
  {
    let actual = algebra::tensor::accelerator_tensor_integration(
      2,
      2,
      2,
      &[0.5, 0.875, 0.375, 0.75, 0.25, 0.625, 0.125, 0.5],
      0.5,
    );
    let expected = &[0.25, 0.6875, 0.875, 1.25, 1.375, 1.6875, 1.75, 2.0];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "tensor_integration");
    }
  }
  {
    let actual = algebra::tensor::accelerator_tensor_differentiation(
      2,
      2,
      2,
      &[0.5, 0.875, 0.375, 0.75, 0.25, 0.625, 0.125, 0.5],
      0.5,
      0.5,
      0.5,
      0,
    );
    let expected = &[0.0, 0.0, 0.0, 0.0, -0.5, -0.5, -0.5, -0.5];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "tensor_differentiation");
    }
  }
  {
    let actual = algebra::tensor::accelerator_tensor_softmax(
      2,
      2,
      2,
      &[0.5, 0.875, 0.375, 0.75, 0.25, 0.625, 0.125, 0.5],
    );
    let expected = &[
      1.0,
      0.5926665999540698,
      0.26441947318162606,
      0.2778365467729137,
      0.1442139676541534,
      0.17343764834437203,
      0.09518250385938834,
      0.12164336908992367,
    ];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "tensor_softmax");
    }
  }
  {
    let actual = algebra::tensor::accelerator_tensor_transpose(
      2,
      2,
      2,
      &[0.5, 0.875, 0.375, 0.75, 0.25, 0.625, 0.125, 0.5],
    );
    let expected = &[0.5, 0.375, 0.875, 0.75, 0.25, 0.125, 0.625, 0.5];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "tensor_transpose");
    }
  }
  {
    let actual = algebra::tensor::accelerator_tensor_product(
      2,
      2,
      2,
      2,
      &[0.625, 0.125, 0.5, 0.875, 0.375, 0.75, 0.25, 0.625],
      &[0.75, 0.25, 0.625, 0.125, 0.5, 0.875, 0.375, 0.75],
    );
    let expected = &[
      0.546875, 0.171875, 0.921875, 0.234375, 0.46875, 0.890625, 0.359375, 0.6875,
    ];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "tensor_product");
    }
  }
  {
    let actual =
      algebra::tensor::accelerator_tensor_inverse(2, 2, &[0.0, 0.75, 0.25, 1.625, 0.0, 0.5, 0.875, 1.375]);
    let expected = &[
      -8.666666666666666,
      4.0,
      1.3333333333333333,
      0.0,
      -3.142857142857143,
      1.1428571428571428,
      2.0,
      0.0,
    ];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "tensor_inverse");
    }
  }
  {
    let actual = algebra::tensor::accelerator_tensor_matrix_product(
      2,
      2,
      2,
      &[0.5, 0.875, 0.375, 0.75, 0.25, 0.625, 0.125, 0.5],
      &[0.625, 0.125, 0.5, 0.875],
    );
    let expected = &[0.421875, 0.328125, 0.671875, 0.5];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "tensor_matrix_product");
    }
  }
  {
    let actual = algebra::tensor::accelerator_tensor_matrix_convolution(
      2,
      2,
      2,
      &[0.5, 0.875, 0.375, 0.75, 0.25, 0.625, 0.125, 0.5],
      &[0.625, 0.125, 0.5, 0.875],
    );
    let expected = &[1.171875, 1.171875, 1.640625, 3.0];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "tensor_matrix_convolution");
    }
  }
}
