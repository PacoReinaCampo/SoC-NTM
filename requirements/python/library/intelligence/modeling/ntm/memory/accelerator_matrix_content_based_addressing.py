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


def accelerator_matrix_content_based_addressing(keys, strength, memory):
  """Stream the normalized exponential of strength-scaled cosine scores.
  keys[h,n], strength[h], memory[m,n] -> result[h,m]."""
  keys = np.asarray(keys, dtype=float)
  if keys.ndim != 2 or not keys.size:
    raise ValueError("Invalid rank or empty keys")
  h = keys.shape[0]
  n = keys.shape[1]
  strength = np.asarray(strength, dtype=float)
  if strength.ndim == 2 and 1 in strength.shape:
    strength = strength.reshape(-1)
  if strength.ndim != 1 or not strength.size:
    raise ValueError("Invalid rank or empty strength")
  if strength.shape != (h,):
    raise ValueError("Incompatible strength dimensions")
  memory = np.asarray(memory, dtype=float)
  if memory.ndim != 2 or not memory.size:
    raise ValueError("Invalid rank or empty memory")
  m = memory.shape[0]
  if memory.shape != (m, n):
    raise ValueError("Incompatible memory dimensions")
  scores = np.zeros((m,))
  result = np.zeros((h, m))
  peak = 0.0
  total = 0.0
  for z in range(h):
    for i in range(m):
      dot = 0.0
      aa = 0.0
      bb = 0.0
      for j in range(n):
        dot += keys[z,j] * memory[i,j]
        aa += keys[z,j] * keys[z,j]
        bb += memory[i,j] * memory[i,j]
      scores[i] = 0.0
      if aa > 0.0 and bb > 0.0:
        scores[i] = strength[z] * (dot / (math.sqrt(aa) * math.sqrt(bb)))
    for i in range(m):
      if total == 0.0:
        peak = scores[i]
      if scores[i] > peak:
        total *= math.exp(peak - scores[i])
        peak = scores[i]
      scores[i] = math.exp(scores[i] - peak)
      total += scores[i]
      result[z,i] = scores[i] / total
  return result
