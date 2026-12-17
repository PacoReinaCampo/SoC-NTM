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
// data[m,n] -> result[m,n].
pub fn accelerator_matrix_oneplus_function(m: usize, n: usize, data: &[f64]) -> Vec<f64> {
  assert!(
    !(m == 0 || n == 0 || data.len() != m * n),
    "Invalid matrix_oneplus_function dimensions"
  );
  let mut result = vec![0.0_f64; m * n];
  let mut value: f64;
  let mut answer: f64;
  for i in 0..m {
    for j in 0..n {
      value = data[i * n + j];
      answer = 1.0 + (1.0 + (-(value).abs()).exp()).ln();
      if value > 0.0 {
        answer = answer + value;
      }
      result[i * n + j] = answer;
    }
  }
  result
}

// Apply cosh to each element.
// data[m,n] -> result[m,n].
pub fn accelerator_matrix_cosh_function(m: usize, n: usize, data: &[f64]) -> Vec<f64> {
  assert!(
    !(m == 0 || n == 0 || data.len() != m * n),
    "Invalid matrix_cosh_function dimensions"
  );
  let mut result = vec![0.0_f64; m * n];
  let mut value: f64;
  let mut answer: f64;
  for i in 0..m {
    for j in 0..n {
      value = data[i * n + j];
      answer = (value).cosh();
      result[i * n + j] = answer;
    }
  }
  result
}

// Apply sinh to each element.
// data[m,n] -> result[m,n].
pub fn accelerator_matrix_sinh_function(m: usize, n: usize, data: &[f64]) -> Vec<f64> {
  assert!(
    !(m == 0 || n == 0 || data.len() != m * n),
    "Invalid matrix_sinh_function dimensions"
  );
  let mut result = vec![0.0_f64; m * n];
  let mut value: f64;
  let mut answer: f64;
  for i in 0..m {
    for j in 0..n {
      value = data[i * n + j];
      answer = (value).sinh();
      result[i * n + j] = answer;
    }
  }
  result
}

// Apply tanh to each element.
// data[m,n] -> result[m,n].
pub fn accelerator_matrix_tanh_function(m: usize, n: usize, data: &[f64]) -> Vec<f64> {
  assert!(
    !(m == 0 || n == 0 || data.len() != m * n),
    "Invalid matrix_tanh_function dimensions"
  );
  let mut result = vec![0.0_f64; m * n];
  let mut value: f64;
  let mut answer: f64;
  for i in 0..m {
    for j in 0..n {
      value = data[i * n + j];
      answer = (value).tanh();
      result[i * n + j] = answer;
    }
  }
  result
}

// Apply exponentiator to each element.
// data[m,n] -> result[m,n].
pub fn accelerator_matrix_exponentiator_function(m: usize, n: usize, data: &[f64]) -> Vec<f64> {
  assert!(
    !(m == 0 || n == 0 || data.len() != m * n),
    "Invalid matrix_exponentiator_function dimensions"
  );
  let mut result = vec![0.0_f64; m * n];
  let mut value: f64;
  let mut answer: f64;
  for i in 0..m {
    for j in 0..n {
      value = data[i * n + j];
      answer = (value).exp();
      result[i * n + j] = answer;
    }
  }
  result
}

// Apply logarithm to each element.
// data[m,n] -> result[m,n].
pub fn accelerator_matrix_logarithm_function(m: usize, n: usize, data: &[f64]) -> Vec<f64> {
  assert!(
    !(m == 0 || n == 0 || data.len() != m * n),
    "Invalid matrix_logarithm_function dimensions"
  );
  let mut result = vec![0.0_f64; m * n];
  let mut value: f64;
  let mut answer: f64;
  for i in 0..m {
    for j in 0..n {
      value = data[i * n + j];
      assert!(value > 0.0, "matrix_logarithm_function");
      answer = (value).ln();
      result[i * n + j] = answer;
    }
  }
  result
}
