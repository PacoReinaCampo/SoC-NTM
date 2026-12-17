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
## Copyright (c) 2022-2023 by the author(s)                                      ##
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


def accelerator_tensor_inverse(data):
  """Gauss-Jordan inverse with partial pivoting.
  data[b, n, n] -> result[b, n, n]."""
  data = np.asarray(data, dtype=float)
  if data.ndim != 3 or not data.size:
    raise ValueError("Invalid rank or empty data")
  b = data.shape[0]
  n = data.shape[1]
  if data.shape != (b, n, n):
    raise ValueError("Incompatible data dimensions")
  work = np.zeros((n, n))
  result = np.zeros((b, n, n))
  for z in range(b):
    for i in range(n):
      for j in range(n):
        work[i, j] = data[z, i, j]
      result[z, i, i] = 1.0
    for i in range(n):
      pivot = i
      for j in range(i + 1, n):
        if abs(work[j, i]) > abs(work[pivot, i]):
          pivot = j
      divisor = work[pivot, i]
      if not (divisor != 0.0):
        raise ValueError("Required condition: divisor != 0.0")
      for k in range(n):
        swap = work[i, k]
        work[i, k] = work[pivot, k]
        work[pivot, k] = swap
        swap = result[z, i, k]
        result[z, i, k] = result[z, pivot, k]
        result[z, pivot, k] = swap
        work[i, k] /= divisor
        result[z, i, k] /= divisor
      for j in range(n):
        if j != i:
          factor = work[j, i]
          for k in range(n):
            work[j, k] -= factor * work[i, k]
            result[z, j, k] -= factor * result[z, i, k]
  return result
