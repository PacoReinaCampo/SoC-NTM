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


def accelerator_addressing(keys, strength, memory, usage, allocation_gate, write_gate):
  """Combine content addressing with usage-based write allocation.
  keys[n], strength, memory[m, n], usage[m], allocation_gate, write_gate -> result[m]."""
  keys = np.asarray(keys, dtype=float)
  if keys.ndim == 2 and 1 in keys.shape:
    keys = keys.reshape(-1)
  if keys.ndim != 1 or not keys.size:
    raise ValueError("Invalid rank or empty keys")
  n = keys.shape[0]
  strength = float(strength)
  memory = np.asarray(memory, dtype=float)
  if memory.ndim != 2 or not memory.size:
    raise ValueError("Invalid rank or empty memory")
  m = memory.shape[0]
  if memory.shape != (m, n):
    raise ValueError("Incompatible memory dimensions")
  usage = np.asarray(usage, dtype=float)
  if usage.ndim == 2 and 1 in usage.shape:
    usage = usage.reshape(-1)
  if usage.ndim != 1 or not usage.size:
    raise ValueError("Invalid rank or empty usage")
  if usage.shape != (m,):
    raise ValueError("Incompatible usage dimensions")
  allocation_gate = float(allocation_gate)
  write_gate = float(write_gate)
  scores = np.zeros((m,))
  lookup = np.zeros((m,))
  order = np.zeros((m,), dtype=int)
  result = np.zeros((m,))
  for i in range(m):
    dot = 0.0
    aa = 0.0
    bb = 0.0
    for j in range(n):
      dot += keys[j] * memory[i, j]
      aa += keys[j] * keys[j]
      bb += memory[i, j] * memory[i, j]
    scores[i] = strength * dot / (math.sqrt(aa * bb) + 1.0e-8)
  peak = scores[0]
  for i in range(m):
    if scores[i] > peak:
      peak = scores[i]
  total = 0.0
  for i in range(m):
    scores[i] = math.exp(scores[i] - peak)
    total += scores[i]
  for i in range(m):
    lookup[i] = scores[i] / total
  for i in range(m):
    position = 0
    for j in range(m):
      if usage[j] < usage[i] or (usage[j] == usage[i] and j < i):
        position += 1
    order[position] = i
  prefix = 1.0
  for i in range(m):
    slot = order[i]
    result[slot] = (1.0 - usage[slot]) * prefix
    prefix *= usage[slot]
  for i in range(m):
    result[i] = write_gate * (allocation_gate * result[i] + (1.0 - allocation_gate) * lookup[i])
  return result
