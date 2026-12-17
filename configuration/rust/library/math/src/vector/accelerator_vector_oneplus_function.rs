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

// Apply one plus softplus to each element.
// data[n] -> result[n].
pub fn accelerator_vector_oneplus_function(n: usize, data: &[f64]) -> Vec<f64> {
  assert!(
    !(n == 0 || data.len() != n),
    "Invalid vector_oneplus_function dimensions"
  );
  let mut result = vec![0.0_f64; n];
  let mut value: f64;
  let mut answer: f64;
  for i in 0..n {
    value = data[i];
    answer = 1.0 + (1.0 + (-(value).abs()).exp()).ln();
    if value > 0.0 {
      answer = answer + value;
    }
    result[i] = answer;
  }
  result
}

// Apply cosh to each element.
// data[n] -> result[n].
pub fn accelerator_vector_cosh_function(n: usize, data: &[f64]) -> Vec<f64> {
  assert!(
    !(n == 0 || data.len() != n),
    "Invalid vector_cosh_function dimensions"
  );
  let mut result = vec![0.0_f64; n];
  let mut value: f64;
  let mut answer: f64;
  for i in 0..n {
    value = data[i];
    answer = (value).cosh();
    result[i] = answer;
  }
  result
}

// Apply sinh to each element.
// data[n] -> result[n].
pub fn accelerator_vector_sinh_function(n: usize, data: &[f64]) -> Vec<f64> {
  assert!(
    !(n == 0 || data.len() != n),
    "Invalid vector_sinh_function dimensions"
  );
  let mut result = vec![0.0_f64; n];
  let mut value: f64;
  let mut answer: f64;
  for i in 0..n {
    value = data[i];
    answer = (value).sinh();
    result[i] = answer;
  }
  result
}

// Apply tanh to each element.
// data[n] -> result[n].
pub fn accelerator_vector_tanh_function(n: usize, data: &[f64]) -> Vec<f64> {
  assert!(
    !(n == 0 || data.len() != n),
    "Invalid vector_tanh_function dimensions"
  );
  let mut result = vec![0.0_f64; n];
  let mut value: f64;
  let mut answer: f64;
  for i in 0..n {
    value = data[i];
    answer = (value).tanh();
    result[i] = answer;
  }
  result
}

// Apply exponentiator to each element.
// data[n] -> result[n].
pub fn accelerator_vector_exponentiator_function(n: usize, data: &[f64]) -> Vec<f64> {
  assert!(
    !(n == 0 || data.len() != n),
    "Invalid vector_exponentiator_function dimensions"
  );
  let mut result = vec![0.0_f64; n];
  let mut value: f64;
  let mut answer: f64;
  for i in 0..n {
    value = data[i];
    answer = (value).exp();
    result[i] = answer;
  }
  result
}

// Apply logarithm to each element.
// data[n] -> result[n].
pub fn accelerator_vector_logarithm_function(n: usize, data: &[f64]) -> Vec<f64> {
  assert!(
    !(n == 0 || data.len() != n),
    "Invalid vector_logarithm_function dimensions"
  );
  let mut result = vec![0.0_f64; n];
  let mut value: f64;
  let mut answer: f64;
  for i in 0..n {
    value = data[i];
    assert!(value > 0.0, "vector_logarithm_function");
    answer = (value).ln();
    result[i] = answer;
  }
  result
}
