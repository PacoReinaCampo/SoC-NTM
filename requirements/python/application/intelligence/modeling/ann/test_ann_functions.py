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


def test_ntm_modeling_ann_functions_layer_norm():
  model = _load(LIBRARY / "intelligence/modeling/ann/functions/accelerator_layer_norm.py")
  actual = model.accelerator_layer_norm([[0.375, 0.75], [0.25, 0.625]], [0.5, 0.875], [0.625, 0.125])
  expected = [[0.12507109594433585, 0.9998755820974122], [0.12507109594433585, 0.9998755820974122]]
  assert np.shape(actual) == np.shape(expected)
  np.testing.assert_allclose(actual, expected, rtol=1e-10, atol=1e-12)


def test_ntm_modeling_ann_functions_positional_encoding():
  model = _load(LIBRARY / "intelligence/modeling/ann/functions/accelerator_positional_encoding.py")
  actual = model.accelerator_positional_encoding([[0.375, 0.75], [0.25, 0.625]], [[0.5, 0.875], [0.375, 0.75]])
  expected = [[0.875, 1.625], [0.625, 1.375]]
  assert np.shape(actual) == np.shape(expected)
  np.testing.assert_allclose(actual, expected, rtol=1e-10, atol=1e-12)


def test_positional_encoding_frame():
  """Two-position PU-NTM frame."""
  model = _load(LIBRARY / "intelligence/modeling/ann/functions/accelerator_positional_encoding.py")
  actual = model.accelerator_positional_encoding_frame(
      2, [1.0, 1.0], [0.25, -0.5])
  np.testing.assert_allclose(actual, [1.25, 0.5], rtol=1e-10, atol=1e-12)


def test_layer_norm_frame():
  """Two-position PU-NTM frame."""
  model = _load(LIBRARY / "intelligence/modeling/ann/functions/accelerator_layer_norm.py")
  actual = model.accelerator_layer_norm_frame(
      2, [1.0, 1.0], [1.0, -1.0], [0.25, -0.5])
  np.testing.assert_allclose(actual, [1.9999644463406283, 1.9999644463406283], rtol=1e-10, atol=1e-12)


if __name__ == "__main__":
  test_ntm_modeling_ann_functions_layer_norm()
  test_ntm_modeling_ann_functions_positional_encoding()
  test_positional_encoding_frame()
  test_layer_norm_frame()
