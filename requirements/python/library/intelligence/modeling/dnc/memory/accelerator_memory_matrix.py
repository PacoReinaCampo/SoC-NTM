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

import numpy as np


def accelerator_memory_matrix(memory, weights, value, erase):
  """Erase and add a single write head.
  memory[m, n], weights[m], value[n], erase[n] -> result[m, n]."""
  memory = np.asarray(memory, dtype=float)
  if memory.ndim != 2 or not memory.size:
    raise ValueError("Invalid rank or empty memory")
  m = memory.shape[0]
  n = memory.shape[1]
  weights = np.asarray(weights, dtype=float)
  if weights.ndim == 2 and 1 in weights.shape:
    weights = weights.reshape(-1)
  if weights.ndim != 1 or not weights.size:
    raise ValueError("Invalid rank or empty weights")
  if weights.shape != (m,):
    raise ValueError("Incompatible weights dimensions")
  value = np.asarray(value, dtype=float)
  if value.ndim == 2 and 1 in value.shape:
    value = value.reshape(-1)
  if value.ndim != 1 or not value.size:
    raise ValueError("Invalid rank or empty value")
  if value.shape != (n,):
    raise ValueError("Incompatible value dimensions")
  erase = np.asarray(erase, dtype=float)
  if erase.ndim == 2 and 1 in erase.shape:
    erase = erase.reshape(-1)
  if erase.ndim != 1 or not erase.size:
    raise ValueError("Invalid rank or empty erase")
  if erase.shape != (n,):
    raise ValueError("Incompatible erase dimensions")
  result = np.zeros((m, n))
  for i in range(m):
    for j in range(n):
      result[i, j] = memory[i, j] * (1.0 - weights[i] * erase[j]) + weights[i] * value[j]
  return result
