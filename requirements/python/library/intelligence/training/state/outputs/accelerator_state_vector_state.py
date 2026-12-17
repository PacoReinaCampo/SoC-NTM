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
##              Discrete-time state-space model                                  ##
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

import operator

import numpy as np

if __package__ and '.' in __package__:
  from ..feedback.accelerator_state_matrix_feedforward import _matrix, _solve
else:
  from feedback.accelerator_state_matrix_feedforward import _matrix, _solve


def _evaluate(gain, a, b, c, d, u, initial_x, steps):
  """Return x(k), y(k). Each column of U is one sample, or hold a single column."""
  steps = operator.index(steps)
  gain, a, b, c, d = map(_matrix, (gain, a, b, c, d))
  n, m = b.shape
  p = d.shape[0]
  if a.shape != (n, n) or c.shape != (p, n) or d.shape != (p, m):
    raise ValueError("Incompatible plant dimensions")
  x, u = (np.asarray(z, dtype=float) for z in (initial_x, u))
  flat = x.ndim == 1
  if flat:
    x = x[:, None]
  if u.ndim == 1:
    u = u[:, None]
  if (steps < 0 or x.shape != (n, 1) or u.ndim != 2 or u.shape[0] != m
      or (u.shape[1] != 1 and u.shape[1] <= steps)):
    raise ValueError("Expected x(0), a held input or samples through u(k)")
  _matrix(u)
  x = _matrix(x).copy()
  # One factorization for both right-hand sides.
  h = _solve(gain, d, np.hstack((c, d)))
  cy, dy = h[:, :n], h[:, n:]
  ax, bx = a - b @ gain @ cy, b - b @ gain @ dy
  for j in range(steps):
    x = ax @ x + bx @ u[:, [0 if u.shape[1] == 1 else j]]
  y = cy @ x + dy @ u[:, [0 if u.shape[1] == 1 else steps]]
  return (x[:, 0], y[:, 0]) if flat else (x, y)


def accelerator_state_vector_state(data_k_in, data_a_in, data_b_in, data_c_in, data_d_in, data_u_in, initial_x, k):
  return _evaluate(data_k_in, data_a_in, data_b_in, data_c_in, data_d_in, data_u_in, initial_x, k)[0]
