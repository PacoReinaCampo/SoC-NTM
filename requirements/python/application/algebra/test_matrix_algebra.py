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


def test_accelerator_matrix_multiplication():
  model = _load(LIBRARY / "algebra/matrix/accelerator_matrix_multiplication.py")
  actual = model.accelerator_matrix_multiplication([[[0.5, 0.875], [0.375, 0.75]], [[0.25, 0.625], [0.125, 0.5]]])
  expected = [[0.4375, 0.28125], [0.15625, 0.0625]]
  assert np.shape(actual) == np.shape(expected)
  np.testing.assert_allclose(actual, expected, rtol=1e-10, atol=1e-12)


def test_accelerator_matrix_summation():
  model = _load(LIBRARY / "algebra/matrix/accelerator_matrix_summation.py")
  actual = model.accelerator_matrix_summation([[[0.5, 0.875], [0.375, 0.75]], [[0.25, 0.625], [0.125, 0.5]]])
  expected = [[1.375, 1.125], [0.875, 0.625]]
  assert np.shape(actual) == np.shape(expected)
  np.testing.assert_allclose(actual, expected, rtol=1e-10, atol=1e-12)


def test_accelerator_matrix_convolution():
  model = _load(LIBRARY / "algebra/matrix/accelerator_matrix_convolution.py")
  actual = model.accelerator_matrix_convolution([[0.375, 0.75], [0.25, 0.625]], [[0.5, 0.875], [0.375, 0.75]])
  expected = [[0.1875, 0.703125], [0.265625, 1.09375]]
  assert np.shape(actual) == np.shape(expected)
  np.testing.assert_allclose(actual, expected, rtol=1e-10, atol=1e-12)


def test_accelerator_matrix_integration():
  model = _load(LIBRARY / "algebra/matrix/accelerator_matrix_integration.py")
  actual = model.accelerator_matrix_integration([[0.375, 0.75], [0.25, 0.625]], 0.5)
  expected = [[0.1875, 0.5625], [0.6875, 1.0]]
  assert np.shape(actual) == np.shape(expected)
  np.testing.assert_allclose(actual, expected, rtol=1e-10, atol=1e-12)


def test_accelerator_matrix_differentiation():
  model = _load(LIBRARY / "algebra/matrix/accelerator_matrix_differentiation.py")
  actual = model.accelerator_matrix_differentiation([[0.375, 0.75], [0.25, 0.625]], 0.5, 0.5, 0)
  expected = [[0.0, 0.0], [-0.25, -0.25]]
  assert np.shape(actual) == np.shape(expected)
  np.testing.assert_allclose(actual, expected, rtol=1e-10, atol=1e-12)


def test_accelerator_matrix_softmax():
  model = _load(LIBRARY / "algebra/matrix/accelerator_matrix_softmax.py")
  actual = model.accelerator_matrix_softmax([[0.375, 0.75], [0.25, 0.625]])
  expected = [[1.0, 0.5926665999540698], [0.2644194731816261, 0.2778365467729137]]
  assert np.shape(actual) == np.shape(expected)
  np.testing.assert_allclose(actual, expected, rtol=1e-10, atol=1e-12)


def test_accelerator_matrix_transpose():
  model = _load(LIBRARY / "algebra/matrix/accelerator_matrix_transpose.py")
  actual = model.accelerator_matrix_transpose([[0.375, 0.75], [0.25, 0.625]])
  expected = [[0.375, 0.25], [0.75, 0.625]]
  assert np.shape(actual) == np.shape(expected)
  np.testing.assert_allclose(actual, expected, rtol=1e-10, atol=1e-12)


def test_accelerator_matrix_product():
  model = _load(LIBRARY / "algebra/matrix/accelerator_matrix_product.py")
  actual = model.accelerator_matrix_product([[0.5, 0.875], [0.375, 0.75]], [[0.625, 0.125], [0.5, 0.875]])
  expected = [[0.75, 0.828125], [0.609375, 0.703125]]
  assert np.shape(actual) == np.shape(expected)
  np.testing.assert_allclose(actual, expected, rtol=1e-10, atol=1e-12)


def test_accelerator_matrix_inverse():
  model = _load(LIBRARY / "algebra/matrix/accelerator_matrix_inverse.py")
  actual = model.accelerator_matrix_inverse([[0.0, 0.625], [0.125, 1.5]])
  expected = [[-19.200000000000003, 8.0], [1.6, 0.0]]
  assert np.shape(actual) == np.shape(expected)
  np.testing.assert_allclose(actual, expected, rtol=1e-10, atol=1e-12)


def test_accelerator_transpose_vector_product():
  model = _load(LIBRARY / "algebra/matrix/accelerator_transpose_vector_product.py")
  actual = model.accelerator_transpose_vector_product([0.375, 0.75], [0.5, 0.875])
  expected = [[0.1875, 0.328125], [0.375, 0.65625]]
  assert np.shape(actual) == np.shape(expected)
  np.testing.assert_allclose(actual, expected, rtol=1e-10, atol=1e-12)


def test_accelerator_matrix_vector_product():
  model = _load(LIBRARY / "algebra/matrix/accelerator_matrix_vector_product.py")
  actual = model.accelerator_matrix_vector_product([[0.375, 0.75], [0.25, 0.625]], [0.5, 0.875])
  expected = [0.84375, 0.671875]
  assert np.shape(actual) == np.shape(expected)
  np.testing.assert_allclose(actual, expected, rtol=1e-10, atol=1e-12)


def test_accelerator_matrix_vector_convolution():
  model = _load(LIBRARY / "algebra/matrix/accelerator_matrix_vector_convolution.py")
  actual = model.accelerator_matrix_vector_convolution([[0.375, 0.75], [0.25, 0.625]], [0.5, 0.875])
  expected = [0.890625, 1.546875]
  assert np.shape(actual) == np.shape(expected)
  np.testing.assert_allclose(actual, expected, rtol=1e-10, atol=1e-12)


if __name__ == "__main__":
  test_accelerator_matrix_multiplication()
  test_accelerator_matrix_summation()
  test_accelerator_matrix_convolution()
  test_accelerator_matrix_integration()
  test_accelerator_matrix_differentiation()
  test_accelerator_matrix_softmax()
  test_accelerator_matrix_transpose()
  test_accelerator_matrix_product()
  test_accelerator_matrix_inverse()
  test_accelerator_transpose_vector_product()
  test_accelerator_matrix_vector_product()
  test_accelerator_matrix_vector_convolution()
