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


def test_ntm_modeling_ann_controller_fnn_fnn():
  model = _load(LIBRARY / "intelligence/modeling/ann/controller/fnn/accelerator_fnn.py")
  actual = model.accelerator_fnn([[0.625, 0.125], [0.5, 0.875]], [0.75, 0.25], [[0.875, 0.375], [0.75, 0.25]], [0.125, 0.5], [[0.25, 0.625], [0.125, 0.5]])
  expected = [[1.8125, 1.1640625], [1.595703125, 1.080078125]]
  assert np.shape(actual) == np.shape(expected)
  np.testing.assert_allclose(actual, expected, rtol=1e-10, atol=1e-12)


def test_ntm_modeling_ann_controller_lstm_lstm():
  model = _load(LIBRARY / "intelligence/modeling/ann/controller/lstm/accelerator_lstm.py")
  actual = model.accelerator_lstm([[[0.375, 0.75], [0.25, 0.625]], [[0.125, 0.5], [0.875, 0.375]], [[0.75, 0.25], [0.625, 0.125]], [[0.5, 0.875], [0.375, 0.75]]], [[[0.5, 0.875], [0.375, 0.75]], [[0.25, 0.625], [0.125, 0.5]], [[0.875, 0.375], [0.75, 0.25]], [[0.625, 0.125], [0.5, 0.875]]], [[0.625, 0.125], [0.5, 0.875], [0.375, 0.75], [0.25, 0.625]], [0.75, 0.25], [0.875, 0.375], [0.125, 0.5])
  expected = [0.6922681498165542, 0.5957021855465491]
  assert np.shape(actual) == np.shape(expected)
  np.testing.assert_allclose(actual, expected, rtol=1e-10, atol=1e-12)


def test_lstm_frame():
  """Two-position PU-NTM frame with standard products."""
  model = _load(LIBRARY / "intelligence/modeling/ann/controller/lstm/accelerator_lstm.py")
  actual = model.accelerator_lstm_frame(
      2, 2, 1, 1, 2, 2, 0, [1.0, 0.5, -0.5, 1.0], [1.0, -1.0], [1.0, 0.0, 0.0, 1.0], [0.0,
      1.0, 1.0, 0.0], [0.5, 0.0, 0.0, 0.25], [1.0, 1.0], [0.5, -0.25], [0.5], [1.0,
      -1.0], [1.0, -1.0], [0.25, -0.5], [0.0, 0.0])
  np.testing.assert_allclose(actual, [0.6962154964367854, -0.05432809051647356, 0.9405901681715804, -0.20482421480982513], rtol=1e-10, atol=1e-12)


def test_lstm_frame_convolution():
  """Two-position PU-NTM frame with causal convolution."""
  model = _load(LIBRARY / "intelligence/modeling/ann/controller/lstm/accelerator_lstm.py")
  actual = model.accelerator_lstm_frame(
      2, 2, 1, 1, 2, 2, 1, [1.0, 0.5, -0.5, 1.0], [1.0, -1.0], [1.0, 0.0, 0.0, 1.0], [0.0,
      1.0, 1.0, 0.0], [0.5, 0.0, 0.0, 0.25], [1.0, 1.0], [0.5, -0.25], [0.5], [1.0,
      -1.0], [1.0, -1.0], [0.25, -0.5], [0.0, 0.0])
  np.testing.assert_allclose(actual, [0.7400965990008489, -0.02729747882334623, 0.9813551531326903, -0.058295521623360984], rtol=1e-10, atol=1e-12)


def test_fnn_frame():
  """Two-position PU-NTM frame with standard products."""
  model = _load(LIBRARY / "intelligence/modeling/ann/controller/fnn/accelerator_fnn.py")
  actual = model.accelerator_fnn_frame(
      2, 2, 1, 1, 2, 2, 0, [1.0, 0.5, -0.5, 1.0], [1.0, -1.0], [1.0, 0.0, 0.0, 1.0], [0.0,
      1.0, 1.0, 0.0], [0.5, 0.0, 0.0, 0.25], [1.0, 1.0], [0.5, -0.25], [0.5], [1.0,
      -1.0], [1.0, -1.0], [0.25, -0.5])
  np.testing.assert_allclose(actual, [0.9465966702001758, 0.2689414213699951], rtol=1e-10, atol=1e-12)


def test_fnn_frame_convolution():
  """Two-position PU-NTM frame with causal convolution."""
  model = _load(LIBRARY / "intelligence/modeling/ann/controller/fnn/accelerator_fnn.py")
  actual = model.accelerator_fnn_frame(
      2, 2, 1, 1, 2, 2, 1, [1.0, 0.5, -0.5, 1.0], [1.0, -1.0], [1.0, 0.0, 0.0, 1.0], [0.0,
      1.0, 1.0, 0.0], [0.5, 0.0, 0.0, 0.25], [1.0, 1.0], [0.5, -0.25], [0.5], [1.0,
      -1.0], [1.0, -1.0], [0.25, -0.5])
  np.testing.assert_allclose(actual, [0.9820137900379085, 0.46879062662624377], rtol=1e-10, atol=1e-12)


if __name__ == "__main__":
  test_ntm_modeling_ann_controller_fnn_fnn()
  test_ntm_modeling_ann_controller_lstm_lstm()
  test_lstm_frame()
  test_lstm_frame_convolution()
  test_fnn_frame()
  test_fnn_frame_convolution()
