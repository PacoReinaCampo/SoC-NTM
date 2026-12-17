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

// Two affine layers with a rectified hidden layer.
// first[n,p], bias1[p], second[p,d], bias2[d], data[m,n] -> result[m,d].
pub fn accelerator_fnn(
  n: usize,
  p: usize,
  d: usize,
  m: usize,
  first: &[f64],
  bias1: &[f64],
  second: &[f64],
  bias2: &[f64],
  data: &[f64],
) -> Vec<f64> {
  assert!(
    !(n == 0
      || p == 0
      || d == 0
      || m == 0
      || first.len() != n * p
      || bias1.len() != p
      || second.len() != p * d
      || bias2.len() != d
      || data.len() != m * n),
    "Invalid fnn dimensions"
  );
  let mut hidden = vec![0.0_f64; p];
  let mut result = vec![0.0_f64; m * d];
  for i in 0..m {
    for j in 0..p {
      hidden[j] = bias1[j];
      for k in 0..n {
        hidden[j] = hidden[j] + (data[i * n + k] * first[k * p + j]);
      }
      if hidden[j] < 0.0 {
        hidden[j] = 0.0;
      }
    }
    for j in 0..d {
      result[i * d + j] = bias2[j];
      for k in 0..p {
        result[i * d + j] = result[i * d + j] + (hidden[k] * second[k * d + j]);
      }
    }
  }
  result
}

// PU-NTM frame in row-major order. Dimensions follow SIZE_L, X, R, W, M, S as applicable.
// weights[length,inputs], keys[heads,length,width], values[heads,length,depth],
// recurrent[length,length], projection[length,channels], bias[length], data[inputs],
// queries[heads,width], rho[heads,depth], xi[channels], hidden[length] -> result[length].
// Mode 0 selects standard products and mode 1 selects causal convolution.
pub fn accelerator_fnn_frame(length: usize, inputs: usize, heads: usize, width: usize,
    depth: usize, channels: usize, mode: usize, weights: &[f64], keys: &[f64], values: &[f64],
    recurrent: &[f64], projection: &[f64], bias: &[f64], data: &[f64], queries: &[f64],
    rho: &[f64], xi: &[f64], hidden: &[f64]) -> Vec<f64> {
  assert!(!(length == 0 || inputs == 0 || heads == 0 || width == 0 || depth == 0 || channels == 0 ||
      mode > 1 || weights.len() != length * inputs || keys.len() != heads * length * width ||
      values.len() != heads * length * depth || recurrent.len() != length * length ||
      projection.len() != length * channels || bias.len() != length || data.len() != inputs ||
      queries.len() != heads * width || rho.len() != heads * depth || xi.len() != channels ||
      hidden.len() != length), "Invalid frame dimensions");
  let mut result = vec![0.0; length];
  for j in 0..length {
    let mut z = bias[j];
    if mode == 0 {
      for k in 0..inputs {
        z = z + weights[j * inputs + k] * data[k];
      }
      for i in 0..heads {
        for k in 0..width {
          z = z + keys[(i * length + j) * width + k] * queries[i * width + k];
        }
      }
      for i in 0..heads {
        for k in 0..depth {
          z = z + values[(i * length + j) * depth + k] * rho[i * depth + k];
        }
      }
      for k in 0..channels {
        z = z + projection[j * channels + k] * xi[k];
      }
      for k in 0..length {
        z = z + recurrent[j * length + k] * hidden[k];
      }
    }
    if mode == 1 {
      // Causal convolution along the position and head axes.
      for t in 0..j + 1 {
        if j - t < inputs {
          for k in 0..inputs {
            z = z + weights[t * inputs + k] * data[j - t];
          }
        }
      }
      for i in 0..heads {
        for g in 0..i + 1 {
          for t in 0..j + 1 {
            if j - t < width {
              for k in 0..width {
                z = z + keys[(g * length + t) * width + k] * queries[(i - g) * width + j - t];
              }
            }
          }
        }
      }
      for i in 0..heads {
        for g in 0..i + 1 {
          for t in 0..j + 1 {
            if j - t < depth {
              for k in 0..depth {
                z = z + values[(g * length + t) * depth + k] * rho[(i - g) * depth + j - t];
              }
            }
          }
        }
      }
      for t in 0..j + 1 {
        if j - t < channels {
          for k in 0..channels {
            z = z + projection[t * channels + k] * xi[j - t];
          }
        }
      }
      for t in 0..j + 1 {
        for k in 0..length {
          z = z + recurrent[t * length + k] * hidden[j - t];
        }
      }
    }
    let mut gate = 0.0;
    if z >= 0.0 {
      gate = 1.0 / (1.0 + f64::exp(-z));
    }
    if z < 0.0 {
      gate = f64::exp(z) / (1.0 + f64::exp(z));
    }
    result[j] = gate;
  }
  result
}
