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


def accelerator_output_vector(projection, reads, direct, hidden):
  """Combine read vectors and direct controller output.
  projection[p, h, n], reads[h, n], direct[p, d], hidden[d] -> result[p]."""
  projection = np.asarray(projection, dtype=float)
  if projection.ndim != 3 or not projection.size:
    raise ValueError("Invalid rank or empty projection")
  p = projection.shape[0]
  h = projection.shape[1]
  n = projection.shape[2]
  reads = np.asarray(reads, dtype=float)
  if reads.ndim != 2 or not reads.size:
    raise ValueError("Invalid rank or empty reads")
  if reads.shape != (h, n):
    raise ValueError("Incompatible reads dimensions")
  direct = np.asarray(direct, dtype=float)
  if direct.ndim != 2 or not direct.size:
    raise ValueError("Invalid rank or empty direct")
  d = direct.shape[1]
  if direct.shape != (p, d):
    raise ValueError("Incompatible direct dimensions")
  hidden = np.asarray(hidden, dtype=float)
  if hidden.ndim == 2 and 1 in hidden.shape:
    hidden = hidden.reshape(-1)
  if hidden.ndim != 1 or not hidden.size:
    raise ValueError("Invalid rank or empty hidden")
  if hidden.shape != (d,):
    raise ValueError("Incompatible hidden dimensions")
  result = np.zeros((p,))
  for i in range(p):
    for j in range(h):
      for k in range(n):
        result[i] += projection[i, j, k] * reads[j, k]
    for j in range(d):
      result[i] += direct[i, j] * hidden[j]
  return result
