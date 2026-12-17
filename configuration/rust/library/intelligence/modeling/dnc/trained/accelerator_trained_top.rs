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

// Read external memory and project controller output with learned bias.
// keys[h,n], memory[m,n], projection[p,h,n], direct[p,d], hidden[d], bias[p] -> result[p].
pub fn accelerator_trained_top(
  h: usize,
  n: usize,
  m: usize,
  p: usize,
  d: usize,
  keys: &[f64],
  memory: &[f64],
  projection: &[f64],
  direct: &[f64],
  hidden: &[f64],
  bias: &[f64],
) -> Vec<f64> {
  assert!(
    !(h == 0
      || n == 0
      || m == 0
      || p == 0
      || d == 0
      || keys.len() != h * n
      || memory.len() != m * n
      || projection.len() != p * h * n
      || direct.len() != p * d
      || hidden.len() != d
      || bias.len() != p),
    "Invalid trained_top dimensions"
  );
  let mut reads = vec![0.0_f64; h * n];
  let mut scores = vec![0.0_f64; m];
  let mut result = vec![0.0_f64; p];
  let mut peak: f64;
  let mut total: f64;
  let mut dot: f64;
  for i in 0..h {
    for j in 0..m {
      dot = 0.0;
      for k in 0..n {
        dot = dot + (keys[i * n + k] * memory[j * n + k]);
      }
      scores[j] = dot / (n as f64).sqrt();
    }
    peak = scores[0];
    for j in 0..m {
      if scores[j] > peak {
        peak = scores[j];
      }
    }
    total = 0.0;
    for j in 0..m {
      scores[j] = (scores[j] - peak).exp();
      total = total + scores[j];
    }
    for j in 0..m {
      for k in 0..n {
        reads[i * n + k] = reads[i * n + k] + ((scores[j] / total) * memory[j * n + k]);
      }
    }
  }
  for i in 0..p {
    for j in 0..h {
      for k in 0..n {
        result[i] = result[i] + (projection[(i * h + j) * n + k] * reads[j * n + k]);
      }
    }
    for j in 0..d {
      result[i] = result[i] + (direct[i * d + j] * hidden[j]);
    }
  }
  for i in 0..p {
    result[i] = result[i] + bias[i];
  }
  result
}
