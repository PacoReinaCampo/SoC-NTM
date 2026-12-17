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

// Scaled dot-product attention per head with additive mask.
// keys[h,p,n], queries[h,m,n], values[h,p,d], mask[m,p] -> result[h,m,d].
pub fn accelerator_masked_multi_head_attention(
  h: usize,
  p: usize,
  n: usize,
  m: usize,
  d: usize,
  keys: &[f64],
  queries: &[f64],
  values: &[f64],
  mask: &[f64],
) -> Vec<f64> {
  assert!(
    !(h == 0
      || p == 0
      || n == 0
      || m == 0
      || d == 0
      || keys.len() != h * p * n
      || queries.len() != h * m * n
      || values.len() != h * p * d
      || mask.len() != m * p),
    "Invalid masked_multi_head_attention dimensions"
  );
  let mut scores = vec![0.0_f64; p];
  let mut result = vec![0.0_f64; h * m * d];
  let mut peak: f64;
  let mut total: f64;
  let mut dot: f64;
  let mut weighted: f64;
  for z in 0..h {
    for i in 0..m {
      for j in 0..p {
        dot = 0.0;
        for k in 0..n {
          dot = dot + (queries[(z * m + i) * n + k] * keys[(z * p + j) * n + k]);
        }
        scores[j] = (dot / (n as f64).sqrt()) + mask[i * p + j];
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
      for k in 0..d {
        weighted = 0.0;
        for j in 0..p {
          weighted = weighted + (scores[j] * values[(z * p + j) * d + k]);
        }
        result[(z * m + i) * d + k] = weighted / total;
      }
    }
  }
  result
}

// PU-NTM frame in row-major order. Dimensions follow SIZE_L, X, R, W, M, S as applicable.
// weights[length,heads,depth], keys[heads,length,width], values[heads,length,depth],
// queries[heads,width], mask[length] -> result[length].
pub fn accelerator_masked_multi_head_attention_frame(length: usize, heads: usize, width: usize,
    depth: usize, weights: &[f64], keys: &[f64], values: &[f64], queries: &[f64], mask: &[f64]) -> Vec<f64> {
  assert!(!(length == 0 || heads == 0 || width == 0 || depth == 0 ||
      weights.len() != length * heads * depth || keys.len() != heads * length * width ||
      values.len() != heads * length * depth || queries.len() != heads * width ||
      mask.len() != length), "Invalid frame dimensions");
  let mut scores = vec![0.0; length];
  let mut attended = vec![0.0; heads * depth];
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
      if mask[j] != 0.0 {
        if active == 0.0 || scores[j] > peak {
          peak = scores[j];
        }
        active = 1.0;
      }
    }
    let mut total = 0.0;
    for j in 0..length {
      if mask[j] == 0.0 {
        scores[j] = 0.0;
      }
      if mask[j] != 0.0 {
        scores[j] = f64::exp(scores[j] - peak);
      }
      total = total + scores[j];
    }
    if total > 0.0 {
      for j in 0..length {
        scores[j] = scores[j] / total;
      }
    }
    for k in 0..depth {
      let mut weighted = 0.0;
      for j in 0..length {
        weighted = weighted + scores[j] * values[(i * length + j) * depth + k];
      }
      attended[i * depth + k] = weighted;
    }
  }
  for j in 0..length {
    let mut z = 0.0;
    for k in 0..heads * depth {
      z = z + weights[j * heads * depth + k] * attended[k];
    }
    result[j] = z;
  }
  result
}
