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


def accelerator_trained_top(keys, memory, projection, direct, hidden, bias):
  """Read external memory and project controller output with learned bias.
  keys[h, n], memory[m, n], projection[p, h, n], direct[p, d], hidden[d], bias[p] -> result[p]."""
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
  bias = np.asarray(bias, dtype=float)
  if bias.ndim == 2 and 1 in bias.shape:
    bias = bias.reshape(-1)
  if bias.ndim != 1 or not bias.size:
    raise ValueError("Invalid rank or empty bias")
  if bias.shape != (p,):
    raise ValueError("Incompatible bias dimensions")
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
  for i in range(p):
    result[i] += bias[i]
  return result
