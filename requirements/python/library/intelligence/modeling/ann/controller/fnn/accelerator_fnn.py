###################################################################################
##                                            __ _      _     _                  ##
##                                           / _(_)    | |   | |                 ##
##                __ _ _   _  ___  ___ _ __ | |_ _  ___| | __| |                 ##
##               / _` | | | |/ _ \/ _ \ '_ \|  _| |/ _ \ |/ _` |                 ##
##              | (_| | |_| |  __/  __/ | | | | | |  __/ | (_| |                 ##
##               \__, |\__,_|\___|\___|_| |_|_| |_|\___|_|\__,_|                 ##
##                  | |                                                          ##
##                  |_|                                                          ##
##                                                                               ##
##                                                                               ##
##              PU-NTM                                                           ##
##              Numerical accelerator model                                      ##
##                                                                               ##
###################################################################################

###################################################################################
##                                                                               ##
## Copyright (c) 2020-2024 by the author(s)                                      ##
##                                                                               ##
## Permission is hereby granted, free of charge, to any person obtaining a copy  ##
## of this software and associated documentation files (the "Software"), to deal ##
## in the Software without restriction, including without limitation the rights  ##
## to use, copy, modify, merge, publish, distribute, sublicense, and/or sell     ##
## copies of the Software, and to permit persons to whom the Software is         ##
## furnished to do so, subject to the following conditions:                      ##
##                                                                               ##
## The above copyright notice and this permission notice shall be included in    ##
## all copies or substantial portions of the Software.                           ##
##                                                                               ##
## THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR    ##
## IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,      ##
## FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE   ##
## AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER        ##
## LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, ##
## OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN     ##
## THE SOFTWARE.                                                                 ##
##                                                                               ##
## ============================================================================= ##
## Author(s):                                                                    ##
##   Paco Reina Campo <pacoreinacampo@queenfield.tech>                           ##
##                                                                               ##
###################################################################################

import math

import numpy as np


def accelerator_fnn(first, bias1, second, bias2, data):
  """Two affine layers with a rectified hidden layer.
  first[n, p], bias1[p], second[p, d], bias2[d], data[m, n] -> result[m, d]."""
  first = np.asarray(first, dtype=float)
  if first.ndim != 2 or not first.size:
    raise ValueError("Invalid rank or empty first")
  n = first.shape[0]
  p = first.shape[1]
  bias1 = np.asarray(bias1, dtype=float)
  if bias1.ndim == 2 and 1 in bias1.shape:
    bias1 = bias1.reshape(-1)
  if bias1.ndim != 1 or not bias1.size:
    raise ValueError("Invalid rank or empty bias1")
  if bias1.shape != (p,):
    raise ValueError("Incompatible bias1 dimensions")
  second = np.asarray(second, dtype=float)
  if second.ndim != 2 or not second.size:
    raise ValueError("Invalid rank or empty second")
  d = second.shape[1]
  if second.shape != (p, d):
    raise ValueError("Incompatible second dimensions")
  bias2 = np.asarray(bias2, dtype=float)
  if bias2.ndim == 2 and 1 in bias2.shape:
    bias2 = bias2.reshape(-1)
  if bias2.ndim != 1 or not bias2.size:
    raise ValueError("Invalid rank or empty bias2")
  if bias2.shape != (d,):
    raise ValueError("Incompatible bias2 dimensions")
  data = np.asarray(data, dtype=float)
  if data.ndim != 2 or not data.size:
    raise ValueError("Invalid rank or empty data")
  m = data.shape[0]
  if data.shape != (m, n):
    raise ValueError("Incompatible data dimensions")
  hidden = np.zeros((p,))
  result = np.zeros((m, d))
  for i in range(m):
    for j in range(p):
      hidden[j] = bias1[j]
      for k in range(n):
        hidden[j] += data[i, k] * first[k, j]
      if hidden[j] < 0.0:
        hidden[j] = 0.0
    for j in range(d):
      result[i, j] = bias2[j]
      for k in range(p):
        result[i, j] += hidden[k] * second[k, j]
  return result

# PU-NTM frame in row-major order. Dimensions follow SIZE_L, X, R, W, M, S as applicable.
# weights[length,inputs], keys[heads,length,width], values[heads,length,depth],
# recurrent[length,length], projection[length,channels], bias[length], data[inputs],
# queries[heads,width], rho[heads,depth], xi[channels], hidden[length] -> result[length].
# Mode 0 selects standard products and mode 1 selects causal convolution.
def accelerator_fnn_frame(length, inputs, heads, width, depth, channels, mode, weights, keys,
    values, recurrent, projection, bias, data, queries, rho, xi, hidden):
  weights = np.asarray(weights, dtype=float).reshape(-1)
  keys = np.asarray(keys, dtype=float).reshape(-1)
  values = np.asarray(values, dtype=float).reshape(-1)
  recurrent = np.asarray(recurrent, dtype=float).reshape(-1)
  projection = np.asarray(projection, dtype=float).reshape(-1)
  bias = np.asarray(bias, dtype=float).reshape(-1)
  data = np.asarray(data, dtype=float).reshape(-1)
  queries = np.asarray(queries, dtype=float).reshape(-1)
  rho = np.asarray(rho, dtype=float).reshape(-1)
  xi = np.asarray(xi, dtype=float).reshape(-1)
  hidden = np.asarray(hidden, dtype=float).reshape(-1)
  if (length <= 0 or not isinstance(length, (int, np.integer)) or inputs <= 0 or
      not isinstance(inputs, (int, np.integer)) or heads <= 0 or
      not isinstance(heads, (int, np.integer)) or width <= 0 or
      not isinstance(width, (int, np.integer)) or depth <= 0 or
      not isinstance(depth, (int, np.integer)) or channels <= 0 or
      not isinstance(channels, (int, np.integer)) or mode < 0 or mode > 1 or
      not isinstance(mode, (int, np.integer)) or weights.size != length * inputs or
      keys.size != heads * length * width or values.size != heads * length * depth or
      recurrent.size != length * length or projection.size != length * channels or
      bias.size != length or data.size != inputs or queries.size != heads * width or
      rho.size != heads * depth or xi.size != channels or hidden.size != length):
    raise ValueError("Invalid frame dimensions")
  result = np.zeros(length)
  for j in range(length):
    z = bias[j]
    if mode == 0:
      for k in range(inputs):
        z = z + weights[j * inputs + k] * data[k]
      for i in range(heads):
        for k in range(width):
          z = z + keys[(i * length + j) * width + k] * queries[i * width + k]
      for i in range(heads):
        for k in range(depth):
          z = z + values[(i * length + j) * depth + k] * rho[i * depth + k]
      for k in range(channels):
        z = z + projection[j * channels + k] * xi[k]
      for k in range(length):
        z = z + recurrent[j * length + k] * hidden[k]
    if mode == 1:
      # Causal convolution along the position and head axes.
      for t in range(j + 1):
        if j - t < inputs:
          for k in range(inputs):
            z = z + weights[t * inputs + k] * data[j - t]
      for i in range(heads):
        for g in range(i + 1):
          for t in range(j + 1):
            if j - t < width:
              for k in range(width):
                z = z + keys[(g * length + t) * width + k] * queries[(i - g) * width + j - t]
      for i in range(heads):
        for g in range(i + 1):
          for t in range(j + 1):
            if j - t < depth:
              for k in range(depth):
                z = z + values[(g * length + t) * depth + k] * rho[(i - g) * depth + j - t]
      for t in range(j + 1):
        if j - t < channels:
          for k in range(channels):
            z = z + projection[t * channels + k] * xi[j - t]
      for t in range(j + 1):
        for k in range(length):
          z = z + recurrent[t * length + k] * hidden[j - t]
    gate = 0.0
    if z >= 0.0:
      gate = 1.0 / (1.0 + math.exp(-z))
    if z < 0.0:
      gate = math.exp(z) / (1.0 + math.exp(z))
    result[j] = gate
  return result
