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

// Gauss-Jordan inverse with partial pivoting.
// data[n,n] -> result[n,n].
pub fn accelerator_matrix_inverse(n: usize, data: &[f64]) -> Vec<f64> {
  assert!(
    !(n == 0 || data.len() != n * n),
    "Invalid matrix_inverse dimensions"
  );
  let mut work = vec![0.0_f64; n * n];
  let mut result = vec![0.0_f64; n * n];
  let mut pivot: usize;
  let mut divisor: f64;
  let mut swap: f64;
  let mut factor: f64;
  for i in 0..n {
    for j in 0..n {
      work[i * n + j] = data[i * n + j];
    }
    result[i * n + i] = 1.0;
  }
  for i in 0..n {
    pivot = i;
    for j in (i + 1)..n {
      if (work[j * n + i]).abs() > (work[(pivot) * n + i]).abs() {
        pivot = j;
      }
    }
    divisor = work[(pivot) * n + i];
    assert!(divisor != 0.0, "matrix_inverse");
    for k in 0..n {
      swap = work[i * n + k];
      work[i * n + k] = work[(pivot) * n + k];
      work[(pivot) * n + k] = swap;
      swap = result[i * n + k];
      result[i * n + k] = result[(pivot) * n + k];
      result[(pivot) * n + k] = swap;
      work[i * n + k] = work[i * n + k] / divisor;
      result[i * n + k] = result[i * n + k] / divisor;
    }
    for j in 0..n {
      if j != i {
        factor = work[j * n + i];
        for k in 0..n {
          work[j * n + k] = work[j * n + k] - (factor * work[i * n + k]);
          result[j * n + k] = result[j * n + k] - (factor * result[i * n + k]);
        }
      }
    }
  }
  result
}
