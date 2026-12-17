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

// Accumulate activation gradients for memory weights.
// memory[t,h,n], upstream[t,m], inputs[t,m], candidate[t,m] -> result[m,h,n].
pub fn accelerator_lstm_activation_d_trainer(
  t: usize,
  h: usize,
  n: usize,
  m: usize,
  memory: &[f64],
  upstream: &[f64],
  inputs: &[f64],
  candidate: &[f64],
) -> Vec<f64> {
  assert!(
    !(t == 0
      || h == 0
      || n == 0
      || m == 0
      || memory.len() != t * h * n
      || upstream.len() != t * m
      || inputs.len() != t * m
      || candidate.len() != t * m),
    "Invalid lstm_activation_d_trainer dimensions"
  );
  let mut result = vec![0.0_f64; m * h * n];
  let mut total: f64;
  let mut delta: f64;
  for i in 0..m {
    for j in 0..h {
      for k in 0..n {
        total = 0.0;
        for z in 0..t {
          delta =
            (upstream[z * m + i] * inputs[z * m + i]) * (1.0 - (candidate[z * m + i] * candidate[z * m + i]));
          total = total + (delta * memory[(z * h + j) * n + k]);
        }
        result[(i * h + j) * n + k] = total;
      }
    }
  }
  result
}
