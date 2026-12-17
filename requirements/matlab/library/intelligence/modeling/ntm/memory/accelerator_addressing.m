%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%                                            __ _      _     _                  %%
%%                                           / _(_)    | |   | |                 %%
%%                __ _ _   _  ___  ___ _ __ | |_ _  ___| | __| |                 %%
%%               / _` | | | |/ _ \/ _ \ '_ \|  _| |/ _ \ |/ _` |                 %%
%%              | (_| | |_| |  __/  __/ | | | | | |  __/ | (_| |                 %%
%%               \__, |\__,_|\___|\___|_| |_|_| |_|\___|_|\__,_|                 %%
%%                  | |                                                          %%
%%                  |_|                                                          %%
%%                                                                               %%
%%                                                                               %%
%%              PU-NTM                                                           %%
%%              Numerical accelerator model                                      %%
%%                                                                               %%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%                                                                               %%
%% Copyright (c) 2020-2024 by the author(s)                                      %%
%%                                                                               %%
%% Permission is hereby granted, free of charge, to any person obtaining a copy  %%
%% of this software and associated documentation files (the "Software"), to deal %%
%% in the Software without restriction, including without limitation the rights  %%
%% to use, copy, modify, merge, publish, distribute, sublicense, and/or sell     %%
%% copies of the Software, and to permit persons to whom the Software is         %%
%% furnished to do so, subject to the following conditions:                      %%
%%                                                                               %%
%% The above copyright notice and this permission notice shall be included in    %%
%% all copies or substantial portions of the Software.                           %%
%%                                                                               %%
%% THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR    %%
%% IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,      %%
%% FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE   %%
%% AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER        %%
%% LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, %%
%% OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN     %%
%% THE SOFTWARE.                                                                 %%
%%                                                                               %%
%% ============================================================================= %%
%% Author(s):                                                                    %%
%%   Paco Reina Campo <pacoreinacampo@queenfield.tech>                           %%
%%                                                                               %%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

function result = accelerator_addressing(keys, strength, gate, shift, gamma, memory, previous)
  if nargin == 1 && isstruct(keys)
    frame = keys;
    result = accelerator_addressing_frame( ...
        frame.slots, ...
        frame.width, ...
        frame.heads, ...
        frame.keys, ...
        frame.strength, ...
        frame.gate, ...
        frame.shift, ...
        frame.gamma, ...
        frame.memory, ...
        frame.previous);
    return;
  end
% Interpolate, apply the causal shift and normalize each head.
% keys[n], strength, gate, shift[m], gamma, memory[m,n], previous[m] -> result[m].
  assert(isvector(keys) && ~isempty(keys));
  keys = keys(:);
  n = size(keys, 1);
  assert(isscalar(strength));
  assert(isscalar(gate));
  assert(isvector(shift) && ~isempty(shift));
  shift = shift(:);
  m = size(shift, 1);
  assert(isscalar(gamma));
  assert(ndims(memory) <= 2 && ~isempty(memory));
  assert(size(memory, 1) == m);
  assert(size(memory, 2) == n);
  assert(isvector(previous) && ~isempty(previous));
  previous = previous(:);
  assert(size(previous, 1) == m);
  scores = zeros(m, 1);
  lookup = zeros(m, 1);
  result = zeros(m, 1);
  peak = 0.0;
  total = 0.0;
  for i = 0:(m - 1)
    dot = 0.0;
    aa = 0.0;
    bb = 0.0;
    for j = 0:(n - 1)
      dot = dot + (keys(j + 1) * memory(i + 1, j + 1));
      aa = aa + (keys(j + 1) * keys(j + 1));
      bb = bb + (memory(i + 1, j + 1) * memory(i + 1, j + 1));
    end
    scores(i + 1) = 0.0;
    if (aa > 0.0 && bb > 0.0)
      scores(i + 1) = strength * (dot / (sqrt(aa) * sqrt(bb)));
    end
  end
  for i = 0:(m - 1)
    if total == 0.0
      peak = scores(i + 1);
    end
    if scores(i + 1) > peak
      total = total * exp((peak - scores(i + 1)));
      peak = scores(i + 1);
    end
    scores(i + 1) = exp((scores(i + 1) - peak));
    total = total + scores(i + 1);
    lookup(i + 1) = ((gate * scores(i + 1)) / total) + ((1.0 - gate) * previous(i + 1));
  end
  assert(gamma >= 0.0, 'addressing: invalid input');
  total = 0.0;
  for i = 0:(m - 1)
    shifted = 0.0;
    for j = 0:((i + 1) - 1)
      shifted = shifted + (lookup(j + 1) * shift((i - j) + 1));
    end
    if gamma == 0.0
      result(i + 1) = 1.0;
    else
      assert(shifted >= 0.0, 'addressing: invalid input');
      if shifted > 0.0
        result(i + 1) = exp((gamma * log(shifted)));
      end
    end
    total = total + result(i + 1);
  end
  if total > 0.0
    for i = 0:(m - 1)
      result(i + 1) = result(i + 1) / total;
    end
  end
end

% Pass one structure with the fields in the frame signature and flat row-major vectors.
% PU-NTM frame. Use flat row-major arrays and extents from 1 to 4.
% Pass N, W, R sizes. Each head has its own shift and previous weights.
% Use nonnegative gates, weights, shifts and exponents. Gamma zero resets a head.
% keys[heads * width], strength[heads], gate[heads], shift[heads * slots], gamma[heads],
% memory[slots * width], previous[heads * slots] -> result[heads * slots].
function result = accelerator_addressing_frame(slots, width, heads, keys, strength, gate, shift, ...
    gamma, memory, previous)
  assert(~(slots > 4 || slots <= 0 || slots ~= fix(slots) || width > 4 || width <= 0 || ...
      width ~= fix(width) || heads > 4 || heads <= 0 || heads ~= fix(heads) || ...
      numel(keys) ~= heads * width || numel(strength) ~= heads || numel(gate) ~= heads || ...
      numel(shift) ~= heads * slots || numel(gamma) ~= heads || numel(memory) ~= slots * width || ...
      numel(previous) ~= heads * slots));
  scores = zeros(1, slots);
  mixed = zeros(1, slots);
  result = zeros(1, heads * slots);
  % Carry the prefix denominator across heads as in function_matrix_softmax.
  peak = 0.0;
  total = 0.0;
  for i = 0:(heads - 1)
    for j = 0:(slots - 1)
      dot = 0.0;
      keyNorm = 0.0;
      rowNorm = 0.0;
      for k = 0:(width - 1)
        keyValue = keys(i * width + k + 1);
        cellValue = memory(j * width + k + 1);
        dot = dot + keyValue * cellValue;
        keyNorm = keyNorm + keyValue * keyValue;
        rowNorm = rowNorm + cellValue * cellValue;
      end
      scores(j + 1) = 0.0;
      if keyNorm > 0.0 && rowNorm > 0.0
        scores(j + 1) = strength(i + 1) * (dot / (sqrt(keyNorm) * sqrt(rowNorm)));
      end
    end
    for j = 0:(slots - 1)
      if total == 0.0
        peak = scores(j + 1);
      end
      if scores(j + 1) > peak
        total = total * exp(peak - scores(j + 1));
        peak = scores(j + 1);
      end
      scores(j + 1) = exp(scores(j + 1) - peak);
      total = total + scores(j + 1);
      mixed(j + 1) = gate(i + 1) * (scores(j + 1) / total) + (1.0 - gate(i + 1)) * previous(i * slots + j + 1);
    end
    % The HDL convolution truncates each sum at the current memory location.
    weightSum = 0.0;
    for j = 0:(slots - 1)
      shifted = 0.0;
      for t = 0:(j + 1 - 1)
        shifted = shifted + mixed(t + 1) * shift(i * slots + j - t + 1);
      end
      result(i * slots + j + 1) = 0.0;
      if gamma(i + 1) == 0.0
        result(i * slots + j + 1) = 1.0;
      end
      if gamma(i + 1) > 0.0 && shifted > 0.0
        result(i * slots + j + 1) = exp(gamma(i + 1) * log(shifted));
      end
      weightSum = weightSum + result(i * slots + j + 1);
    end
    if weightSum > 0.0
      for j = 0:(slots - 1)
        result(i * slots + j + 1) = result(i * slots + j + 1) / weightSum;
      end
    end
  end
end
