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


def accelerator_top(keys, memory, projection, direct, hidden):
  """Read external memory and project controller output.
  keys[h, n], memory[m, n], projection[p, h, n], direct[p, d], hidden[d] -> result[p]."""
  keys = np.asarray(keys, dtype=float)
  if keys.ndim != 2 or not keys.size:
    raise ValueError("Invalid rank or empty keys")
  h = keys.shape[0]
  n = keys.shape[1]
  memory = np.asarray(memory, dtype=float)
  if memory.ndim != 2 or not memory.size:
    raise ValueError("Invalid rank or empty memory")
  m = memory.shape[0]
  if memory.shape != (m, n):
    raise ValueError("Incompatible memory dimensions")
  projection = np.asarray(projection, dtype=float)
  if projection.ndim != 3 or not projection.size:
    raise ValueError("Invalid rank or empty projection")
  p = projection.shape[0]
  if projection.shape != (p, h, n):
    raise ValueError("Incompatible projection dimensions")
  direct = np.asarray(direct, dtype=float)
  if direct.ndim != 2 or not direct.size:
    raise ValueError("Invalid rank or empty direct")
  d = direct.shape[1]
  if direct.shape != (p, d):
    raise ValueError("Incompatible direct dimensions")
  hidden = np.asarray(hidden, dtype=float)
  if hidden.ndim == 2 and 1 in hidden.shape:
    hidden = hidden.reshape(-1)
  if hidden.ndim != 1 or not hidden.size:
    raise ValueError("Invalid rank or empty hidden")
  if hidden.shape != (d,):
    raise ValueError("Incompatible hidden dimensions")
  reads = np.zeros((h, n))
  scores = np.zeros((m,))
  result = np.zeros((p,))
  for i in range(h):
    for j in range(m):
      dot = 0.0
      for k in range(n):
        dot += keys[i, k] * memory[j, k]
      scores[j] = dot / math.sqrt(float(n))
    peak = scores[0]
    for j in range(m):
      if scores[j] > peak:
        peak = scores[j]
    total = 0.0
    for j in range(m):
      scores[j] = math.exp(scores[j] - peak)
      total += scores[j]
    for j in range(m):
      for k in range(n):
        reads[i, k] += scores[j] / total * memory[j, k]
  for i in range(p):
    for j in range(h):
      for k in range(n):
        result[i] += projection[i, j, k] * reads[j, k]
    for j in range(d):
      result[i] += direct[i, j] * hidden[j]
  return result

# PU-NTM frame. Use flat row-major arrays and extents from 1 to 4.
# Pass X, Y, N, W, L, R sizes and the W, K, U, V, D, B, X, P, Q input streams.
# Return Y after the two updates of model_top. Each call starts from reset.
# weights[neurons * inputs], keys[heads * neurons * width], recurrent[neurons * neurons],
# projection[neurons * 2 * width], decoder[heads * neurons * (slots + width + 3)],
# bias[neurons], data[inputs], readout[heads * outputs * width], direct[outputs * neurons] ->
# result[outputs].
def accelerator_top_frame(inputs, outputs, slots, width, neurons, heads, weights, keys, recurrent,
    projection, decoder, bias, data, readout, direct):
  weights = np.asarray(weights, dtype=float).reshape(-1)
  keys = np.asarray(keys, dtype=float).reshape(-1)
  recurrent = np.asarray(recurrent, dtype=float).reshape(-1)
  projection = np.asarray(projection, dtype=float).reshape(-1)
  decoder = np.asarray(decoder, dtype=float).reshape(-1)
  bias = np.asarray(bias, dtype=float).reshape(-1)
  data = np.asarray(data, dtype=float).reshape(-1)
  readout = np.asarray(readout, dtype=float).reshape(-1)
  direct = np.asarray(direct, dtype=float).reshape(-1)
  if (inputs > 4 or inputs <= 0 or not isinstance(inputs, (int, np.integer)) or outputs > 4 or
      outputs <= 0 or not isinstance(outputs, (int, np.integer)) or slots > 4 or slots <= 0 or
      not isinstance(slots, (int, np.integer)) or width > 4 or width <= 0 or
      not isinstance(width, (int, np.integer)) or neurons > 4 or neurons <= 0 or
      not isinstance(neurons, (int, np.integer)) or heads > 4 or heads <= 0 or
      not isinstance(heads, (int, np.integer)) or weights.size != neurons * inputs or
      keys.size != heads * neurons * width or recurrent.size != neurons * neurons or
      projection.size != neurons * 2 * width or
      decoder.size != heads * neurons * (slots + width + 3) or bias.size != neurons or
      data.size != inputs or readout.size != heads * outputs * width or
      direct.size != outputs * neurons):
    raise ValueError("Invalid frame dimensions")
  hidden = np.zeros(neurons)
  following = np.zeros(neurons)
  xi = np.zeros(2 * width)
  rho = np.zeros(heads * (slots + width + 3))
  memory = np.zeros(slots * width)
  reads = np.zeros(heads * width)
  attention = np.zeros(heads * slots)
  result = np.zeros(outputs)
  # SIZE_T_IN = 3. Reset is followed by two controller steps on the same input.
  for l in range(neurons):
    hidden[l] = 0.0
  for j in range(slots * width):
    memory[j] = 0.0
  for j in range(heads * slots):
    attention[j] = 0.0
  for step in range(2):
    # XI packs the add vector followed by the erase vector. RHO is head-major.
    for s in range(2 * width):
      xi_sum = 0.0
      for l in range(neurons):
        xi_sum = xi_sum + projection[l * 2 * width + s] * hidden[l]
      xi[s] = xi_sum
    for i in range(heads):
      for t in range(slots + width + 3):
        rho_sum = 0.0
        for l in range(neurons):
          rho_sum = rho_sum + decoder[(i * neurons + l) * (slots + width + 3) + t] * hidden[l]
        rho[i * (slots + width + 3) + t] = rho_sum
    # All heads use the previous weights. Apply every erase term before adding.
    for j in range(slots):
      for k in range(width):
        mask = 1.0
        addition = 0.0
        for i in range(heads):
          mask = mask - attention[i * slots + j] * xi[width + k]
          addition = addition + attention[i * slots + j] * xi[k]
        memory[j * width + k] = memory[j * width + k] * mask + addition
    for i in range(heads):
      for k in range(width):
        read_sum = 0.0
        for j in range(slots):
          read_sum = read_sum + attention[i * slots + j] * memory[j * width + k]
        reads[i * width + k] = read_sum
    # Only the first address is consumed. At reset RHO is zero, so gamma is zero
    # and the normalized weights are uniform regardless of the initial memory.
    if step == 0:
      for j in range(heads * slots):
        attention[j] = 1.0 / float(slots)
    # Compute every row from the same previous hidden vector.
    for l in range(neurons):
      activation = bias[l]
      for x in range(inputs):
        activation = activation + weights[l * inputs + x] * data[x]
      for i in range(heads):
        for k in range(width):
          activation = activation + keys[(i * neurons + l) * width + k] * reads[i * width + k]
        for t in range(slots + width + 3):
          activation = activation + decoder[(i * neurons + l) * (slots + width + 3) + t] * rho[i * (slots + width + 3) + t]
      for s in range(2 * width):
        activation = activation + projection[l * 2 * width + s] * xi[s]
      for t in range(neurons):
        activation = activation + recurrent[l * neurons + t] * hidden[t]
      decay = math.exp(-abs(activation))
      following[l] = 1.0 / (1.0 + decay)
      if activation < 0.0:
        following[l] = decay / (1.0 + decay)
    for l in range(neurons):
      hidden[l] = following[l]
  # P has axes R,Y,W. Q has axes Y,L.
  for y in range(outputs):
    projected = 0.0
    for l in range(neurons):
      projected = projected + direct[y * neurons + l] * hidden[l]
    for i in range(heads):
      for k in range(width):
        projected = projected + readout[(i * outputs + y) * width + k] * reads[i * width + k]
    result[y] = projected
  return result
