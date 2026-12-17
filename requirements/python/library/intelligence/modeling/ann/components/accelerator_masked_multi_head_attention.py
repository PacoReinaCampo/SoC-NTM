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


def accelerator_masked_multi_head_attention(keys, queries, values, mask):
  """Scaled dot-product attention per head with additive mask.
  keys[h, p, n], queries[h, m, n], values[h, p, d], mask[m, p] -> result[h, m, d]."""
  keys = np.asarray(keys, dtype=float)
  if keys.ndim != 3 or not keys.size:
    raise ValueError("Invalid rank or empty keys")
  h = keys.shape[0]
  p = keys.shape[1]
  n = keys.shape[2]
  queries = np.asarray(queries, dtype=float)
  if queries.ndim != 3 or not queries.size:
    raise ValueError("Invalid rank or empty queries")
  m = queries.shape[1]
  if queries.shape != (h, m, n):
    raise ValueError("Incompatible queries dimensions")
  values = np.asarray(values, dtype=float)
  if values.ndim != 3 or not values.size:
    raise ValueError("Invalid rank or empty values")
  d = values.shape[2]
  if values.shape != (h, p, d):
    raise ValueError("Incompatible values dimensions")
  mask = np.asarray(mask, dtype=float)
  if mask.ndim != 2 or not mask.size:
    raise ValueError("Invalid rank or empty mask")
  if mask.shape != (m, p):
    raise ValueError("Incompatible mask dimensions")
  scores = np.zeros((p,))
  result = np.zeros((h, m, d))
  for z in range(h):
    for i in range(m):
      for j in range(p):
        dot = 0.0
        for k in range(n):
          dot += queries[z, i, k] * keys[z, j, k]
        scores[j] = dot / math.sqrt(float(n)) + mask[i, j]
      peak = scores[0]
      for j in range(p):
        if scores[j] > peak:
          peak = scores[j]
      total = 0.0
      for j in range(p):
        scores[j] = math.exp(scores[j] - peak)
        total += scores[j]
      for k in range(d):
        weighted = 0.0
        for j in range(p):
          weighted += scores[j] * values[z, j, k]
        result[z, i, k] = weighted / total
  return result

# PU-NTM frame in row-major order. Dimensions follow SIZE_L, X, R, W, M, S as applicable.
# weights[length,heads,depth], keys[heads,length,width], values[heads,length,depth],
# queries[heads,width], mask[length] -> result[length].
def accelerator_masked_multi_head_attention_frame(length, heads, width, depth, weights, keys,
    values, queries, mask):
  weights = np.asarray(weights, dtype=float).reshape(-1)
  keys = np.asarray(keys, dtype=float).reshape(-1)
  values = np.asarray(values, dtype=float).reshape(-1)
  queries = np.asarray(queries, dtype=float).reshape(-1)
  mask = np.asarray(mask, dtype=float).reshape(-1)
  if (length <= 0 or not isinstance(length, (int, np.integer)) or heads <= 0 or
      not isinstance(heads, (int, np.integer)) or width <= 0 or
      not isinstance(width, (int, np.integer)) or depth <= 0 or
      not isinstance(depth, (int, np.integer)) or weights.size != length * heads * depth or
      keys.size != heads * length * width or values.size != heads * length * depth or
      queries.size != heads * width or mask.size != length):
    raise ValueError("Invalid frame dimensions")
  scores = np.zeros(length)
  attended = np.zeros(heads * depth)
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
      if mask[j] != 0.0:
        if active == 0.0 or scores[j] > peak:
          peak = scores[j]
        active = 1.0
    total = 0.0
    for j in range(length):
      if mask[j] == 0.0:
        scores[j] = 0.0
      if mask[j] != 0.0:
        scores[j] = math.exp(scores[j] - peak)
      total = total + scores[j]
    if total > 0.0:
      for j in range(length):
        scores[j] = scores[j] / total
    for k in range(depth):
      weighted = 0.0
      for j in range(length):
        weighted = weighted + scores[j] * values[(i * length + j) * depth + k]
      attended[i * depth + k] = weighted
  for j in range(length):
    z = 0.0
    for k in range(heads * depth):
      z = z + weights[j * heads * depth + k] * attended[k]
    result[j] = z
  return result
