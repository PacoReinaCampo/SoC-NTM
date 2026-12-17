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


def accelerator_state_gate_vector(previous, inputs, forget, candidate):
  """Update cell state from the candidate and retained memory.
  previous[m], inputs[m], forget[m], candidate[m] -> result[m]."""
  previous = np.asarray(previous, dtype=float)
  if previous.ndim == 2 and 1 in previous.shape:
    previous = previous.reshape(-1)
  if previous.ndim != 1 or not previous.size:
    raise ValueError("Invalid rank or empty previous")
  m = previous.shape[0]
  inputs = np.asarray(inputs, dtype=float)
  if inputs.ndim == 2 and 1 in inputs.shape:
    inputs = inputs.reshape(-1)
  if inputs.ndim != 1 or not inputs.size:
    raise ValueError("Invalid rank or empty inputs")
  if inputs.shape != (m,):
    raise ValueError("Incompatible inputs dimensions")
  forget = np.asarray(forget, dtype=float)
  if forget.ndim == 2 and 1 in forget.shape:
    forget = forget.reshape(-1)
  if forget.ndim != 1 or not forget.size:
    raise ValueError("Invalid rank or empty forget")
  if forget.shape != (m,):
    raise ValueError("Incompatible forget dimensions")
  candidate = np.asarray(candidate, dtype=float)
  if candidate.ndim == 2 and 1 in candidate.shape:
    candidate = candidate.reshape(-1)
  if candidate.ndim != 1 or not candidate.size:
    raise ValueError("Invalid rank or empty candidate")
  if candidate.shape != (m,):
    raise ValueError("Incompatible candidate dimensions")
  result = np.zeros((m,))
  for i in range(m):
    result[i] = previous[i] * forget[i] + inputs[i] * candidate[i]
  return result
