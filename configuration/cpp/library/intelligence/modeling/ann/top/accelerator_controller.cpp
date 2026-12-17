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

#include "../ann_controller.hpp"
#include <cmath>
#include <stdexcept>

// Cross attention with residual feed-forward block and output projection.
// data[m,n], context[p,n], first[n,h], bias1[h], second[h,n], bias2[n], projection[n,d] -> result[m,d].
std::vector<double> ntm_modeling_ann_top_controller(
    std::size_t m, std::size_t n, std::size_t p, std::size_t h, std::size_t d,
    const std::vector<double>& data, const std::vector<double>& context, const std::vector<double>& first,
    const std::vector<double>& bias1, const std::vector<double>& second, const std::vector<double>& bias2,
    const std::vector<double>& projection) {
  if (m == 0 || n == 0 || p == 0 || h == 0 || d == 0 || data.size() != m * n || context.size() != p * n ||
      first.size() != n * h || bias1.size() != h || second.size() != h * n || bias2.size() != n ||
      projection.size() != n * d)
    throw std::invalid_argument("Invalid controller dimensions");
  std::vector<double> scores(p);
  std::vector<double> attended(m * n);
  std::vector<double> hidden(h);
  std::vector<double> layer(m * n);
  std::vector<double> result(m * d);
  double peak;
  double total;
  double dot;
  double weighted;
  for (size_t i = 0; i < m; ++i) {
    for (size_t j = 0; j < p; ++j) {
      dot = 0.0;
      for (size_t k = 0; k < n; ++k) {
        dot = dot + (data[i * n + k] * context[j * n + k]);
      }
      scores[j] = dot / std::sqrt((double)n);
    }
    peak = scores[0];
    for (size_t j = 0; j < p; ++j) {
      if (scores[j] > peak) {
        peak = scores[j];
      }
    }
    total = 0.0;
    for (size_t j = 0; j < p; ++j) {
      scores[j] = std::exp((scores[j] - peak));
      total = total + scores[j];
    }
    for (size_t k = 0; k < n; ++k) {
      weighted = 0.0;
      for (size_t j = 0; j < p; ++j) {
        weighted = weighted + (scores[j] * context[j * n + k]);
      }
      attended[i * n + k] = data[i * n + k] + (weighted / total);
    }
  }
  for (size_t i = 0; i < m; ++i) {
    for (size_t j = 0; j < h; ++j) {
      hidden[j] = bias1[j];
      for (size_t k = 0; k < n; ++k) {
        hidden[j] = hidden[j] + (attended[i * n + k] * first[k * h + j]);
      }
      if (hidden[j] < 0.0) {
        hidden[j] = 0.0;
      }
    }
    for (size_t j = 0; j < n; ++j) {
      layer[i * n + j] = attended[i * n + j] + bias2[j];
      for (size_t k = 0; k < h; ++k) {
        layer[i * n + j] = layer[i * n + j] + (hidden[k] * second[k * n + j]);
      }
    }
  }
  for (size_t i = 0; i < m; ++i) {
    for (size_t j = 0; j < d; ++j) {
      for (size_t k = 0; k < n; ++k) {
        result[i * d + j] = result[i * d + j] + (layer[i * n + k] * projection[k * d + j]);
      }
    }
  }
  return result;
}

// PU-NTM frame in row-major order. Dimensions follow SIZE_L, X, R, W, M, S as applicable.
// weights[length,inputs], keys[heads,length,width], values[heads,length,depth],
// recurrent[length,length], projection[length,channels], bias[length], data[inputs],
// queries[heads,width], rho[heads,depth], xi[channels], hidden[length] -> result[length].
std::vector<double> accelerator_controller_frame(std::size_t length, std::size_t inputs,
    std::size_t heads, std::size_t width, std::size_t depth, std::size_t channels,
    const std::vector<double>& weights, const std::vector<double>& keys,
    const std::vector<double>& values, const std::vector<double>& recurrent,
    const std::vector<double>& projection, const std::vector<double>& bias,
    const std::vector<double>& data, const std::vector<double>& queries,
    const std::vector<double>& rho, const std::vector<double>& xi,
    const std::vector<double>& hidden) {
  if (length == 0 || inputs == 0 || heads == 0 || width == 0 || depth == 0 || channels == 0 ||
      weights.size() != length * inputs || keys.size() != heads * length * width ||
      values.size() != heads * length * depth || recurrent.size() != length * length ||
      projection.size() != length * channels || bias.size() != length || data.size() != inputs ||
      queries.size() != heads * width || rho.size() != heads * depth || xi.size() != channels ||
      hidden.size() != length)
    throw std::invalid_argument("Invalid frame dimensions");
  std::vector<double> scores(length);
  std::vector<double> result(length);
  // Normalize each head over positions. Excluded positions keep zero weight.
  for (std::size_t i = 0; i < heads; ++i) {
    double peak = 0.0;
    double active = 0.0;
    for (std::size_t j = 0; j < length; ++j) {
      double score = 0.0;
      for (std::size_t k = 0; k < width; ++k) {
        score = score + keys[(i * length + j) * width + k] * queries[i * width + k];
      }
      scores[j] = score / std::sqrt(width);
      if (active == 0.0 || scores[j] > peak) {
        peak = scores[j];
      }
      active = 1.0;
    }
    double total = 0.0;
    for (std::size_t j = 0; j < length; ++j) {
      scores[j] = std::exp(scores[j] - peak);
      total = total + scores[j];
    }
    if (total > 0.0) {
      for (std::size_t j = 0; j < length; ++j) {
        scores[j] = scores[j] / total;
      }
    }
    for (std::size_t j = 0; j < length; ++j) {
      for (std::size_t k = 0; k < depth; ++k) {
        result[j] = result[j] + scores[j] * (values[(i * length + j) * depth + k] * rho[i * depth + k]);
      }
    }
  }
  for (std::size_t j = 0; j < length; ++j) {
    double z = bias[j];
    for (std::size_t k = 0; k < inputs; ++k) {
      z = z + weights[j * inputs + k] * data[k];
    }
    for (std::size_t k = 0; k < length; ++k) {
      z = z + recurrent[j * length + k] * hidden[k];
    }
    for (std::size_t k = 0; k < channels; ++k) {
      z = z + projection[j * channels + k] * xi[k];
    }
    z = z + result[j];
    double gate = 0.0;
    if (z >= 0.0) {
      gate = 1.0 / (1.0 + std::exp(-z));
    }
    if (z < 0.0) {
      gate = std::exp(z) / (1.0 + std::exp(z));
    }
    result[j] = gate;
  }
  return result;
}
