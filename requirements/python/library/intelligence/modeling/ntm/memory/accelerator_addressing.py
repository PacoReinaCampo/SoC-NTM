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


def accelerator_addressing(keys, strength, gate, shift, gamma, memory, previous):
  """Interpolate, apply the causal shift and normalize each head.
  keys[n], strength, gate, shift[m], gamma, memory[m,n], previous[m] -> result[m]."""
  keys = np.asarray(keys, dtype=float)
  if keys.ndim == 2 and 1 in keys.shape:
    keys = keys.reshape(-1)
  if keys.ndim != 1 or not keys.size:
    raise ValueError("Invalid rank or empty keys")
  n = keys.shape[0]
  strength = float(strength)
  gate = float(gate)
  shift = np.asarray(shift, dtype=float)
  if shift.ndim == 2 and 1 in shift.shape:
    shift = shift.reshape(-1)
  if shift.ndim != 1 or not shift.size:
    raise ValueError("Invalid rank or empty shift")
  m = shift.shape[0]
  gamma = float(gamma)
  memory = np.asarray(memory, dtype=float)
  if memory.ndim != 2 or not memory.size:
    raise ValueError("Invalid rank or empty memory")
  if memory.shape != (m, n):
    raise ValueError("Incompatible memory dimensions")
  previous = np.asarray(previous, dtype=float)
  if previous.ndim == 2 and 1 in previous.shape:
    previous = previous.reshape(-1)
  if previous.ndim != 1 or not previous.size:
    raise ValueError("Invalid rank or empty previous")
  if previous.shape != (m,):
    raise ValueError("Incompatible previous dimensions")
  scores = np.zeros((m,))
  lookup = np.zeros((m,))
  result = np.zeros((m,))
  peak = 0.0
  total = 0.0
  for i in range(m):
    dot = 0.0
    aa = 0.0
    bb = 0.0
    for j in range(n):
      dot += keys[j] * memory[i,j]
      aa += keys[j] * keys[j]
      bb += memory[i,j] * memory[i,j]
    scores[i] = 0.0
    if aa > 0.0 and bb > 0.0:
      scores[i] = strength * (dot / (math.sqrt(aa) * math.sqrt(bb)))
  for i in range(m):
    if total == 0.0:
      peak = scores[i]
    if scores[i] > peak:
      total *= math.exp(peak - scores[i])
      peak = scores[i]
    scores[i] = math.exp(scores[i] - peak)
    total += scores[i]
    lookup[i] = gate * scores[i] / total + (1.0 - gate) * previous[i]
  if not (gamma >= 0.0):
    raise ValueError("Required condition: gamma >= 0.0")
  total = 0.0
  for i in range(m):
    shifted = 0.0
    for j in range(i+1):
      shifted += lookup[j] * shift[i-j]
    if gamma == 0.0:
      result[i] = 1.0
    else:
      if not (shifted >= 0.0):
        raise ValueError("Required condition: shifted >= 0.0")
      if shifted > 0.0:
        result[i] = math.exp(gamma * math.log(shifted))
    total += result[i]
  if total > 0.0:
    for i in range(m):
      result[i] /= total
  return result

# PU-NTM frame. Use flat row-major arrays and extents from 1 to 4.
# Pass N, W, R sizes. Each head has its own shift and previous weights.
# Use nonnegative gates, weights, shifts and exponents. Gamma zero resets a head.
# keys[heads * width], strength[heads], gate[heads], shift[heads * slots], gamma[heads],
# memory[slots * width], previous[heads * slots] -> result[heads * slots].
def accelerator_addressing_frame(slots, width, heads, keys, strength, gate, shift, gamma, memory,
    previous):
  keys = np.asarray(keys, dtype=float).reshape(-1)
  strength = np.asarray(strength, dtype=float).reshape(-1)
  gate = np.asarray(gate, dtype=float).reshape(-1)
  shift = np.asarray(shift, dtype=float).reshape(-1)
  gamma = np.asarray(gamma, dtype=float).reshape(-1)
  memory = np.asarray(memory, dtype=float).reshape(-1)
  previous = np.asarray(previous, dtype=float).reshape(-1)
  if (slots > 4 or slots <= 0 or not isinstance(slots, (int, np.integer)) or width > 4 or width <= 0 or
      not isinstance(width, (int, np.integer)) or heads > 4 or heads <= 0 or
      not isinstance(heads, (int, np.integer)) or keys.size != heads * width or
      strength.size != heads or gate.size != heads or shift.size != heads * slots or
      gamma.size != heads or memory.size != slots * width or previous.size != heads * slots):
    raise ValueError("Invalid frame dimensions")
  scores = np.zeros(slots)
  mixed = np.zeros(slots)
  result = np.zeros(heads * slots)
  # Carry the prefix denominator across heads as in function_matrix_softmax.
  peak = 0.0
  total = 0.0
  for i in range(heads):
    for j in range(slots):
      dot = 0.0
      key_norm = 0.0
      row_norm = 0.0
      for k in range(width):
        key_value = keys[i * width + k]
        cell_value = memory[j * width + k]
        dot = dot + key_value * cell_value
        key_norm = key_norm + key_value * key_value
        row_norm = row_norm + cell_value * cell_value
      scores[j] = 0.0
      if key_norm > 0.0 and row_norm > 0.0:
        scores[j] = strength[i] * (dot / (math.sqrt(key_norm) * math.sqrt(row_norm)))
    for j in range(slots):
      if total == 0.0:
        peak = scores[j]
      if scores[j] > peak:
        total = total * math.exp(peak - scores[j])
        peak = scores[j]
      scores[j] = math.exp(scores[j] - peak)
      total = total + scores[j]
      mixed[j] = gate[i] * (scores[j] / total) + (1.0 - gate[i]) * previous[i * slots + j]
    # The HDL convolution truncates each sum at the current memory location.
    weight_sum = 0.0
    for j in range(slots):
      shifted = 0.0
      for t in range(j + 1):
        shifted = shifted + mixed[t] * shift[i * slots + j - t]
      result[i * slots + j] = 0.0
      if gamma[i] == 0.0:
        result[i * slots + j] = 1.0
      if gamma[i] > 0.0 and shifted > 0.0:
        result[i * slots + j] = math.exp(gamma[i] * math.log(shifted))
      weight_sum = weight_sum + result[i * slots + j]
    if weight_sum > 0.0:
      for j in range(slots):
        result[i * slots + j] = result[i * slots + j] / weight_sum
  return result
