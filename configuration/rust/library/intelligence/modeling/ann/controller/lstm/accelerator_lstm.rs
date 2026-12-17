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

// Standard LSTM step with candidate, input, forget and output rows.
// weights[4,m,n], recurrent[4,m,m], bias[4,m], previous[m], hidden[m], data[n] -> result[m].
pub fn accelerator_lstm(
  m: usize,
  n: usize,
  weights: &[f64],
  recurrent: &[f64],
  bias: &[f64],
  previous: &[f64],
  hidden: &[f64],
  data: &[f64],
) -> Vec<f64> {
  assert!(
    !(m == 0
      || n == 0
      || weights.len() != 4 * m * n
      || recurrent.len() != 4 * m * m
      || bias.len() != 4 * m
      || previous.len() != m
      || hidden.len() != m
      || data.len() != n),
    "Invalid lstm dimensions"
  );
  let mut gates = vec![0.0_f64; 4];
  let mut result = vec![0.0_f64; m];
  let mut cell: f64;
  let mut value: f64;
  for i in 0..m {
    for z in 0..4 {
      value = bias[z * m + i];
      for j in 0..n {
        value = value + (weights[(z * m + i) * n + j] * data[j]);
      }
      for j in 0..m {
        value = value + (recurrent[(z * m + i) * m + j] * hidden[j]);
      }
      if z == 0 {
        gates[z] = (value).tanh();
      } else {
        gates[z] = 0.5 + (0.5 * (value * 0.5).tanh());
      }
    }
    cell = (gates[2] * previous[i]) + (gates[1] * gates[0]);
    result[i] = gates[3] * (cell).tanh();
  }
  result
}

// PU-NTM frame in row-major order. Dimensions follow SIZE_L, X, R, W, M, S as applicable.
// weights[length,inputs], keys[heads,length,width], values[heads,length,depth],
// recurrent[length,length], projection[length,channels], bias[length], data[inputs],
// queries[heads,width], rho[heads,depth], xi[channels], hidden[length], previous[length] ->
// result[2 * length].
// Mode 0 selects standard products and mode 1 selects causal convolution.
// Pass zero previous cells after reset or resize. The result contains H followed by the new cells.
pub fn accelerator_lstm_frame(length: usize, inputs: usize, heads: usize, width: usize,
    depth: usize, channels: usize, mode: usize, weights: &[f64], keys: &[f64], values: &[f64],
    recurrent: &[f64], projection: &[f64], bias: &[f64], data: &[f64], queries: &[f64],
    rho: &[f64], xi: &[f64], hidden: &[f64], previous: &[f64]) -> Vec<f64> {
  assert!(!(length == 0 || inputs == 0 || heads == 0 || width == 0 || depth == 0 || channels == 0 ||
      mode > 1 || weights.len() != length * inputs || keys.len() != heads * length * width ||
      values.len() != heads * length * depth || recurrent.len() != length * length ||
      projection.len() != length * channels || bias.len() != length || data.len() != inputs ||
      queries.len() != heads * width || rho.len() != heads * depth || xi.len() != channels ||
      hidden.len() != length || previous.len() != length), "Invalid frame dimensions");
  let mut result = vec![0.0; 2 * length];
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
    result[length + j] = gate * previous[j] + gate * f64::tanh(z);
    result[j] = gate * f64::tanh(result[length + j]);
  }
  result
}
