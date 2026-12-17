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

from pathlib import Path
import sys

# Support running the examples directly from their own directory.
sys.path.insert(0, str(Path(__file__).resolve().parents[4]))

import numpy as np
from numpy.testing import assert_allclose

from application.intelligence.training.state.top.accelerator_state_top import accelerator_state_top


def test_state_top():
  gain = [[1], [-1]]
  a, b = [[1, 2], [0, 1]], [[1, 2], [3, 1]]
  c, d = [[2, -1]], [[2, 1]]
  x, y = accelerator_state_top(gain, a, b, c, d, [[1, -2, 3], [2, 1, 0]], [[1], [-1]], 2)
  assert_allclose(x, [[9], [-23]])
  assert_allclose(y, [[23.5]])
  for k_in, expected in [(0, (18, 74)), (1, (-9, -17))]:
    x, y = accelerator_state_top([[k_in]], [[2]], [[3]], [[4]], [[1]], [2], [0], 2)
    assert_allclose([x[0], y[0]], expected)
  x, y = accelerator_state_top([[1, 1]], [[1]], [[2]], [[1], [3]], [[-1], [1]], [[1, 2, 3]], [2], 2)
  assert_allclose(x, [88])
  assert_allclose(y, [437, -85])
  with np.testing.assert_raises(ValueError):
    accelerator_state_top(gain, a, b, c, d, [[1, 2], [3, 4]], [0, 0], 2)


if __name__ == "__main__":
  test_state_top()
