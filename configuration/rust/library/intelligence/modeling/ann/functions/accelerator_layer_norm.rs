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

// Normalize each token and apply learned scale and bias.
// data[m,n], gain[n], bias[n] -> result[m,n].
pub fn accelerator_layer_norm(m: usize, n: usize, data: &[f64], gain: &[f64], bias: &[f64]) -> Vec<f64> {
  assert!(
    !(m == 0 || n == 0 || data.len() != m * n || gain.len() != n || bias.len() != n),
    "Invalid layer_norm dimensions"
  );
  let mut result = vec![0.0_f64; m * n];
  let mut total: f64;
  let mut mean: f64;
  let mut variance: f64;
  let mut scale: f64;
  let mut diff: f64;
  for i in 0..m {
    total = 0.0;
    for j in 0..n {
      total = total + data[i * n + j];
    }
    mean = total / (n as f64);
    variance = 0.0;
    for j in 0..n {
      diff = data[i * n + j] - mean;
      variance = variance + (diff * diff);
    }
    scale = ((variance / (n as f64)) + 1.0e-05).sqrt();
    for j in 0..n {
      result[i * n + j] = (((data[i * n + j] - mean) / scale) * gain[j]) + bias[j];
    }
  }
  result
}

// PU-NTM frame in row-major order. Dimensions follow SIZE_L, X, R, W, M, S as applicable.
// bias[length], xi[length], hidden[length] -> result[length].
pub fn accelerator_layer_norm_frame(length: usize, bias: &[f64], xi: &[f64], hidden: &[f64]) -> Vec<f64> {
  assert!(!(length == 0 || bias.len() != length || xi.len() != length || hidden.len() != length), "Invalid frame dimensions");
  let mut result = vec![0.0; length];
  let mut mean = 0.0;
  for j in 0..length {
    mean = mean + hidden[j];
  }
  mean = mean / (length as f64);
  let mut variance = 0.0;
  for j in 0..length {
    let diff = hidden[j] - mean;
    variance = variance + diff * diff;
  }
  let scale = 1.0 / f64::sqrt(variance / (length as f64) + 0.00001);
  for j in 0..length {
    result[j] = (hidden[j] - mean) * scale * xi[j] + bias[j];
  }
  result
}
