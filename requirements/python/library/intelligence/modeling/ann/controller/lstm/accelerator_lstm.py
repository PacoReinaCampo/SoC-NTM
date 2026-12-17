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


def accelerator_lstm(weights, recurrent, bias, previous, hidden, data):
  """Standard LSTM step with candidate, input, forget and output rows.
  weights[4, m, n], recurrent[4, m, m], bias[4, m], previous[m], hidden[m], data[n] -> result[m]."""
  weights = np.asarray(weights, dtype=float)
  if weights.ndim != 3 or not weights.size:
    raise ValueError("Invalid rank or empty weights")
  m = weights.shape[1]
  n = weights.shape[2]
  if weights.shape != (4, m, n):
    raise ValueError("Incompatible weights dimensions")
  recurrent = np.asarray(recurrent, dtype=float)
  if recurrent.ndim != 3 or not recurrent.size:
    raise ValueError("Invalid rank or empty recurrent")
  if recurrent.shape != (4, m, m):
    raise ValueError("Incompatible recurrent dimensions")
  bias = np.asarray(bias, dtype=float)
  if bias.ndim != 2 or not bias.size:
    raise ValueError("Invalid rank or empty bias")
  if bias.shape != (4, m):
    raise ValueError("Incompatible bias dimensions")
  previous = np.asarray(previous, dtype=float)
  if previous.ndim == 2 and 1 in previous.shape:
    previous = previous.reshape(-1)
  if previous.ndim != 1 or not previous.size:
    raise ValueError("Invalid rank or empty previous")
  if previous.shape != (m,):
    raise ValueError("Incompatible previous dimensions")
  hidden = np.asarray(hidden, dtype=float)
  if hidden.ndim == 2 and 1 in hidden.shape:
    hidden = hidden.reshape(-1)
  if hidden.ndim != 1 or not hidden.size:
    raise ValueError("Invalid rank or empty hidden")
  if hidden.shape != (m,):
    raise ValueError("Incompatible hidden dimensions")
  data = np.asarray(data, dtype=float)
  if data.ndim == 2 and 1 in data.shape:
    data = data.reshape(-1)
  if data.ndim != 1 or not data.size:
    raise ValueError("Invalid rank or empty data")
  if data.shape != (n,):
    raise ValueError("Incompatible data dimensions")
  gates = np.zeros((4,))
  result = np.zeros((m,))
  for i in range(m):
    for z in range(4):
      value = bias[z, i]
      for j in range(n):
        value += weights[z, i, j] * data[j]
      for j in range(m):
        value += recurrent[z, i, j] * hidden[j]
      if z == 0:
        gates[z] = math.tanh(value)
      else:
        gates[z] = 0.5 + 0.5 * math.tanh(value * 0.5)
    cell = gates[2] * previous[i] + gates[1] * gates[0]
    result[i] = gates[3] * math.tanh(cell)
  return result

# PU-NTM frame in row-major order. Dimensions follow SIZE_L, X, R, W, M, S as applicable.
# weights[length,inputs], keys[heads,length,width], values[heads,length,depth],
# recurrent[length,length], projection[length,channels], bias[length], data[inputs],
# queries[heads,width], rho[heads,depth], xi[channels], hidden[length], previous[length] ->
# result[2 * length].
# Mode 0 selects standard products and mode 1 selects causal convolution.
# Pass zero previous cells after reset or resize. The result contains H followed by the new cells.
def accelerator_lstm_frame(length, inputs, heads, width, depth, channels, mode, weights, keys,
    values, recurrent, projection, bias, data, queries, rho, xi, hidden, previous):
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
  previous = np.asarray(previous, dtype=float).reshape(-1)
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
      rho.size != heads * depth or xi.size != channels or hidden.size != length or
      previous.size != length):
    raise ValueError("Invalid frame dimensions")
  result = np.zeros(2 * length)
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
    result[length + j] = gate * previous[j] + gate * math.tanh(z)
    result[j] = gate * math.tanh(result[length + j])
  return result
