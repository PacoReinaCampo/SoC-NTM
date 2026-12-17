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

// Interpolate, apply the causal shift and normalize each head.
// keys[n], strength, gate, shift[m], gamma, memory[m,n], previous[m] -> result[m].
pub fn accelerator_addressing(
  n: usize,
  m: usize,
  keys: &[f64],
  strength: f64,
  gate: f64,
  shift: &[f64],
  gamma: f64,
  memory: &[f64],
  previous: &[f64],
) -> Vec<f64> {
  assert!(
    !(n == 0
      || m == 0
      || keys.len() != n
      || shift.len() != m
      || memory.len() != m * n
      || previous.len() != m),
    "Invalid addressing dimensions"
  );
  let mut scores = vec![0.0_f64; m];
  let mut lookup = vec![0.0_f64; m];
  let mut result = vec![0.0_f64; m];
  let mut peak: f64;
  let mut total: f64;
  let mut dot: f64;
  let mut aa: f64;
  let mut bb: f64;
  let mut shifted: f64;
  peak = 0.0;
  total = 0.0;
  for i in 0..m {
    dot = 0.0;
    aa = 0.0;
    bb = 0.0;
    for j in 0..n {
      dot = dot + (keys[j] * memory[(i) * n + j]);
      aa = aa + (keys[j] * keys[j]);
      bb = bb + (memory[(i) * n + j] * memory[(i) * n + j]);
    }
    scores[i] = 0.0;
    if aa > 0.0 && bb > 0.0 {
      scores[i] = strength * (dot / ((aa).sqrt() * (bb).sqrt()));
    }
  }
  for i in 0..m {
    if total == 0.0 {
      peak = scores[i];
    }
    if scores[i] > peak {
      total = total * ((peak - scores[i])).exp();
      peak = scores[i];
    }
    scores[i] = ((scores[i] - peak)).exp();
    total = total + scores[i];
    lookup[i] = ((gate * scores[i]) / total) + ((1.0 - gate) * previous[i]);
  }
  assert!(gamma >= 0.0, "addressing");
  total = 0.0;
  for i in 0..m {
    shifted = 0.0;
    for j in 0..(i + 1) {
      shifted = shifted + (lookup[j] * shift[i - j]);
    }
    if gamma == 0.0 {
      result[i] = 1.0;
    } else {
      assert!(shifted >= 0.0, "addressing");
      if shifted > 0.0 {
        result[i] = ((gamma * (shifted).ln())).exp();
      }
    }
    total = total + result[i];
  }
  if total > 0.0 {
    for i in 0..m {
      result[i] = result[i] / total;
    }
  }
  result
}

// PU-NTM frame. Use flat row-major arrays and extents from 1 to 4.
// Pass N, W, R sizes. Each head has its own shift and previous weights.
// Use nonnegative gates, weights, shifts and exponents. Gamma zero resets a head.
// keys[heads * width], strength[heads], gate[heads], shift[heads * slots], gamma[heads],
// memory[slots * width], previous[heads * slots] -> result[heads * slots].
pub fn accelerator_addressing_frame(slots: usize, width: usize, heads: usize, keys: &[f64],
    strength: &[f64], gate: &[f64], shift: &[f64], gamma: &[f64], memory: &[f64], previous: &[f64]) -> Vec<f64> {
  assert!(!(slots > 4 || slots == 0 || width > 4 || width == 0 || heads > 4 || heads == 0 ||
      keys.len() != heads * width || strength.len() != heads || gate.len() != heads ||
      shift.len() != heads * slots || gamma.len() != heads || memory.len() != slots * width ||
      previous.len() != heads * slots), "Invalid frame dimensions");
  let mut scores = vec![0.0; slots];
  let mut mixed = vec![0.0; slots];
  let mut result = vec![0.0; heads * slots];
  // Carry the prefix denominator across heads as in function_matrix_softmax.
  let mut peak = 0.0;
  let mut total = 0.0;
  for i in 0..heads {
    for j in 0..slots {
      let mut dot = 0.0;
      let mut key_norm = 0.0;
      let mut row_norm = 0.0;
      for k in 0..width {
        let key_value = keys[i * width + k];
        let cell_value = memory[j * width + k];
        dot = dot + key_value * cell_value;
        key_norm = key_norm + key_value * key_value;
        row_norm = row_norm + cell_value * cell_value;
      }
      scores[j] = 0.0;
      if key_norm > 0.0 && row_norm > 0.0 {
        scores[j] = strength[i] * (dot / (f64::sqrt(key_norm) * f64::sqrt(row_norm)));
      }
    }
    for j in 0..slots {
      if total == 0.0 {
        peak = scores[j];
      }
      if scores[j] > peak {
        total = total * f64::exp(peak - scores[j]);
        peak = scores[j];
      }
      scores[j] = f64::exp(scores[j] - peak);
      total = total + scores[j];
      mixed[j] = gate[i] * (scores[j] / total) + (1.0 - gate[i]) * previous[i * slots + j];
    }
    // The HDL convolution truncates each sum at the current memory location.
    let mut weight_sum = 0.0;
    for j in 0..slots {
      let mut shifted = 0.0;
      for t in 0..j + 1 {
        shifted = shifted + mixed[t] * shift[i * slots + j - t];
      }
      result[i * slots + j] = 0.0;
      if gamma[i] == 0.0 {
        result[i * slots + j] = 1.0;
      }
      if gamma[i] > 0.0 && shifted > 0.0 {
        result[i * slots + j] = f64::exp(gamma[i] * f64::ln(shifted));
      }
      weight_sum = weight_sum + result[i * slots + j];
    }
    if weight_sum > 0.0 {
      for j in 0..slots {
        result[i * slots + j] = result[i * slots + j] / weight_sum;
      }
    }
  }
  result
}
