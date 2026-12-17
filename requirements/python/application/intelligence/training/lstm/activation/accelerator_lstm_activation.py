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


LIBRARY = Path(__file__).resolve().parents[5] / "library"


def _load(path):
  spec = importlib.util.spec_from_file_location(path.stem, path)
  module = importlib.util.module_from_spec(spec)
  spec.loader.exec_module(module)
  return module


def test_ntm_training_lstm_activation_lstm_activation_w_trainer():
  model = _load(LIBRARY / "intelligence/training/lstm/activation/accelerator_lstm_activation_w_trainer.py")
  actual = model.accelerator_lstm_activation_w_trainer([[0.5, 0.875], [0.375, 0.75]], [[0.625, 0.125], [0.5, 0.875]], [[0.75, 0.25], [0.625, 0.125]], [[0.875, 0.375], [0.75, 0.25]])
  expected = [[0.106201171875, 0.19866943359375], [0.0518798828125, 0.10040283203125]]
  assert np.shape(actual) == np.shape(expected)
  np.testing.assert_allclose(actual, expected, rtol=1e-10, atol=1e-12)


def test_ntm_training_lstm_activation_lstm_activation_k_trainer():
  model = _load(LIBRARY / "intelligence/training/lstm/activation/accelerator_lstm_activation_k_trainer.py")
  actual = model.accelerator_lstm_activation_k_trainer([[[0.625, 0.125], [0.5, 0.875]], [[0.375, 0.75], [0.25, 0.625]]], [[0.75, 0.25], [0.625, 0.125]], [[0.875, 0.375], [0.75, 0.25]], [[0.125, 0.5], [0.875, 0.375]])
  expected = [[[0.4449462890625, 0.16314697265625], [0.3504638671875, 0.6339111328125]], [[0.05401611328125, 0.0289306640625], [0.0418701171875, 0.07830810546875]]]
  assert np.shape(actual) == np.shape(expected)
  np.testing.assert_allclose(actual, expected, rtol=1e-10, atol=1e-12)


def test_ntm_training_lstm_activation_lstm_activation_d_trainer():
  model = _load(LIBRARY / "intelligence/training/lstm/activation/accelerator_lstm_activation_d_trainer.py")
  actual = model.accelerator_lstm_activation_d_trainer([[[0.625, 0.125], [0.5, 0.875]], [[0.375, 0.75], [0.25, 0.625]]], [[0.75, 0.25], [0.625, 0.125]], [[0.875, 0.375], [0.75, 0.25]], [[0.125, 0.5], [0.875, 0.375]])
  expected = [[[0.4449462890625, 0.16314697265625], [0.3504638671875, 0.6339111328125]], [[0.05401611328125, 0.0289306640625], [0.0418701171875, 0.07830810546875]]]
  assert np.shape(actual) == np.shape(expected)
  np.testing.assert_allclose(actual, expected, rtol=1e-10, atol=1e-12)


def test_ntm_training_lstm_activation_lstm_activation_v_trainer():
  model = _load(LIBRARY / "intelligence/training/lstm/activation/accelerator_lstm_activation_v_trainer.py")
  actual = model.accelerator_lstm_activation_v_trainer([[0.5, 0.875], [0.375, 0.75]], [[0.625, 0.125], [0.5, 0.875]], [[0.75, 0.25], [0.625, 0.125]], [[0.875, 0.375], [0.75, 0.25]])
  expected = [[0.106201171875, 0.19866943359375], [0.0518798828125, 0.10040283203125]]
  assert np.shape(actual) == np.shape(expected)
  np.testing.assert_allclose(actual, expected, rtol=1e-10, atol=1e-12)


def test_ntm_training_lstm_activation_lstm_activation_u_trainer():
  model = _load(LIBRARY / "intelligence/training/lstm/activation/accelerator_lstm_activation_u_trainer.py")
  actual = model.accelerator_lstm_activation_u_trainer([[0.375, 0.75], [0.25, 0.625]], [[0.5, 0.875], [0.375, 0.75]], [[0.625, 0.125], [0.5, 0.875]], [[0.75, 0.25], [0.625, 0.125]])
  expected = [[0.079833984375, 0.1739501953125], [0.199951171875, 0.48065185546875]]
  assert np.shape(actual) == np.shape(expected)
  np.testing.assert_allclose(actual, expected, rtol=1e-10, atol=1e-12)


def test_ntm_training_lstm_activation_lstm_activation_b_trainer():
  model = _load(LIBRARY / "intelligence/training/lstm/activation/accelerator_lstm_activation_b_trainer.py")
  actual = model.accelerator_lstm_activation_b_trainer([[0.375, 0.75], [0.25, 0.625]], [[0.5, 0.875], [0.375, 0.75]], [[0.625, 0.125], [0.5, 0.875]])
  expected = [0.1845703125, 0.755859375]
  assert np.shape(actual) == np.shape(expected)
  np.testing.assert_allclose(actual, expected, rtol=1e-10, atol=1e-12)


def test_ntm_training_lstm_activation_lstm_activation_trainer():
  model = _load(LIBRARY / "intelligence/training/lstm/activation/accelerator_lstm_activation_trainer.py")
  actual = model.accelerator_lstm_activation_trainer([[0.5, 0.875], [0.375, 0.75]], [[0.625, 0.125], [0.5, 0.875]], [[0.75, 0.25], [0.625, 0.125]], [[0.875, 0.375], [0.75, 0.25]])
  expected = [[0.106201171875, 0.19866943359375], [0.0518798828125, 0.10040283203125]]
  assert np.shape(actual) == np.shape(expected)
  np.testing.assert_allclose(actual, expected, rtol=1e-10, atol=1e-12)


if __name__ == "__main__":
  test_ntm_training_lstm_activation_lstm_activation_w_trainer()
  test_ntm_training_lstm_activation_lstm_activation_k_trainer()
  test_ntm_training_lstm_activation_lstm_activation_d_trainer()
  test_ntm_training_lstm_activation_lstm_activation_v_trainer()
  test_ntm_training_lstm_activation_lstm_activation_u_trainer()
  test_ntm_training_lstm_activation_lstm_activation_b_trainer()
  test_ntm_training_lstm_activation_lstm_activation_trainer()
