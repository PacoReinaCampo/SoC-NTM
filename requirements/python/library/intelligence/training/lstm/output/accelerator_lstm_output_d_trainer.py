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


def accelerator_lstm_output_d_trainer(memory, upstream, cell, outputs):
  """Accumulate output gradients for memory weights.
  memory[t, h, n], upstream[t, m], cell[t, m], outputs[t, m] -> result[m, h, n]."""
  memory = np.asarray(memory, dtype=float)
  if memory.ndim != 3 or not memory.size:
    raise ValueError("Invalid rank or empty memory")
  t = memory.shape[0]
  h = memory.shape[1]
  n = memory.shape[2]
  upstream = np.asarray(upstream, dtype=float)
  if upstream.ndim != 2 or not upstream.size:
    raise ValueError("Invalid rank or empty upstream")
  m = upstream.shape[1]
  if upstream.shape != (t, m):
    raise ValueError("Incompatible upstream dimensions")
  cell = np.asarray(cell, dtype=float)
  if cell.ndim != 2 or not cell.size:
    raise ValueError("Invalid rank or empty cell")
  if cell.shape != (t, m):
    raise ValueError("Incompatible cell dimensions")
  outputs = np.asarray(outputs, dtype=float)
  if outputs.ndim != 2 or not outputs.size:
    raise ValueError("Invalid rank or empty outputs")
  if outputs.shape != (t, m):
    raise ValueError("Incompatible outputs dimensions")
  result = np.zeros((m, h, n))
  for i in range(m):
    for j in range(h):
      for k in range(n):
        total = 0.0
        for z in range(t):
          delta = upstream[z, i] * math.tanh(cell[z, i]) * outputs[z, i] * (1.0 - outputs[z, i])
          total += delta * memory[z, j, k]
        result[i, j, k] = total
  return result
