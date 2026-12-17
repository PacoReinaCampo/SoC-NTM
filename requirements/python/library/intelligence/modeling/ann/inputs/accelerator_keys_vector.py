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


def accelerator_keys_vector(weights, data):
  """Project tokens into keys.
  weights[n, d], data[m, n] -> result[m, d]."""
  weights = np.asarray(weights, dtype=float)
  if weights.ndim != 2 or not weights.size:
    raise ValueError("Invalid rank or empty weights")
  n = weights.shape[0]
  d = weights.shape[1]
  data = np.asarray(data, dtype=float)
  if data.ndim != 2 or not data.size:
    raise ValueError("Invalid rank or empty data")
  m = data.shape[0]
  if data.shape != (m, n):
    raise ValueError("Incompatible data dimensions")
  result = np.zeros((m, d))
  for i in range(m):
    for j in range(d):
      for k in range(n):
        result[i, j] += data[i, k] * weights[k, j]
  return result

# PU-NTM frame in row-major order. Dimensions follow SIZE_L, X, R, W, M, S as applicable.
# weights[length,inputs], data[inputs] -> result[length].
def accelerator_keys_vector_frame(length, inputs, weights, data):
  weights = np.asarray(weights, dtype=float).reshape(-1)
  data = np.asarray(data, dtype=float).reshape(-1)
  if (length <= 0 or not isinstance(length, (int, np.integer)) or inputs <= 0 or
      not isinstance(inputs, (int, np.integer)) or weights.size != length * inputs or
      data.size != inputs):
    raise ValueError("Invalid frame dimensions")
  result = np.zeros(length)
  for j in range(length):
    z = 0.0
    for k in range(inputs):
      z = z + weights[j * inputs + k] * data[k]
    result[j] = z
  return result
