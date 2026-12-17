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


def accelerator_read_weighting(modes, backward, content, forward):
  """Mix backward, content and forward read modes.
  modes[h, 3], backward[h, m], content[h, m], forward[h, m] -> result[h, m]."""
  modes = np.asarray(modes, dtype=float)
  if modes.ndim != 2 or not modes.size:
    raise ValueError("Invalid rank or empty modes")
  h = modes.shape[0]
  if modes.shape != (h, 3):
    raise ValueError("Incompatible modes dimensions")
  backward = np.asarray(backward, dtype=float)
  if backward.ndim != 2 or not backward.size:
    raise ValueError("Invalid rank or empty backward")
  m = backward.shape[1]
  if backward.shape != (h, m):
    raise ValueError("Incompatible backward dimensions")
  content = np.asarray(content, dtype=float)
  if content.ndim != 2 or not content.size:
    raise ValueError("Invalid rank or empty content")
  if content.shape != (h, m):
    raise ValueError("Incompatible content dimensions")
  forward = np.asarray(forward, dtype=float)
  if forward.ndim != 2 or not forward.size:
    raise ValueError("Invalid rank or empty forward")
  if forward.shape != (h, m):
    raise ValueError("Incompatible forward dimensions")
  result = np.zeros((h, m))
  for i in range(h):
    for j in range(m):
      result[i, j] = modes[i, 0] * backward[i, j] + modes[i, 1] * content[i, j] + modes[i, 2] * forward[i, j]
  return result
