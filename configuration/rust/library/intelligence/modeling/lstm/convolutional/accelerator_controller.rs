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

// Convolutional LSTM step with candidate, input, forget and output rows.
// weights[4,m,n], recurrent[4,m,m], bias[4,m], previous[m], hidden[m], data[n] -> result[m].
pub fn accelerator_controller(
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
    "Invalid controller dimensions"
  );
  let mut gates = vec![0.0_f64; 4];
  let mut result = vec![0.0_f64; m];
  let mut cell: f64;
  let mut value: f64;
  for i in 0..m {
    for z in 0..4 {
      value = bias[z * m + i];
      for j in 0..n {
        value = value + (weights[(z * m + i) * n + j] * data[((i + n) - j) % n]);
      }
      for j in 0..m {
        value = value + (recurrent[(z * m + i) * m + j] * hidden[((i + m) - j) % m]);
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
