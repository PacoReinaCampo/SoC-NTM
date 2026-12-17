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


def accelerator_lstm_forget_d_trainer(memory, upstream, previous, forget):
  """Accumulate forget gradients for memory weights.
  memory[t, h, n], upstream[t, m], previous[t, m], forget[t, m] -> result[m, h, n]."""
  memory = np.asarray(memory, dtype=float)
  if memory.ndim != 3 or not memory.size:
    raise ValueError("Invalid rank or empty memory")
  t = memory.shape[0]
  h = memory.shape[1]
  n = memory.shape[2]
  upstream = np.asarray(upstream, dtype=float)
  if upstream.ndim != 2 or not upstream.size:
    raise ValueError("Invalid rank or empty upstream")
  m = upstream.shape[1]
  if upstream.shape != (t, m):
    raise ValueError("Incompatible upstream dimensions")
  previous = np.asarray(previous, dtype=float)
  if previous.ndim != 2 or not previous.size:
    raise ValueError("Invalid rank or empty previous")
  if previous.shape != (t, m):
    raise ValueError("Incompatible previous dimensions")
  forget = np.asarray(forget, dtype=float)
  if forget.ndim != 2 or not forget.size:
    raise ValueError("Invalid rank or empty forget")
  if forget.shape != (t, m):
    raise ValueError("Incompatible forget dimensions")
  result = np.zeros((m, h, n))
  for i in range(m):
    for j in range(h):
      for k in range(n):
        total = 0.0
        for z in range(t):
          delta = upstream[z, i] * previous[z, i] * forget[z, i] * (1.0 - forget[z, i])
          total += delta * memory[z, j, k]
        result[i, j, k] = total
  return result
