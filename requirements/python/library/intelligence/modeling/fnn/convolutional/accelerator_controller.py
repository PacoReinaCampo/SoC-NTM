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


def accelerator_controller(weights, recurrent, bias, hidden, data):
  """Convolutional recurrent affine layer with logistic activation.
  weights[m, n], recurrent[m, m], bias[m], hidden[m], data[n] -> result[m]."""
  weights = np.asarray(weights, dtype=float)
  if weights.ndim != 2 or not weights.size:
    raise ValueError("Invalid rank or empty weights")
  m = weights.shape[0]
  n = weights.shape[1]
  recurrent = np.asarray(recurrent, dtype=float)
  if recurrent.ndim != 2 or not recurrent.size:
    raise ValueError("Invalid rank or empty recurrent")
  if recurrent.shape != (m, m):
    raise ValueError("Incompatible recurrent dimensions")
  bias = np.asarray(bias, dtype=float)
  if bias.ndim == 2 and 1 in bias.shape:
    bias = bias.reshape(-1)
  if bias.ndim != 1 or not bias.size:
    raise ValueError("Invalid rank or empty bias")
  if bias.shape != (m,):
    raise ValueError("Incompatible bias dimensions")
  hidden = np.asarray(hidden, dtype=float)
  if hidden.ndim == 2 and 1 in hidden.shape:
    hidden = hidden.reshape(-1)
  if hidden.ndim != 1 or not hidden.size:
    raise ValueError("Invalid rank or empty hidden")
  if hidden.shape != (m,):
    raise ValueError("Incompatible hidden dimensions")
  data = np.asarray(data, dtype=float)
  if data.ndim == 2 and 1 in data.shape:
    data = data.reshape(-1)
  if data.ndim != 1 or not data.size:
    raise ValueError("Invalid rank or empty data")
  if data.shape != (n,):
    raise ValueError("Incompatible data dimensions")
  result = np.zeros((m,))
  for i in range(m):
    value = bias[i]
    for j in range(n):
      value += weights[i, j] * data[(i + n - j) % n]
    for j in range(m):
      value += recurrent[i, j] * hidden[(i + m - j) % m]
    result[i] = 0.5 + 0.5 * math.tanh(value * 0.5)
  return result
