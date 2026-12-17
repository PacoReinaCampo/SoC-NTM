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
// data -> scalar.
pub fn accelerator_scalar_oneplus_function(data: f64) -> f64 {
  let result: f64;
  let value: f64;
  let mut answer: f64;
  value = data;
  answer = 1.0 + (1.0 + (-(value).abs()).exp()).ln();
  if value > 0.0 {
    answer = answer + value;
  }
  result = answer;
  result
}

// Apply cosh to each element.
// data -> scalar.
pub fn accelerator_scalar_cosh_function(data: f64) -> f64 {
  let result: f64;
  let value: f64;
  let answer: f64;
  value = data;
  answer = (value).cosh();
  result = answer;
  result
}

// Apply sinh to each element.
// data -> scalar.
pub fn accelerator_scalar_sinh_function(data: f64) -> f64 {
  let result: f64;
  let value: f64;
  let answer: f64;
  value = data;
  answer = (value).sinh();
  result = answer;
  result
}

// Apply tanh to each element.
// data -> scalar.
pub fn accelerator_scalar_tanh_function(data: f64) -> f64 {
  let result: f64;
  let value: f64;
  let answer: f64;
  value = data;
  answer = (value).tanh();
  result = answer;
  result
}

// Apply exponentiator to each element.
// data -> scalar.
pub fn accelerator_scalar_exponentiator_function(data: f64) -> f64 {
  let result: f64;
  let value: f64;
  let answer: f64;
  value = data;
  answer = (value).exp();
  result = answer;
  result
}

// Apply logarithm to each element.
// data -> scalar.
pub fn accelerator_scalar_logarithm_function(data: f64) -> f64 {
  let result: f64;
  let value: f64;
  let answer: f64;
  value = data;
  assert!(value > 0.0, "scalar_logarithm_function");
  answer = (value).ln();
  result = answer;
  result
}
