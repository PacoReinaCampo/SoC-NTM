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

// Cross attention with residual feed-forward block and output projection.
// data[m,n], context[p,n], first[n,h], bias1[h], second[h,n], bias2[n], projection[n,d] -> result[m,d].
pub fn accelerator_controller(
  m: usize,
  n: usize,
  p: usize,
  h: usize,
  d: usize,
  data: &[f64],
  context: &[f64],
  first: &[f64],
  bias1: &[f64],
  second: &[f64],
  bias2: &[f64],
  projection: &[f64],
) -> Vec<f64> {
  assert!(
    !(m == 0
      || n == 0
      || p == 0
      || h == 0
      || d == 0
      || data.len() != m * n
      || context.len() != p * n
      || first.len() != n * h
      || bias1.len() != h
      || second.len() != h * n
      || bias2.len() != n
      || projection.len() != n * d),
    "Invalid controller dimensions"
  );
  let mut scores = vec![0.0_f64; p];
  let mut attended = vec![0.0_f64; m * n];
  let mut hidden = vec![0.0_f64; h];
  let mut layer = vec![0.0_f64; m * n];
  let mut result = vec![0.0_f64; m * d];
  let mut peak: f64;
  let mut total: f64;
  let mut dot: f64;
  let mut weighted: f64;
  for i in 0..m {
    for j in 0..p {
      dot = 0.0;
      for k in 0..n {
        dot = dot + (data[i * n + k] * context[j * n + k]);
      }
      scores[j] = dot / (n as f64).sqrt();
    }
    peak = scores[0];
    for j in 0..p {
      if scores[j] > peak {
        peak = scores[j];
      }
    }
    total = 0.0;
    for j in 0..p {
      scores[j] = (scores[j] - peak).exp();
      total = total + scores[j];
    }
    for k in 0..n {
      weighted = 0.0;
      for j in 0..p {
        weighted = weighted + (scores[j] * context[j * n + k]);
      }
      attended[i * n + k] = data[i * n + k] + (weighted / total);
    }
  }
  for i in 0..m {
    for j in 0..h {
      hidden[j] = bias1[j];
      for k in 0..n {
        hidden[j] = hidden[j] + (attended[i * n + k] * first[k * h + j]);
      }
      if hidden[j] < 0.0 {
        hidden[j] = 0.0;
      }
    }
    for j in 0..n {
      layer[i * n + j] = attended[i * n + j] + bias2[j];
      for k in 0..h {
        layer[i * n + j] = layer[i * n + j] + (hidden[k] * second[k * n + j]);
      }
    }
  }
  for i in 0..m {
    for j in 0..d {
      for k in 0..n {
        result[i * d + j] = result[i * d + j] + (layer[i * n + k] * projection[k * d + j]);
      }
    }
  }
  result
}

// PU-NTM frame in row-major order. Dimensions follow SIZE_L, X, R, W, M, S as applicable.
// weights[length,inputs], keys[heads,length,width], values[heads,length,depth],
// recurrent[length,length], projection[length,channels], bias[length], data[inputs],
// queries[heads,width], rho[heads,depth], xi[channels], hidden[length] -> result[length].
pub fn accelerator_controller_frame(length: usize, inputs: usize, heads: usize, width: usize,
    depth: usize, channels: usize, weights: &[f64], keys: &[f64], values: &[f64],
    recurrent: &[f64], projection: &[f64], bias: &[f64], data: &[f64], queries: &[f64],
    rho: &[f64], xi: &[f64], hidden: &[f64]) -> Vec<f64> {
  assert!(!(length == 0 || inputs == 0 || heads == 0 || width == 0 || depth == 0 || channels == 0 ||
      weights.len() != length * inputs || keys.len() != heads * length * width ||
      values.len() != heads * length * depth || recurrent.len() != length * length ||
      projection.len() != length * channels || bias.len() != length || data.len() != inputs ||
      queries.len() != heads * width || rho.len() != heads * depth || xi.len() != channels ||
      hidden.len() != length), "Invalid frame dimensions");
  let mut scores = vec![0.0; length];
  let mut result = vec![0.0; length];
  // Normalize each head over positions. Excluded positions keep zero weight.
  for i in 0..heads {
    let mut peak = 0.0;
    let mut active = 0.0;
    for j in 0..length {
      let mut score = 0.0;
      for k in 0..width {
        score = score + keys[(i * length + j) * width + k] * queries[i * width + k];
      }
      scores[j] = score / f64::sqrt(width as f64);
      if active == 0.0 || scores[j] > peak {
        peak = scores[j];
      }
      active = 1.0;
    }
    let mut total = 0.0;
    for j in 0..length {
      scores[j] = f64::exp(scores[j] - peak);
      total = total + scores[j];
    }
    if total > 0.0 {
      for j in 0..length {
        scores[j] = scores[j] / total;
      }
    }
    for j in 0..length {
      for k in 0..depth {
        result[j] = result[j] + scores[j] * (values[(i * length + j) * depth + k] * rho[i * depth + k]);
      }
    }
  }
  for j in 0..length {
    let mut z = bias[j];
    for k in 0..inputs {
      z = z + weights[j * inputs + k] * data[k];
    }
    for k in 0..length {
      z = z + recurrent[j * length + k] * hidden[k];
    }
    for k in 0..channels {
      z = z + projection[j * channels + k] * xi[k];
    }
    z = z + result[j];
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
