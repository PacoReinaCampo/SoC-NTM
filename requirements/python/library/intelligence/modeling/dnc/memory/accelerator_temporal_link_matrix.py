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


def accelerator_temporal_link_matrix(links, weights, previous):
  """Update directed write links and clear self-links.
  links[m, m], weights[m], previous[m] -> result[m, m]."""
  links = np.asarray(links, dtype=float)
  if links.ndim != 2 or not links.size:
    raise ValueError("Invalid rank or empty links")
  m = links.shape[0]
  if links.shape != (m, m):
    raise ValueError("Incompatible links dimensions")
  weights = np.asarray(weights, dtype=float)
  if weights.ndim == 2 and 1 in weights.shape:
    weights = weights.reshape(-1)
  if weights.ndim != 1 or not weights.size:
    raise ValueError("Invalid rank or empty weights")
  if weights.shape != (m,):
    raise ValueError("Incompatible weights dimensions")
  previous = np.asarray(previous, dtype=float)
  if previous.ndim == 2 and 1 in previous.shape:
    previous = previous.reshape(-1)
  if previous.ndim != 1 or not previous.size:
    raise ValueError("Invalid rank or empty previous")
  if previous.shape != (m,):
    raise ValueError("Incompatible previous dimensions")
  result = np.zeros((m, m))
  for i in range(m):
    for j in range(m):
      if i != j:
        result[i, j] = (1.0 - weights[i] - weights[j]) * links[i, j] + weights[i] * previous[j]
  return result
