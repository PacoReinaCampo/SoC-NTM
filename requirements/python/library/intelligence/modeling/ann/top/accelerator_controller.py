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


def accelerator_controller(data, context, first, bias1, second, bias2, projection):
  """Cross attention with residual feed-forward block and output projection.
  data[m, n], context[p, n], first[n, h], bias1[h], second[h, n], bias2[n], projection[n, d] -> result[m, d]."""
  data = np.asarray(data, dtype=float)
  if data.ndim != 2 or not data.size:
    raise ValueError("Invalid rank or empty data")
  m = data.shape[0]
  n = data.shape[1]
  context = np.asarray(context, dtype=float)
  if context.ndim != 2 or not context.size:
    raise ValueError("Invalid rank or empty context")
  p = context.shape[0]
  if context.shape != (p, n):
    raise ValueError("Incompatible context dimensions")
  first = np.asarray(first, dtype=float)
  if first.ndim != 2 or not first.size:
    raise ValueError("Invalid rank or empty first")
  h = first.shape[1]
  if first.shape != (n, h):
    raise ValueError("Incompatible first dimensions")
  bias1 = np.asarray(bias1, dtype=float)
  if bias1.ndim == 2 and 1 in bias1.shape:
    bias1 = bias1.reshape(-1)
  if bias1.ndim != 1 or not bias1.size:
    raise ValueError("Invalid rank or empty bias1")
  if bias1.shape != (h,):
    raise ValueError("Incompatible bias1 dimensions")
  second = np.asarray(second, dtype=float)
  if second.ndim != 2 or not second.size:
    raise ValueError("Invalid rank or empty second")
  if second.shape != (h, n):
    raise ValueError("Incompatible second dimensions")
  bias2 = np.asarray(bias2, dtype=float)
  if bias2.ndim == 2 and 1 in bias2.shape:
    bias2 = bias2.reshape(-1)
  if bias2.ndim != 1 or not bias2.size:
    raise ValueError("Invalid rank or empty bias2")
  if bias2.shape != (n,):
    raise ValueError("Incompatible bias2 dimensions")
  projection = np.asarray(projection, dtype=float)
  if projection.ndim != 2 or not projection.size:
    raise ValueError("Invalid rank or empty projection")
  d = projection.shape[1]
  if projection.shape != (n, d):
    raise ValueError("Incompatible projection dimensions")
  scores = np.zeros((p,))
  attended = np.zeros((m, n))
  hidden = np.zeros((h,))
  layer = np.zeros((m, n))
  result = np.zeros((m, d))
  for i in range(m):
    for j in range(p):
      dot = 0.0
      for k in range(n):
        dot += data[i, k] * context[j, k]
      scores[j] = dot / math.sqrt(float(n))
    peak = scores[0]
    for j in range(p):
      if scores[j] > peak:
        peak = scores[j]
    total = 0.0
    for j in range(p):
      scores[j] = math.exp(scores[j] - peak)
      total += scores[j]
    for k in range(n):
      weighted = 0.0
      for j in range(p):
        weighted += scores[j] * context[j, k]
      attended[i, k] = data[i, k] + weighted / total
  for i in range(m):
    for j in range(h):
      hidden[j] = bias1[j]
      for k in range(n):
        hidden[j] += attended[i, k] * first[k, j]
      if hidden[j] < 0.0:
        hidden[j] = 0.0
    for j in range(n):
      layer[i, j] = attended[i, j] + bias2[j]
      for k in range(h):
        layer[i, j] += hidden[k] * second[k, j]
  for i in range(m):
    for j in range(d):
      for k in range(n):
        result[i, j] += layer[i, k] * projection[k, j]
  return result

# PU-NTM frame in row-major order. Dimensions follow SIZE_L, X, R, W, M, S as applicable.
# weights[length,inputs], keys[heads,length,width], values[heads,length,depth],
# recurrent[length,length], projection[length,channels], bias[length], data[inputs],
# queries[heads,width], rho[heads,depth], xi[channels], hidden[length] -> result[length].
def accelerator_controller_frame(length, inputs, heads, width, depth, channels, weights, keys,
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
      not isinstance(channels, (int, np.integer)) or weights.size != length * inputs or
      keys.size != heads * length * width or values.size != heads * length * depth or
      recurrent.size != length * length or projection.size != length * channels or
      bias.size != length or data.size != inputs or queries.size != heads * width or
      rho.size != heads * depth or xi.size != channels or hidden.size != length):
    raise ValueError("Invalid frame dimensions")
  scores = np.zeros(length)
  result = np.zeros(length)
  # Normalize each head over positions. Excluded positions keep zero weight.
  for i in range(heads):
    peak = 0.0
    active = 0.0
    for j in range(length):
      score = 0.0
      for k in range(width):
        score = score + keys[(i * length + j) * width + k] * queries[i * width + k]
      scores[j] = score / math.sqrt(float(width))
      if active == 0.0 or scores[j] > peak:
        peak = scores[j]
      active = 1.0
    total = 0.0
    for j in range(length):
      scores[j] = math.exp(scores[j] - peak)
      total = total + scores[j]
    if total > 0.0:
      for j in range(length):
        scores[j] = scores[j] / total
    for j in range(length):
      for k in range(depth):
        result[j] = result[j] + scores[j] * (values[(i * length + j) * depth + k] * rho[i * depth + k])
  for j in range(length):
    z = bias[j]
    for k in range(inputs):
      z = z + weights[j * inputs + k] * data[k]
    for k in range(length):
      z = z + recurrent[j * length + k] * hidden[k]
    for k in range(channels):
      z = z + projection[j * channels + k] * xi[k]
    z = z + result[j]
    gate = 0.0
    if z >= 0.0:
      gate = 1.0 / (1.0 + math.exp(-z))
    if z < 0.0:
      gate = math.exp(z) / (1.0 + math.exp(z))
    result[j] = gate
  return result
