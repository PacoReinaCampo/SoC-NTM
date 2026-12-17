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

import math

import numpy as np


def accelerator_vector_oneplus_function(data):
  """Apply one plus softplus to each element.
  data[n] -> result[n]."""
  data = np.asarray(data, dtype=float)
  if data.ndim == 2 and 1 in data.shape:
    data = data.reshape(-1)
  if data.ndim != 1 or not data.size:
    raise ValueError("Invalid rank or empty data")
  n = data.shape[0]
  result = np.zeros((n,))
  for i in range(n):
    value = data[i]
    answer = 1.0 + math.log(1.0 + math.exp(-abs(value)))
    if value > 0.0:
      answer += value
    result[i] = answer
  return result


def accelerator_vector_cosh_function(data):
  """Apply cosh to each element.
  data[n] -> result[n]."""
  data = np.asarray(data, dtype=float)
  if data.ndim == 2 and 1 in data.shape:
    data = data.reshape(-1)
  if data.ndim != 1 or not data.size:
    raise ValueError("Invalid rank or empty data")
  n = data.shape[0]
  result = np.zeros((n,))
  for i in range(n):
    value = data[i]
    answer = math.cosh(value)
    result[i] = answer
  return result


def accelerator_vector_sinh_function(data):
  """Apply sinh to each element.
  data[n] -> result[n]."""
  data = np.asarray(data, dtype=float)
  if data.ndim == 2 and 1 in data.shape:
    data = data.reshape(-1)
  if data.ndim != 1 or not data.size:
    raise ValueError("Invalid rank or empty data")
  n = data.shape[0]
  result = np.zeros((n,))
  for i in range(n):
    value = data[i]
    answer = math.sinh(value)
    result[i] = answer
  return result


def accelerator_vector_tanh_function(data):
  """Apply tanh to each element.
  data[n] -> result[n]."""
  data = np.asarray(data, dtype=float)
  if data.ndim == 2 and 1 in data.shape:
    data = data.reshape(-1)
  if data.ndim != 1 or not data.size:
    raise ValueError("Invalid rank or empty data")
  n = data.shape[0]
  result = np.zeros((n,))
  for i in range(n):
    value = data[i]
    answer = math.tanh(value)
    result[i] = answer
  return result


def accelerator_vector_exponentiator_function(data):
  """Apply exponentiator to each element.
  data[n] -> result[n]."""
  data = np.asarray(data, dtype=float)
  if data.ndim == 2 and 1 in data.shape:
    data = data.reshape(-1)
  if data.ndim != 1 or not data.size:
    raise ValueError("Invalid rank or empty data")
  n = data.shape[0]
  result = np.zeros((n,))
  for i in range(n):
    value = data[i]
    answer = math.exp(value)
    result[i] = answer
  return result


def accelerator_vector_logarithm_function(data):
  """Apply logarithm to each element.
  data[n] -> result[n]."""
  data = np.asarray(data, dtype=float)
  if data.ndim == 2 and 1 in data.shape:
    data = data.reshape(-1)
  if data.ndim != 1 or not data.size:
    raise ValueError("Invalid rank or empty data")
  n = data.shape[0]
  result = np.zeros((n,))
  for i in range(n):
    value = data[i]
    if not (value > 0.0):
      raise ValueError("Required condition: value > 0.0")
    answer = math.log(value)
    result[i] = answer
  return result
