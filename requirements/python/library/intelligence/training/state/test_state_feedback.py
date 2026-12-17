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

from library.intelligence.training.state.feedback.accelerator_state_matrix_feedforward import accelerator_state_matrix_feedforward
from library.intelligence.training.state.feedback.accelerator_state_matrix_input import accelerator_state_matrix_input
from library.intelligence.training.state.feedback.accelerator_state_matrix_output import accelerator_state_matrix_output
from library.intelligence.training.state.feedback.accelerator_state_matrix_state import accelerator_state_matrix_state


def test_state_feedback():
  gain = [[1], [-1]]
  a, b = [[1, 2], [0, 1]], [[1, 2], [3, 1]]
  c, d = [[2, -1]], [[2, 1]]
  assert_allclose(accelerator_state_matrix_state(gain, a, b, c, d), [[2, 1.5], [-2, 2]])
  assert_allclose(accelerator_state_matrix_input(gain, b, d), [[2, 2.5], [1, 0]])
  assert_allclose(accelerator_state_matrix_output(gain, c, d), [[1, -0.5]])
  assert_allclose(accelerator_state_matrix_feedforward(gain, d), [[1, 0.5]])
  with np.testing.assert_raises(np.linalg.LinAlgError):
    accelerator_state_matrix_feedforward([[-1]], [[1]])


if __name__ == "__main__":
  test_state_feedback()
