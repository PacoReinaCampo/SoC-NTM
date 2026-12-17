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


def test_ntm_training_lstm_output_lstm_output_w_trainer():
  model = _load(LIBRARY / "intelligence/training/lstm/output/accelerator_lstm_output_w_trainer.py")
  actual = model.accelerator_lstm_output_w_trainer([[0.5, 0.875], [0.375, 0.75]], [[0.625, 0.125], [0.5, 0.875]], [[0.75, 0.25], [0.625, 0.125]], [[0.875, 0.375], [0.75, 0.25]])
  expected = [[0.04120683919739533, 0.0769863802176532], [0.01123829985123652, 0.021579680772771958]]
  assert np.shape(actual) == np.shape(expected)
  np.testing.assert_allclose(actual, expected, rtol=1e-10, atol=1e-12)


def test_ntm_training_lstm_output_lstm_output_k_trainer():
  model = _load(LIBRARY / "intelligence/training/lstm/output/accelerator_lstm_output_k_trainer.py")
  actual = model.accelerator_lstm_output_k_trainer([[[0.625, 0.125], [0.5, 0.875]], [[0.375, 0.75], [0.25, 0.625]]], [[0.75, 0.25], [0.625, 0.125]], [[0.875, 0.375], [0.75, 0.25]], [[0.125, 0.5], [0.875, 0.375]])
  expected = [[[0.05237080488949111, 0.03978157113444053], [0.039725724640737904, 0.07766096538699753]], [[0.016689092662180827, 0.008181180752822014], [0.012992506557864228, 0.024082264870814024]]]
  assert np.shape(actual) == np.shape(expected)
  np.testing.assert_allclose(actual, expected, rtol=1e-10, atol=1e-12)


def test_ntm_training_lstm_output_lstm_output_d_trainer():
  model = _load(LIBRARY / "intelligence/training/lstm/output/accelerator_lstm_output_d_trainer.py")
  actual = model.accelerator_lstm_output_d_trainer([[[0.625, 0.125], [0.5, 0.875]], [[0.375, 0.75], [0.25, 0.625]]], [[0.75, 0.25], [0.625, 0.125]], [[0.875, 0.375], [0.75, 0.25]], [[0.125, 0.5], [0.875, 0.375]])
  expected = [[[0.05237080488949111, 0.03978157113444053], [0.039725724640737904, 0.07766096538699753]], [[0.016689092662180827, 0.008181180752822014], [0.012992506557864228, 0.024082264870814024]]]
  assert np.shape(actual) == np.shape(expected)
  np.testing.assert_allclose(actual, expected, rtol=1e-10, atol=1e-12)


def test_ntm_training_lstm_output_lstm_output_v_trainer():
  model = _load(LIBRARY / "intelligence/training/lstm/output/accelerator_lstm_output_v_trainer.py")
  actual = model.accelerator_lstm_output_v_trainer([[0.5, 0.875], [0.375, 0.75]], [[0.625, 0.125], [0.5, 0.875]], [[0.75, 0.25], [0.625, 0.125]], [[0.875, 0.375], [0.75, 0.25]])
  expected = [[0.04120683919739533, 0.0769863802176532], [0.01123829985123652, 0.021579680772771958]]
  assert np.shape(actual) == np.shape(expected)
  np.testing.assert_allclose(actual, expected, rtol=1e-10, atol=1e-12)


def test_ntm_training_lstm_output_lstm_output_u_trainer():
  model = _load(LIBRARY / "intelligence/training/lstm/output/accelerator_lstm_output_u_trainer.py")
  actual = model.accelerator_lstm_output_u_trainer([[0.375, 0.75], [0.25, 0.625]], [[0.5, 0.875], [0.375, 0.75]], [[0.625, 0.125], [0.5, 0.875]], [[0.75, 0.25], [0.625, 0.125]])
  expected = [[0.02965158793254686, 0.06438014658694441], [0.022086188275663676, 0.0513901586229431]]
  assert np.shape(actual) == np.shape(expected)
  np.testing.assert_allclose(actual, expected, rtol=1e-10, atol=1e-12)


def test_ntm_training_lstm_output_lstm_output_b_trainer():
  model = _load(LIBRARY / "intelligence/training/lstm/output/accelerator_lstm_output_b_trainer.py")
  actual = model.accelerator_lstm_output_b_trainer([[0.375, 0.75], [0.25, 0.625]], [[0.5, 0.875], [0.375, 0.75]], [[0.625, 0.125], [0.5, 0.875]])
  expected = [0.06301310317172967, 0.10116064199002567]
  assert np.shape(actual) == np.shape(expected)
  np.testing.assert_allclose(actual, expected, rtol=1e-10, atol=1e-12)


def test_ntm_training_lstm_output_lstm_output_trainer():
  model = _load(LIBRARY / "intelligence/training/lstm/output/accelerator_lstm_output_trainer.py")
  actual = model.accelerator_lstm_output_trainer([[0.5, 0.875], [0.375, 0.75]], [[0.625, 0.125], [0.5, 0.875]], [[0.75, 0.25], [0.625, 0.125]], [[0.875, 0.375], [0.75, 0.25]])
  expected = [[0.04120683919739533, 0.0769863802176532], [0.01123829985123652, 0.021579680772771958]]
  assert np.shape(actual) == np.shape(expected)
  np.testing.assert_allclose(actual, expected, rtol=1e-10, atol=1e-12)


if __name__ == "__main__":
  test_ntm_training_lstm_output_lstm_output_w_trainer()
  test_ntm_training_lstm_output_lstm_output_k_trainer()
  test_ntm_training_lstm_output_lstm_output_d_trainer()
  test_ntm_training_lstm_output_lstm_output_v_trainer()
  test_ntm_training_lstm_output_lstm_output_u_trainer()
  test_ntm_training_lstm_output_lstm_output_b_trainer()
  test_ntm_training_lstm_output_lstm_output_trainer()
