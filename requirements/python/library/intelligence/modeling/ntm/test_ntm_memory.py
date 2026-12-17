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


def test_ntm_modeling_ntm_memory_vector_content_based_addressing():
  model = _load(LIBRARY / "intelligence/modeling/ntm/memory/accelerator_vector_content_based_addressing.py")
  actual = model.accelerator_vector_content_based_addressing([0.375, 0.75], 0.5, [[0.625, 0.125], [0.5, 0.875]])
  expected = [1.0, 0.5479174571414954]
  assert np.shape(actual) == np.shape(expected)
  np.testing.assert_allclose(actual, expected, rtol=1e-10, atol=1e-12)


def test_ntm_modeling_ntm_memory_matrix_content_based_addressing():
  model = _load(LIBRARY / "intelligence/modeling/ntm/memory/accelerator_matrix_content_based_addressing.py")
  actual = model.accelerator_matrix_content_based_addressing([[0.5, 0.875], [0.375, 0.75]], [0.625, 0.125], [[0.75, 0.25], [0.625, 0.125]])
  expected = [[1.0, 0.48618155591529183], [0.2605190043801861, 0.20477305243769692]]
  assert np.shape(actual) == np.shape(expected)
  np.testing.assert_allclose(actual, expected, rtol=1e-10, atol=1e-12)


def test_ntm_modeling_ntm_memory_addressing():
  model = _load(LIBRARY / "intelligence/modeling/ntm/memory/accelerator_addressing.py")
  actual = model.accelerator_addressing([0.375, 0.75], 0.5, 0.5, [0.75, 0.25], 1.25, [[0.125, 0.5], [0.875, 0.375]], [0.25, 0.625])
  expected = [0.4401839684682953, 0.5598160315317047]
  assert np.shape(actual) == np.shape(expected)
  np.testing.assert_allclose(actual, expected, rtol=1e-10, atol=1e-12)


def test_addressing_frame_0():
  """PU-NTM reset case."""
  model = _load(LIBRARY / "intelligence/modeling/ntm/memory/accelerator_addressing.py")
  actual = model.accelerator_addressing_frame(
      2, 1, 1, [0.375], [0.0], [0.25], [0.375, 0.125], [0.0], [0.25, 0.125], [0.375, 0.375])
  np.testing.assert_allclose(actual, [0.5, 0.5], rtol=1e-10, atol=1e-12)


def test_addressing_frame_1():
  """PU-NTM asymmetric multi-head case."""
  model = _load(LIBRARY / "intelligence/modeling/ntm/memory/accelerator_addressing.py")
  actual = model.accelerator_addressing_frame(
      3, 2, 2, [0.25, 0.25, 0.375, 0.0], [0.25, 0.125], [0.5, 0.5], [0.0, 0.25, 0.5, 0.0, 0.5,
      0.0], [1.0, 1.25], [0.375, 0.125, 0.375, 0.5, 0.5, 0.0], [0.375, 0.0, 0.0, 0.25,
      0.375, 0.25])
  np.testing.assert_allclose(actual, [0.0, 0.29691404641046865, 0.7030859535895313, 0.0, 0.4551059056587813, 0.5448940943412186], rtol=1e-10, atol=1e-12)


if __name__ == "__main__":
  test_ntm_modeling_ntm_memory_vector_content_based_addressing()
  test_ntm_modeling_ntm_memory_matrix_content_based_addressing()
  test_ntm_modeling_ntm_memory_addressing()
  test_addressing_frame_0()
  test_addressing_frame_1()
