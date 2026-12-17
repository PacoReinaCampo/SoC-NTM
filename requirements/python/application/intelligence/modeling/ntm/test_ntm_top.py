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


def test_ntm_modeling_ntm_top_interface_vector():
  model = _load(LIBRARY / "intelligence/modeling/ntm/top/accelerator_interface_vector.py")
  actual = model.accelerator_interface_vector([[0.375, 0.75], [0.25, 0.625]], [0.5, 0.875])
  expected = [0.84375, 0.671875]
  assert np.shape(actual) == np.shape(expected)
  np.testing.assert_allclose(actual, expected, rtol=1e-10, atol=1e-12)


def test_ntm_modeling_ntm_top_interface_matrix():
  model = _load(LIBRARY / "intelligence/modeling/ntm/top/accelerator_interface_matrix.py")
  actual = model.accelerator_interface_matrix([[[0.5, 0.875], [0.375, 0.75]], [[0.25, 0.625], [0.125, 0.5]]], [0.625, 0.125])
  expected = [[0.421875, 0.328125], [0.234375, 0.140625]]
  assert np.shape(actual) == np.shape(expected)
  np.testing.assert_allclose(actual, expected, rtol=1e-10, atol=1e-12)


def test_ntm_modeling_ntm_top_output_vector():
  model = _load(LIBRARY / "intelligence/modeling/ntm/top/accelerator_output_vector.py")
  actual = model.accelerator_output_vector([[[0.625, 0.125], [0.5, 0.875]], [[0.375, 0.75], [0.25, 0.625]]], [[0.75, 0.25], [0.625, 0.125]], [[0.875, 0.375], [0.75, 0.25]], [0.125, 0.5])
  expected = [1.21875, 0.921875]
  assert np.shape(actual) == np.shape(expected)
  np.testing.assert_allclose(actual, expected, rtol=1e-10, atol=1e-12)


def test_ntm_modeling_ntm_top_interface_top():
  model = _load(LIBRARY / "intelligence/modeling/ntm/top/accelerator_interface_top.py")
  actual = model.accelerator_interface_top([[0.5, 0.875], [0.375, 0.75]], [[0.625, 0.125], [0.5, 0.875]])
  expected = [[0.5495692405381538, 0.5775845567710773], [0.551230753215612, 0.5676154807063281]]
  assert np.shape(actual) == np.shape(expected)
  np.testing.assert_allclose(actual, expected, rtol=1e-10, atol=1e-12)


def test_ntm_modeling_ntm_top_top():
  model = _load(LIBRARY / "intelligence/modeling/ntm/top/accelerator_top.py")
  actual = model.accelerator_top([[0.75, 0.25], [0.625, 0.125]], [[0.875, 0.375], [0.75, 0.25]], [[[0.125, 0.5], [0.875, 0.375]], [[0.75, 0.25], [0.625, 0.125]]], [[0.25, 0.625], [0.125, 0.5]], [0.375, 0.75])
  expected = [1.6527512663613795, 1.6605634716932394]
  assert np.shape(actual) == np.shape(expected)
  np.testing.assert_allclose(actual, expected, rtol=1e-10, atol=1e-12)


def test_top_frame_0():
  """PU-NTM reset case."""
  model = _load(LIBRARY / "intelligence/modeling/ntm/top/accelerator_top.py")
  actual = model.accelerator_top_frame(
      1, 1, 1, 1, 1, 1, [0.0], [0.0], [0.0], [1.0, 1.0], [0.0, 0.0, 0.0, 0.0, 0.0], [0.0],
      [0.0], [1.0], [0.0])
  np.testing.assert_allclose(actual, [0.5], rtol=1e-10, atol=1e-12)


def test_top_frame_1():
  """PU-NTM asymmetric multi-head case."""
  model = _load(LIBRARY / "intelligence/modeling/ntm/top/accelerator_top.py")
  actual = model.accelerator_top_frame(
      2, 1, 2, 1, 2, 2, [0.25, 0.375, -0.125, 0.5], [-0.25, -0.25, -0.5, 0.25], [-0.375,
      0.125, 0.25, 0.25], [0.25, 0.5, -0.375, -0.125], [-0.25, -0.125, -0.125, 0.0,
      0.125, 0.0, -0.375, -0.125, 0.0, -0.5, 0.375, 0.0, 0.5, 0.5, -0.125, -0.25, 0.25,
      0.25, -0.25, 0.125, 0.0, -0.125, -0.125, -0.125], [-0.25, -0.25], [0.125, -0.25],
      [0.125, 0.375], [0.125, 0.0])
  np.testing.assert_allclose(actual, [0.04124624017575229], rtol=1e-10, atol=1e-12)


if __name__ == "__main__":
  test_ntm_modeling_ntm_top_interface_vector()
  test_ntm_modeling_ntm_top_interface_matrix()
  test_ntm_modeling_ntm_top_output_vector()
  test_ntm_modeling_ntm_top_interface_top()
  test_ntm_modeling_ntm_top_top()
  test_top_frame_0()
  test_top_frame_1()
