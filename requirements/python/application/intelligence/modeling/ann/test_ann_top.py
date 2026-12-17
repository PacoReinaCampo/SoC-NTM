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


def test_ntm_modeling_ann_top_encoder():
  model = _load(LIBRARY / "intelligence/modeling/ann/top/accelerator_encoder.py")
  actual = model.accelerator_encoder([[0.5, 0.875], [0.375, 0.75]], [[0.625, 0.125], [0.5, 0.875]], [0.75, 0.25], [[0.875, 0.375], [0.75, 0.25]], [0.125, 0.5])
  expected = [[4.362911282202197, 3.4721621839750583], [4.019231997924101, 3.262026850159308]]
  assert np.shape(actual) == np.shape(expected)
  np.testing.assert_allclose(actual, expected, rtol=1e-10, atol=1e-12)


def test_ntm_modeling_ann_top_decoder():
  model = _load(LIBRARY / "intelligence/modeling/ann/top/accelerator_decoder.py")
  actual = model.accelerator_decoder([[0.625, 0.125], [0.5, 0.875]], [[0.75, 0.25], [0.625, 0.125]], [[0.875, 0.375], [0.75, 0.25]], [0.125, 0.5], [[0.25, 0.625], [0.125, 0.5]], [0.375, 0.75])
  expected = [[2.2013160959508995, 2.5448602452282527], [2.2097321960526215, 3.652385891703585]]
  assert np.shape(actual) == np.shape(expected)
  np.testing.assert_allclose(actual, expected, rtol=1e-10, atol=1e-12)


def test_ntm_modeling_ann_top_controller():
  model = _load(LIBRARY / "intelligence/modeling/ann/top/accelerator_controller.py")
  actual = model.accelerator_controller([[0.75, 0.25], [0.625, 0.125]], [[0.875, 0.375], [0.75, 0.25]], [[0.125, 0.5], [0.875, 0.375]], [0.25, 0.625], [[0.375, 0.75], [0.25, 0.625]], [0.5, 0.875], [[0.625, 0.125], [0.5, 0.875]])
  expected = [[3.3430778363759375, 3.1158387566631927], [3.0735327856632733, 2.8381926251914047]]
  assert np.shape(actual) == np.shape(expected)
  np.testing.assert_allclose(actual, expected, rtol=1e-10, atol=1e-12)


def test_controller_frame():
  """Two-position PU-NTM frame."""
  model = _load(LIBRARY / "intelligence/modeling/ann/top/accelerator_controller.py")
  actual = model.accelerator_controller_frame(
      2, 2, 1, 1, 2, 2, [1.0, 0.5, -0.5, 1.0], [1.0, -1.0], [1.0, 0.0, 0.0, 1.0], [0.0, 1.0,
      1.0, 0.0], [0.5, 0.0, 0.0, 0.25], [1.0, 1.0], [0.5, -0.25], [0.5], [1.0, -1.0],
      [1.0, -1.0], [0.25, -0.5])
  np.testing.assert_allclose(actual, [0.8914906474564809, 0.5575090141074612], rtol=1e-10, atol=1e-12)


def test_decoder_frame():
  """Two-position PU-NTM frame."""
  model = _load(LIBRARY / "intelligence/modeling/ann/top/accelerator_decoder.py")
  actual = model.accelerator_decoder_frame(
      2, 2, 1, 1, 2, 2, [1.0, 0.5, -0.5, 1.0], [1.0, -1.0], [1.0, 0.0, 0.0, 1.0], [0.0, 1.0,
      1.0, 0.0], [0.5, 0.0, 0.0, 0.25], [0.5, -0.25], [0.5], [1.0, -1.0], [1.0, -1.0],
      [0.25, -0.5], [1.0, 1.0])
  np.testing.assert_allclose(actual, [0.7513935786809519, 0.3167081425530559], rtol=1e-10, atol=1e-12)


def test_encoder_frame():
  """Two-position PU-NTM frame."""
  model = _load(LIBRARY / "intelligence/modeling/ann/top/accelerator_encoder.py")
  actual = model.accelerator_encoder_frame(
      2, 2, 1, 1, 2, 2, [1.0, 0.5, -0.5, 1.0], [1.0, -1.0], [1.0, 0.0, 0.0, 1.0], [0.0, 1.0,
      1.0, 0.0], [0.5, 0.0, 0.0, 0.25], [1.0, 1.0], [0.5, -0.25], [0.5], [1.0, -1.0],
      [1.0, -1.0], [0.25, -0.5])
  np.testing.assert_allclose(actual, [0.9708026193210854, 0.22703260871745434], rtol=1e-10, atol=1e-12)


def test_decoder_frame_empty_mask():
  """Two-position PU-NTM frame with all positions masked."""
  model = _load(LIBRARY / "intelligence/modeling/ann/top/accelerator_decoder.py")
  actual = model.accelerator_decoder_frame(
      2, 2, 1, 1, 2, 2, [1.0, 0.5, -0.5, 1.0], [1.0, -1.0], [1.0, 0.0, 0.0, 1.0], [0.0, 1.0,
      1.0, 0.0], [0.5, 0.0, 0.0, 0.25], [0.75, -0.25], [0.75], [1.0, -1.0], [1.0, -1.0],
      [0.25, -0.5], [0.0, 0.0])
  np.testing.assert_allclose(actual, [0.6513548646660543, 0.34864513533394575], rtol=1e-10, atol=1e-12)


if __name__ == "__main__":
  test_ntm_modeling_ann_top_encoder()
  test_ntm_modeling_ann_top_decoder()
  test_ntm_modeling_ann_top_controller()
  test_controller_frame()
  test_decoder_frame()
  test_encoder_frame()
  test_decoder_frame_empty_mask()
