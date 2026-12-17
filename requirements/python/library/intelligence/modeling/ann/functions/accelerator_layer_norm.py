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


def accelerator_layer_norm(data, gain, bias):
  """Normalize each token and apply learned scale and bias.
  data[m, n], gain[n], bias[n] -> result[m, n]."""
  data = np.asarray(data, dtype=float)
  if data.ndim != 2 or not data.size:
    raise ValueError("Invalid rank or empty data")
  m = data.shape[0]
  n = data.shape[1]
  gain = np.asarray(gain, dtype=float)
  if gain.ndim == 2 and 1 in gain.shape:
    gain = gain.reshape(-1)
  if gain.ndim != 1 or not gain.size:
    raise ValueError("Invalid rank or empty gain")
  if gain.shape != (n,):
    raise ValueError("Incompatible gain dimensions")
  bias = np.asarray(bias, dtype=float)
  if bias.ndim == 2 and 1 in bias.shape:
    bias = bias.reshape(-1)
  if bias.ndim != 1 or not bias.size:
    raise ValueError("Invalid rank or empty bias")
  if bias.shape != (n,):
    raise ValueError("Incompatible bias dimensions")
  result = np.zeros((m, n))
  for i in range(m):
    total = 0.0
    for j in range(n):
      total += data[i, j]
    mean = total / float(n)
    variance = 0.0
    for j in range(n):
      diff = data[i, j] - mean
      variance += diff * diff
    scale = math.sqrt(variance / float(n) + 1.0e-5)
    for j in range(n):
      result[i, j] = (data[i, j] - mean) / scale * gain[j] + bias[j]
  return result

# PU-NTM frame in row-major order. Dimensions follow SIZE_L, X, R, W, M, S as applicable.
# bias[length], xi[length], hidden[length] -> result[length].
def accelerator_layer_norm_frame(length, bias, xi, hidden):
  bias = np.asarray(bias, dtype=float).reshape(-1)
  xi = np.asarray(xi, dtype=float).reshape(-1)
  hidden = np.asarray(hidden, dtype=float).reshape(-1)
  if (length <= 0 or not isinstance(length, (int, np.integer)) or bias.size != length or
      xi.size != length or hidden.size != length):
    raise ValueError("Invalid frame dimensions")
  result = np.zeros(length)
  mean = 0.0
  for j in range(length):
    mean = mean + hidden[j]
  mean = mean / float(length)
  variance = 0.0
  for j in range(length):
    diff = hidden[j] - mean
    variance = variance + diff * diff
  scale = 1.0 / math.sqrt(variance / float(length) + 0.00001)
  for j in range(length):
    result[j] = (hidden[j] - mean) * scale * xi[j] + bias[j]
  return result
