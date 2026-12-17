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


def test_accelerator_vector_multiplication():
  model = _load(LIBRARY / "algebra/vector/accelerator_vector_multiplication.py")
  actual = model.accelerator_vector_multiplication([[0.375, 0.75], [0.25, 0.625]])
  expected = [0.28125, 0.15625]
  assert np.shape(actual) == np.shape(expected)
  np.testing.assert_allclose(actual, expected, rtol=1e-10, atol=1e-12)


def test_accelerator_vector_summation():
  model = _load(LIBRARY / "algebra/vector/accelerator_vector_summation.py")
  actual = model.accelerator_vector_summation([[0.375, 0.75], [0.25, 0.625]])
  expected = [1.125, 0.875]
  assert np.shape(actual) == np.shape(expected)
  np.testing.assert_allclose(actual, expected, rtol=1e-10, atol=1e-12)


def test_accelerator_vector_convolution():
  model = _load(LIBRARY / "algebra/vector/accelerator_vector_convolution.py")
  actual = model.accelerator_vector_convolution([0.25, 0.625], [0.375, 0.75])
  expected = [0.09375, 0.421875]
  assert np.shape(actual) == np.shape(expected)
  np.testing.assert_allclose(actual, expected, rtol=1e-10, atol=1e-12)


def test_accelerator_vector_integration():
  model = _load(LIBRARY / "algebra/vector/accelerator_vector_integration.py")
  actual = model.accelerator_vector_integration([0.25, 0.625], 0.5)
  expected = [0.125, 0.4375]
  assert np.shape(actual) == np.shape(expected)
  np.testing.assert_allclose(actual, expected, rtol=1e-10, atol=1e-12)


def test_accelerator_vector_differentiation():
  model = _load(LIBRARY / "algebra/vector/accelerator_vector_differentiation.py")
  actual = model.accelerator_vector_differentiation([0.25, 0.625], 0.5)
  expected = [0.0, 0.75]
  assert np.shape(actual) == np.shape(expected)
  np.testing.assert_allclose(actual, expected, rtol=1e-10, atol=1e-12)


def test_accelerator_vector_softmax():
  model = _load(LIBRARY / "algebra/vector/accelerator_vector_softmax.py")
  actual = model.accelerator_vector_softmax([0.25, 0.625])
  expected = [1.0, 0.5926665999540698]
  assert np.shape(actual) == np.shape(expected)
  np.testing.assert_allclose(actual, expected, rtol=1e-10, atol=1e-12)


def test_accelerator_dot_product():
  model = _load(LIBRARY / "algebra/vector/accelerator_dot_product.py")
  actual = model.accelerator_dot_product([0.25, 0.625], [0.375, 0.75])
  expected = 0.5625
  assert np.shape(actual) == np.shape(expected)
  np.testing.assert_allclose(actual, expected, rtol=1e-10, atol=1e-12)


def test_accelerator_vector_module():
  model = _load(LIBRARY / "algebra/vector/accelerator_vector_module.py")
  actual = model.accelerator_vector_module([0.25, 0.625])
  expected = 0.673145600891813
  assert np.shape(actual) == np.shape(expected)
  np.testing.assert_allclose(actual, expected, rtol=1e-10, atol=1e-12)


def test_accelerator_vector_cosine_similarity():
  model = _load(LIBRARY / "algebra/vector/accelerator_vector_cosine_similarity.py")
  actual = model.accelerator_vector_cosine_similarity([0.25, 0.625], [0.375, 0.75])
  expected = 0.9965457582448797
  assert np.shape(actual) == np.shape(expected)
  np.testing.assert_allclose(actual, expected, rtol=1e-10, atol=1e-12)


if __name__ == "__main__":
  test_accelerator_vector_multiplication()
  test_accelerator_vector_summation()
  test_accelerator_vector_convolution()
  test_accelerator_vector_integration()
  test_accelerator_vector_differentiation()
  test_accelerator_vector_softmax()
  test_accelerator_dot_product()
  test_accelerator_vector_module()
  test_accelerator_vector_cosine_similarity()
