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


LIBRARY = Path(__file__).resolve().parents[3] / "library"


def _load(path):
  spec = importlib.util.spec_from_file_location(path.stem, path)
  module = importlib.util.module_from_spec(spec)
  spec.loader.exec_module(module)
  return module


def test_accelerator_tensor_multiplication():
  model = _load(LIBRARY / "algebra/tensor/accelerator_tensor_multiplication.py")
  actual = model.accelerator_tensor_multiplication([[[[0.625, 0.125], [0.5, 0.875]], [[0.375, 0.75], [0.25, 0.625]]], [[[0.125, 0.5], [0.875, 0.375]], [[0.75, 0.25], [0.625, 0.125]]]])
  expected = [[[0.078125, 0.4375], [0.28125, 0.15625]], [[0.0625, 0.328125], [0.1875, 0.078125]]]
  assert np.shape(actual) == np.shape(expected)
  np.testing.assert_allclose(actual, expected, rtol=1e-10, atol=1e-12)


def test_accelerator_tensor_summation():
  model = _load(LIBRARY / "algebra/tensor/accelerator_tensor_summation.py")
  actual = model.accelerator_tensor_summation([[[[0.625, 0.125], [0.5, 0.875]], [[0.375, 0.75], [0.25, 0.625]]], [[[0.125, 0.5], [0.875, 0.375]], [[0.75, 0.25], [0.625, 0.125]]]])
  expected = [[[0.75, 1.375], [1.125, 0.875]], [[0.625, 1.25], [1.0, 0.75]]]
  assert np.shape(actual) == np.shape(expected)
  np.testing.assert_allclose(actual, expected, rtol=1e-10, atol=1e-12)


def test_accelerator_tensor_convolution():
  model = _load(LIBRARY / "algebra/tensor/accelerator_tensor_convolution.py")
  actual = model.accelerator_tensor_convolution([[[0.5, 0.875], [0.375, 0.75]], [[0.25, 0.625], [0.125, 0.5]]], [[[0.625, 0.125], [0.5, 0.875]], [[0.375, 0.75], [0.25, 0.625]]])
  expected = [[[0.3125, 0.609375], [0.484375, 1.390625]], [[0.34375, 1.125], [0.46875, 1.953125]]]
  assert np.shape(actual) == np.shape(expected)
  np.testing.assert_allclose(actual, expected, rtol=1e-10, atol=1e-12)


def test_accelerator_tensor_integration():
  model = _load(LIBRARY / "algebra/tensor/accelerator_tensor_integration.py")
  actual = model.accelerator_tensor_integration([[[0.5, 0.875], [0.375, 0.75]], [[0.25, 0.625], [0.125, 0.5]]], 0.5)
  expected = [[[0.25, 0.6875], [0.875, 1.25]], [[1.375, 1.6875], [1.75, 2.0]]]
  assert np.shape(actual) == np.shape(expected)
  np.testing.assert_allclose(actual, expected, rtol=1e-10, atol=1e-12)


def test_accelerator_tensor_differentiation():
  model = _load(LIBRARY / "algebra/tensor/accelerator_tensor_differentiation.py")
  actual = model.accelerator_tensor_differentiation([[[0.5, 0.875], [0.375, 0.75]], [[0.25, 0.625], [0.125, 0.5]]], 0.5, 0.5, 0.5, 0)
  expected = [[[0.0, 0.0], [0.0, 0.0]], [[-0.5, -0.5], [-0.5, -0.5]]]
  assert np.shape(actual) == np.shape(expected)
  np.testing.assert_allclose(actual, expected, rtol=1e-10, atol=1e-12)


def test_accelerator_tensor_softmax():
  model = _load(LIBRARY / "algebra/tensor/accelerator_tensor_softmax.py")
  actual = model.accelerator_tensor_softmax([[[0.5, 0.875], [0.375, 0.75]], [[0.25, 0.625], [0.125, 0.5]]])
  expected = [[[1.0, 0.5926665999540698], [0.26441947318162606, 0.2778365467729137]], [[0.1442139676541534, 0.17343764834437203], [0.09518250385938834, 0.12164336908992367]]]
  assert np.shape(actual) == np.shape(expected)
  np.testing.assert_allclose(actual, expected, rtol=1e-10, atol=1e-12)


def test_accelerator_tensor_transpose():
  model = _load(LIBRARY / "algebra/tensor/accelerator_tensor_transpose.py")
  actual = model.accelerator_tensor_transpose([[[0.5, 0.875], [0.375, 0.75]], [[0.25, 0.625], [0.125, 0.5]]])
  expected = [[[0.5, 0.375], [0.875, 0.75]], [[0.25, 0.125], [0.625, 0.5]]]
  assert np.shape(actual) == np.shape(expected)
  np.testing.assert_allclose(actual, expected, rtol=1e-10, atol=1e-12)


def test_accelerator_tensor_product():
  model = _load(LIBRARY / "algebra/tensor/accelerator_tensor_product.py")
  actual = model.accelerator_tensor_product([[[0.625, 0.125], [0.5, 0.875]], [[0.375, 0.75], [0.25, 0.625]]], [[[0.75, 0.25], [0.625, 0.125]], [[0.5, 0.875], [0.375, 0.75]]])
  expected = [[[0.546875, 0.171875], [0.921875, 0.234375]], [[0.46875, 0.890625], [0.359375, 0.6875]]]
  assert np.shape(actual) == np.shape(expected)
  np.testing.assert_allclose(actual, expected, rtol=1e-10, atol=1e-12)


def test_accelerator_tensor_inverse():
  model = _load(LIBRARY / "algebra/tensor/accelerator_tensor_inverse.py")
  actual = model.accelerator_tensor_inverse([[[0.0, 0.75], [0.25, 1.625]], [[0.0, 0.5], [0.875, 1.375]]])
  expected = [[[-8.666666666666666, 4.0], [1.3333333333333333, 0.0]], [[-3.142857142857143, 1.1428571428571428], [2.0, 0.0]]]
  assert np.shape(actual) == np.shape(expected)
  np.testing.assert_allclose(actual, expected, rtol=1e-10, atol=1e-12)


def test_accelerator_tensor_matrix_product():
  model = _load(LIBRARY / "algebra/tensor/accelerator_tensor_matrix_product.py")
  actual = model.accelerator_tensor_matrix_product([[[0.5, 0.875], [0.375, 0.75]], [[0.25, 0.625], [0.125, 0.5]]], [[0.625, 0.125], [0.5, 0.875]])
  expected = [[0.421875, 0.328125], [0.671875, 0.5]]
  assert np.shape(actual) == np.shape(expected)
  np.testing.assert_allclose(actual, expected, rtol=1e-10, atol=1e-12)


def test_accelerator_tensor_matrix_convolution():
  model = _load(LIBRARY / "algebra/tensor/accelerator_tensor_matrix_convolution.py")
  actual = model.accelerator_tensor_matrix_convolution([[[0.5, 0.875], [0.375, 0.75]], [[0.25, 0.625], [0.125, 0.5]]], [[0.625, 0.125], [0.5, 0.875]])
  expected = [[1.171875, 1.171875], [1.640625, 3.0]]
  assert np.shape(actual) == np.shape(expected)
  np.testing.assert_allclose(actual, expected, rtol=1e-10, atol=1e-12)


if __name__ == "__main__":
  test_accelerator_tensor_multiplication()
  test_accelerator_tensor_summation()
  test_accelerator_tensor_convolution()
  test_accelerator_tensor_integration()
  test_accelerator_tensor_differentiation()
  test_accelerator_tensor_softmax()
  test_accelerator_tensor_transpose()
  test_accelerator_tensor_product()
  test_accelerator_tensor_inverse()
  test_accelerator_tensor_matrix_product()
  test_accelerator_tensor_matrix_convolution()
