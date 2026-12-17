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


LIBRARY = Path(__file__).resolve().parents[4] / "library"


def _load(path):
  spec = importlib.util.spec_from_file_location(path.stem, path)
  module = importlib.util.module_from_spec(spec)
  spec.loader.exec_module(module)
  return module


def test_ntm_modeling_lstm_convolutional_activation_gate_vector():
  model = _load(LIBRARY / "intelligence/modeling/lstm/convolutional/accelerator_activation_gate_vector.py")
  actual = model.accelerator_activation_gate_vector([[0.375, 0.75], [0.25, 0.625]], [[0.5, 0.875], [0.375, 0.75]], [0.625, 0.125], [0.75, 0.25], [0.875, 0.375])
  expected = [0.9496423165987963, 0.8899894234130917]
  assert np.shape(actual) == np.shape(expected)
  np.testing.assert_allclose(actual, expected, rtol=1e-10, atol=1e-12)


def test_ntm_modeling_lstm_convolutional_forget_gate_vector():
  model = _load(LIBRARY / "intelligence/modeling/lstm/convolutional/accelerator_forget_gate_vector.py")
  actual = model.accelerator_forget_gate_vector([[0.375, 0.75], [0.25, 0.625]], [[0.5, 0.875], [0.375, 0.75]], [0.625, 0.125], [0.75, 0.25], [0.875, 0.375])
  expected = [0.8615382094310357, 0.8056321889812553]
  assert np.shape(actual) == np.shape(expected)
  np.testing.assert_allclose(actual, expected, rtol=1e-10, atol=1e-12)


def test_ntm_modeling_lstm_convolutional_input_gate_vector():
  model = _load(LIBRARY / "intelligence/modeling/lstm/convolutional/accelerator_input_gate_vector.py")
  actual = model.accelerator_input_gate_vector([[0.375, 0.75], [0.25, 0.625]], [[0.5, 0.875], [0.375, 0.75]], [0.625, 0.125], [0.75, 0.25], [0.875, 0.375])
  expected = [0.8615382094310357, 0.8056321889812553]
  assert np.shape(actual) == np.shape(expected)
  np.testing.assert_allclose(actual, expected, rtol=1e-10, atol=1e-12)


def test_ntm_modeling_lstm_convolutional_output_gate_vector():
  model = _load(LIBRARY / "intelligence/modeling/lstm/convolutional/accelerator_output_gate_vector.py")
  actual = model.accelerator_output_gate_vector([[0.375, 0.75], [0.25, 0.625]], [[0.5, 0.875], [0.375, 0.75]], [0.625, 0.125], [0.75, 0.25], [0.875, 0.375])
  expected = [0.8615382094310357, 0.8056321889812553]
  assert np.shape(actual) == np.shape(expected)
  np.testing.assert_allclose(actual, expected, rtol=1e-10, atol=1e-12)


def test_ntm_modeling_lstm_convolutional_state_gate_vector():
  model = _load(LIBRARY / "intelligence/modeling/lstm/convolutional/accelerator_state_gate_vector.py")
  actual = model.accelerator_state_gate_vector([0.25, 0.625], [0.375, 0.75], [0.5, 0.875], [0.625, 0.125])
  expected = [0.359375, 0.640625]
  assert np.shape(actual) == np.shape(expected)
  np.testing.assert_allclose(actual, expected, rtol=1e-10, atol=1e-12)


def test_ntm_modeling_lstm_convolutional_hidden_gate_vector():
  model = _load(LIBRARY / "intelligence/modeling/lstm/convolutional/accelerator_hidden_gate_vector.py")
  actual = model.accelerator_hidden_gate_vector([0.25, 0.625], [0.375, 0.75])
  expected = [0.09184449840139092, 0.4159497917620367]
  assert np.shape(actual) == np.shape(expected)
  np.testing.assert_allclose(actual, expected, rtol=1e-10, atol=1e-12)


def test_ntm_modeling_lstm_convolutional_controller():
  model = _load(LIBRARY / "intelligence/modeling/lstm/convolutional/accelerator_controller.py")
  actual = model.accelerator_controller([[[0.375, 0.75], [0.25, 0.625]], [[0.125, 0.5], [0.875, 0.375]], [[0.75, 0.25], [0.625, 0.125]], [[0.5, 0.875], [0.375, 0.75]]], [[[0.5, 0.875], [0.375, 0.75]], [[0.25, 0.625], [0.125, 0.5]], [[0.875, 0.375], [0.75, 0.25]], [[0.625, 0.125], [0.5, 0.875]]], [[0.625, 0.125], [0.5, 0.875], [0.375, 0.75], [0.25, 0.625]], [0.75, 0.25], [0.875, 0.375], [0.125, 0.5])
  expected = [0.6922681498165542, 0.6222660774038885]
  assert np.shape(actual) == np.shape(expected)
  np.testing.assert_allclose(actual, expected, rtol=1e-10, atol=1e-12)


if __name__ == "__main__":
  test_ntm_modeling_lstm_convolutional_activation_gate_vector()
  test_ntm_modeling_lstm_convolutional_forget_gate_vector()
  test_ntm_modeling_lstm_convolutional_input_gate_vector()
  test_ntm_modeling_lstm_convolutional_output_gate_vector()
  test_ntm_modeling_lstm_convolutional_state_gate_vector()
  test_ntm_modeling_lstm_convolutional_hidden_gate_vector()
  test_ntm_modeling_lstm_convolutional_controller()
