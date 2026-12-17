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


def accelerator_tensor_differentiation(data, step0, step1, step2, axis):
  """Backward difference with zero initial sample.
  data[b, m, n], step0, step1, step2, axis -> result[b, m, n]."""
  data = np.asarray(data, dtype=float)
  if data.ndim != 3 or not data.size:
    raise ValueError("Invalid rank or empty data")
  b = data.shape[0]
  m = data.shape[1]
  n = data.shape[2]
  step0 = float(step0)
  step1 = float(step1)
  step2 = float(step2)
  if not isinstance(axis, (int, np.integer)) or axis < 0:
    raise ValueError("Invalid axis")
  result = np.zeros((b, m, n))
  if not (axis < 3):
    raise ValueError("Required condition: axis < 3")
  for i in range(b):
    for j in range(m):
      for k in range(n):
        if axis == 0:
          if not (step0 != 0.0):
            raise ValueError("Required condition: step0 != 0.0")
          if i > 0:
            result[i, j, k] = (data[i, j, k] - data[i - 1, j, k]) / step0
        if axis == 1:
          if not (step1 != 0.0):
            raise ValueError("Required condition: step1 != 0.0")
          if j > 0:
            result[i, j, k] = (data[i, j, k] - data[i, j - 1, k]) / step1
        if axis == 2:
          if not (step2 != 0.0):
            raise ValueError("Required condition: step2 != 0.0")
          if k > 0:
            result[i, j, k] = (data[i, j, k] - data[i, j, k - 1]) / step2
  return result
