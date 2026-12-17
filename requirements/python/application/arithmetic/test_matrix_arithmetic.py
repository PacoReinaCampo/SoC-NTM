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

import importlib.util
from pathlib import Path

import numpy as np


LIBRARY = Path(__file__).resolve().parents[2] / "library"


def _load(path):
  spec = importlib.util.spec_from_file_location(path.stem, path)
  module = importlib.util.module_from_spec(spec)
  spec.loader.exec_module(module)
  return module


def test_accelerator_matrix_adder():
  model = _load(LIBRARY / "arithmetic/matrix/adder/accelerator_matrix_adder.py")
  actual = model.accelerator_matrix_adder([[0.375, 0.75], [0.25, 0.625]], [[0.5, 0.875], [0.375, 0.75]])
  expected = [[0.875, 1.625], [0.625, 1.375]]
  assert np.shape(actual) == np.shape(expected)
  np.testing.assert_allclose(actual, expected, rtol=1e-10, atol=1e-12)


def test_accelerator_matrix_subtractor():
  model = _load(LIBRARY / "arithmetic/matrix/subtractor/accelerator_matrix_subtractor.py")
  actual = model.accelerator_matrix_subtractor([[0.375, 0.75], [0.25, 0.625]], [[0.5, 0.875], [0.375, 0.75]])
  expected = [[-0.125, -0.125], [-0.125, -0.125]]
  assert np.shape(actual) == np.shape(expected)
  np.testing.assert_allclose(actual, expected, rtol=1e-10, atol=1e-12)


def test_accelerator_matrix_multiplier():
  model = _load(LIBRARY / "arithmetic/matrix/multiplier/accelerator_matrix_multiplier.py")
  actual = model.accelerator_matrix_multiplier([[0.375, 0.75], [0.25, 0.625]], [[0.5, 0.875], [0.375, 0.75]])
  expected = [[0.1875, 0.65625], [0.09375, 0.46875]]
  assert np.shape(actual) == np.shape(expected)
  np.testing.assert_allclose(actual, expected, rtol=1e-10, atol=1e-12)


def test_accelerator_matrix_divider():
  model = _load(LIBRARY / "arithmetic/matrix/divider/accelerator_matrix_divider.py")
  actual = model.accelerator_matrix_divider([[0.375, 0.75], [0.25, 0.625]], [[0.5, 0.875], [0.375, 0.75]])
  expected = [[0.75, 0.8571428571428571], [0.6666666666666666, 0.8333333333333334]]
  assert np.shape(actual) == np.shape(expected)
  np.testing.assert_allclose(actual, expected, rtol=1e-10, atol=1e-12)


if __name__ == "__main__":
  test_accelerator_matrix_adder()
  test_accelerator_matrix_subtractor()
  test_accelerator_matrix_multiplier()
  test_accelerator_matrix_divider()
