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


def accelerator_usage_vector(usage, weights, retention):
  """Update usage after writes and frees.
  usage[m], weights[m], retention[m] -> result[m]."""
  usage = np.asarray(usage, dtype=float)
  if usage.ndim == 2 and 1 in usage.shape:
    usage = usage.reshape(-1)
  if usage.ndim != 1 or not usage.size:
    raise ValueError("Invalid rank or empty usage")
  m = usage.shape[0]
  weights = np.asarray(weights, dtype=float)
  if weights.ndim == 2 and 1 in weights.shape:
    weights = weights.reshape(-1)
  if weights.ndim != 1 or not weights.size:
    raise ValueError("Invalid rank or empty weights")
  if weights.shape != (m,):
    raise ValueError("Incompatible weights dimensions")
  retention = np.asarray(retention, dtype=float)
  if retention.ndim == 2 and 1 in retention.shape:
    retention = retention.reshape(-1)
  if retention.ndim != 1 or not retention.size:
    raise ValueError("Invalid rank or empty retention")
  if retention.shape != (m,):
    raise ValueError("Incompatible retention dimensions")
  result = np.zeros((m,))
  for i in range(m):
    result[i] = (usage[i] + weights[i] - usage[i] * weights[i]) * retention[i]
  return result
