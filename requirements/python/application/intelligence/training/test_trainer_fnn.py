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


def test_ntm_training_fnn_fnn_w_trainer():
  model = _load(LIBRARY / "intelligence/training/fnn/accelerator_fnn_w_trainer.py")
  actual = model.accelerator_fnn_w_trainer([[0.5, 0.875], [0.375, 0.75]], [[0.625, 0.125], [0.5, 0.875]], [[0.75, 0.25], [0.625, 0.125]])
  expected = [[0.1025390625, 0.1904296875], [0.047607421875, 0.09228515625]]
  assert np.shape(actual) == np.shape(expected)
  np.testing.assert_allclose(actual, expected, rtol=1e-10, atol=1e-12)


def test_ntm_training_fnn_fnn_k_trainer():
  model = _load(LIBRARY / "intelligence/training/fnn/accelerator_fnn_k_trainer.py")
  actual = model.accelerator_fnn_k_trainer([[[0.625, 0.125], [0.5, 0.875]], [[0.375, 0.75], [0.25, 0.625]]], [[0.75, 0.25], [0.625, 0.125]], [[0.875, 0.375], [0.75, 0.25]])
  expected = [[[0.09521484375, 0.09814453125], [0.0703125, 0.14501953125]], [[0.04541015625, 0.02490234375], [0.03515625, 0.06591796875]]]
  assert np.shape(actual) == np.shape(expected)
  np.testing.assert_allclose(actual, expected, rtol=1e-10, atol=1e-12)


def test_ntm_training_fnn_fnn_d_trainer():
  model = _load(LIBRARY / "intelligence/training/fnn/accelerator_fnn_d_trainer.py")
  actual = model.accelerator_fnn_d_trainer([[[0.625, 0.125], [0.5, 0.875]], [[0.375, 0.75], [0.25, 0.625]]], [[0.75, 0.25], [0.625, 0.125]], [[0.875, 0.375], [0.75, 0.25]])
  expected = [[[0.09521484375, 0.09814453125], [0.0703125, 0.14501953125]], [[0.04541015625, 0.02490234375], [0.03515625, 0.06591796875]]]
  assert np.shape(actual) == np.shape(expected)
  np.testing.assert_allclose(actual, expected, rtol=1e-10, atol=1e-12)


def test_ntm_training_fnn_fnn_v_trainer():
  model = _load(LIBRARY / "intelligence/training/fnn/accelerator_fnn_v_trainer.py")
  actual = model.accelerator_fnn_v_trainer([[0.5, 0.875], [0.375, 0.75]], [[0.625, 0.125], [0.5, 0.875]], [[0.75, 0.25], [0.625, 0.125]])
  expected = [[0.1025390625, 0.1904296875], [0.047607421875, 0.09228515625]]
  assert np.shape(actual) == np.shape(expected)
  np.testing.assert_allclose(actual, expected, rtol=1e-10, atol=1e-12)


def test_ntm_training_fnn_fnn_u_trainer():
  model = _load(LIBRARY / "intelligence/training/fnn/accelerator_fnn_u_trainer.py")
  actual = model.accelerator_fnn_u_trainer([[0.375, 0.75], [0.25, 0.625]], [[0.5, 0.875], [0.375, 0.75]], [[0.625, 0.125], [0.5, 0.875]])
  expected = [[0.0673828125, 0.146484375], [0.056396484375, 0.123046875]]
  assert np.shape(actual) == np.shape(expected)
  np.testing.assert_allclose(actual, expected, rtol=1e-10, atol=1e-12)


def test_ntm_training_fnn_fnn_b_trainer():
  model = _load(LIBRARY / "intelligence/training/fnn/accelerator_fnn_b_trainer.py")
  actual = model.accelerator_fnn_b_trainer([[0.375, 0.75], [0.25, 0.625]], [[0.5, 0.875], [0.375, 0.75]])
  expected = [0.15234375, 0.19921875]
  assert np.shape(actual) == np.shape(expected)
  np.testing.assert_allclose(actual, expected, rtol=1e-10, atol=1e-12)


def test_ntm_training_fnn_fnn_trainer():
  model = _load(LIBRARY / "intelligence/training/fnn/accelerator_fnn_trainer.py")
  actual = model.accelerator_fnn_trainer([[0.5, 0.875], [0.375, 0.75]], [[0.625, 0.125], [0.5, 0.875]], [[0.75, 0.25], [0.625, 0.125]])
  expected = [[0.1025390625, 0.1904296875], [0.047607421875, 0.09228515625]]
  assert np.shape(actual) == np.shape(expected)
  np.testing.assert_allclose(actual, expected, rtol=1e-10, atol=1e-12)


if __name__ == "__main__":
  test_ntm_training_fnn_fnn_w_trainer()
  test_ntm_training_fnn_fnn_k_trainer()
  test_ntm_training_fnn_fnn_d_trainer()
  test_ntm_training_fnn_fnn_v_trainer()
  test_ntm_training_fnn_fnn_u_trainer()
  test_ntm_training_fnn_fnn_b_trainer()
  test_ntm_training_fnn_fnn_trainer()
