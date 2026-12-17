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


def accelerator_lstm_activation_trainer(features, upstream, inputs, candidate):
  """Accumulate activation gradients for joint weights using concatenated features and a bias column.
  features[t, n], upstream[t, m], inputs[t, m], candidate[t, m] -> result[m, n]."""
  features = np.asarray(features, dtype=float)
  if features.ndim != 2 or not features.size:
    raise ValueError("Invalid rank or empty features")
  t = features.shape[0]
  n = features.shape[1]
  upstream = np.asarray(upstream, dtype=float)
  if upstream.ndim != 2 or not upstream.size:
    raise ValueError("Invalid rank or empty upstream")
  m = upstream.shape[1]
  if upstream.shape != (t, m):
    raise ValueError("Incompatible upstream dimensions")
  inputs = np.asarray(inputs, dtype=float)
  if inputs.ndim != 2 or not inputs.size:
    raise ValueError("Invalid rank or empty inputs")
  if inputs.shape != (t, m):
    raise ValueError("Incompatible inputs dimensions")
  candidate = np.asarray(candidate, dtype=float)
  if candidate.ndim != 2 or not candidate.size:
    raise ValueError("Invalid rank or empty candidate")
  if candidate.shape != (t, m):
    raise ValueError("Incompatible candidate dimensions")
  result = np.zeros((m, n))
  for i in range(m):
    for j in range(n):
      total = 0.0
      for z in range(t):
        delta = upstream[z, i] * inputs[z, i] * (1.0 - candidate[z, i] * candidate[z, i])
        total += delta * features[z, j]
      result[i, j] = total
  return result
