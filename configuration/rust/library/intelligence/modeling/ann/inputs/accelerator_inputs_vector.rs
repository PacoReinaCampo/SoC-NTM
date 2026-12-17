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

// Embed input tokens with bias.
// weights[n,d], data[m,n], bias[d] -> result[m,d].
pub fn accelerator_inputs_vector(
  n: usize,
  d: usize,
  m: usize,
  weights: &[f64],
  data: &[f64],
  bias: &[f64],
) -> Vec<f64> {
  assert!(
    !(n == 0 || d == 0 || m == 0 || weights.len() != n * d || data.len() != m * n || bias.len() != d),
    "Invalid inputs_vector dimensions"
  );
  let mut result = vec![0.0_f64; m * d];
  for i in 0..m {
    for j in 0..d {
      result[i * d + j] = bias[j];
      for k in 0..n {
        result[i * d + j] = result[i * d + j] + (data[i * n + k] * weights[k * d + j]);
      }
    }
  }
  result
}

// PU-NTM frame in row-major order. Dimensions follow SIZE_L, X, R, W, M, S as applicable.
// weights[length,inputs], bias[length], data[inputs] -> result[length].
pub fn accelerator_inputs_vector_frame(length: usize, inputs: usize, weights: &[f64], bias: &[f64],
    data: &[f64]) -> Vec<f64> {
  assert!(!(length == 0 || inputs == 0 || weights.len() != length * inputs || bias.len() != length ||
      data.len() != inputs), "Invalid frame dimensions");
  let mut result = vec![0.0; length];
  for j in 0..length {
    let mut z = 0.0;
    for k in 0..inputs {
      z = z + weights[j * inputs + k] * data[k];
    }
    result[j] = z + bias[j];
  }
  result
}
