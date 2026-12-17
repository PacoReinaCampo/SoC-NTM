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

// Read external memory and project controller output.
// keys[h,n], memory[m,n], projection[p,h,n], direct[p,d], hidden[d] -> result[p].
pub fn accelerator_top(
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
      || hidden.len() != d),
    "Invalid top dimensions"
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
  result
}

// PU-NTM frame. Use flat row-major arrays and extents from 1 to 4.
// Pass X, Y, N, W, L, R sizes and the W, K, U, V, D, B, X, P, Q input streams.
// Return Y after the two updates of model_top. Each call starts from reset.
// weights[neurons * inputs], keys[heads * neurons * width], recurrent[neurons * neurons],
// projection[neurons * 2 * width], decoder[heads * neurons * (slots + width + 3)],
// bias[neurons], data[inputs], readout[heads * outputs * width], direct[outputs * neurons] ->
// result[outputs].
pub fn accelerator_top_frame(inputs: usize, outputs: usize, slots: usize, width: usize,
    neurons: usize, heads: usize, weights: &[f64], keys: &[f64], recurrent: &[f64],
    projection: &[f64], decoder: &[f64], bias: &[f64], data: &[f64], readout: &[f64],
    direct: &[f64]) -> Vec<f64> {
  assert!(!(inputs > 4 || inputs == 0 || outputs > 4 || outputs == 0 || slots > 4 || slots == 0 ||
      width > 4 || width == 0 || neurons > 4 || neurons == 0 || heads > 4 || heads == 0 ||
      weights.len() != neurons * inputs || keys.len() != heads * neurons * width ||
      recurrent.len() != neurons * neurons || projection.len() != neurons * 2 * width ||
      decoder.len() != heads * neurons * (slots + width + 3) || bias.len() != neurons ||
      data.len() != inputs || readout.len() != heads * outputs * width ||
      direct.len() != outputs * neurons), "Invalid frame dimensions");
  let mut hidden = vec![0.0; neurons];
  let mut following = vec![0.0; neurons];
  let mut xi = vec![0.0; 2 * width];
  let mut rho = vec![0.0; heads * (slots + width + 3)];
  let mut memory = vec![0.0; slots * width];
  let mut reads = vec![0.0; heads * width];
  let mut attention = vec![0.0; heads * slots];
  let mut result = vec![0.0; outputs];
  // SIZE_T_IN = 3. Reset is followed by two controller steps on the same input.
  for l in 0..neurons {
    hidden[l] = 0.0;
  }
  for j in 0..slots * width {
    memory[j] = 0.0;
  }
  for j in 0..heads * slots {
    attention[j] = 0.0;
  }
  for step in 0..2 {
    // XI packs the add vector followed by the erase vector. RHO is head-major.
    for s in 0..2 * width {
      let mut xi_sum = 0.0;
      for l in 0..neurons {
        xi_sum = xi_sum + projection[l * 2 * width + s] * hidden[l];
      }
      xi[s] = xi_sum;
    }
    for i in 0..heads {
      for t in 0..slots + width + 3 {
        let mut rho_sum = 0.0;
        for l in 0..neurons {
          rho_sum = rho_sum + decoder[(i * neurons + l) * (slots + width + 3) + t] * hidden[l];
        }
        rho[i * (slots + width + 3) + t] = rho_sum;
      }
    }
    // All heads use the previous weights. Apply every erase term before adding.
    for j in 0..slots {
      for k in 0..width {
        let mut mask = 1.0;
        let mut addition = 0.0;
        for i in 0..heads {
          mask = mask - attention[i * slots + j] * xi[width + k];
          addition = addition + attention[i * slots + j] * xi[k];
        }
        memory[j * width + k] = memory[j * width + k] * mask + addition;
      }
    }
    for i in 0..heads {
      for k in 0..width {
        let mut read_sum = 0.0;
        for j in 0..slots {
          read_sum = read_sum + attention[i * slots + j] * memory[j * width + k];
        }
        reads[i * width + k] = read_sum;
      }
    }
    // Only the first address is consumed. At reset RHO is zero, so gamma is zero
    // and the normalized weights are uniform regardless of the initial memory.
    if step == 0 {
      for j in 0..heads * slots {
        attention[j] = 1.0 / (slots as f64);
      }
    }
    // Compute every row from the same previous hidden vector.
    for l in 0..neurons {
      let mut activation = bias[l];
      for x in 0..inputs {
        activation = activation + weights[l * inputs + x] * data[x];
      }
      for i in 0..heads {
        for k in 0..width {
          activation = activation + keys[(i * neurons + l) * width + k] * reads[i * width + k];
        }
        for t in 0..slots + width + 3 {
          activation = activation + decoder[(i * neurons + l) * (slots + width + 3) + t] * rho[i * (slots + width + 3) + t];
        }
      }
      for s in 0..2 * width {
        activation = activation + projection[l * 2 * width + s] * xi[s];
      }
      for t in 0..neurons {
        activation = activation + recurrent[l * neurons + t] * hidden[t];
      }
      let decay = f64::exp(-f64::abs(activation));
      following[l] = 1.0 / (1.0 + decay);
      if activation < 0.0 {
        following[l] = decay / (1.0 + decay);
      }
    }
    for l in 0..neurons {
      hidden[l] = following[l];
    }
  }
  // P has axes R,Y,W. Q has axes Y,L.
  for y in 0..outputs {
    let mut projected = 0.0;
    for l in 0..neurons {
      projected = projected + direct[y * neurons + l] * hidden[l];
    }
    for i in 0..heads {
      for k in 0..width {
        projected = projected + readout[(i * outputs + y) * width + k] * reads[i * width + k];
      }
    }
    result[y] = projected;
  }
  result
}
