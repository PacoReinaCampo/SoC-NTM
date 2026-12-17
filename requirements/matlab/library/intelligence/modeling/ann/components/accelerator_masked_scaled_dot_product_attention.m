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

function result = accelerator_masked_scaled_dot_product_attention(keys, queries, values, mask)
  if nargin == 1 && isstruct(keys)
    frame = keys;
    result = accelerator_masked_scaled_dot_product_attention_frame( ...
        frame.length, ...
        frame.heads, ...
        frame.width, ...
        frame.depth, ...
        frame.keys, ...
        frame.values, ...
        frame.queries, ...
        frame.mask);
    return;
  end
% Scaled dot-product attention with additive mask.
% keys[p,n], queries[m,n], values[p,d], mask[m,p] -> result[m,d].
  assert(ndims(keys) <= 2 && ~isempty(keys));
  p = size(keys, 1);
  n = size(keys, 2);
  assert(ndims(queries) <= 2 && ~isempty(queries));
  m = size(queries, 1);
  assert(size(queries, 2) == n);
  assert(ndims(values) <= 2 && ~isempty(values));
  assert(size(values, 1) == p);
  d = size(values, 2);
  assert(ndims(mask) <= 2 && ~isempty(mask));
  assert(size(mask, 1) == m);
  assert(size(mask, 2) == p);
  scores = zeros(p, 1);
  result = zeros(m, d);
  for i = 0:(m - 1)
    for j = 0:(p - 1)
      dot = 0.0;
      for k = 0:(n - 1)
        dot = dot + (queries(i + 1, k + 1) * keys(j + 1, k + 1));
      end
      scores(j + 1) = ((dot / sqrt(double(n))) + mask(i + 1, j + 1));
    end
    peak = scores(0 + 1);
    for j = 0:(p - 1)
      if scores(j + 1) > peak
        peak = scores(j + 1);
      end
    end
    total = 0.0;
    for j = 0:(p - 1)
      scores(j + 1) = exp((scores(j + 1) - peak));
      total = total + scores(j + 1);
    end
    for k = 0:(d - 1)
      weighted = 0.0;
      for j = 0:(p - 1)
        weighted = weighted + (scores(j + 1) * values(j + 1, k + 1));
      end
      result(i + 1, k + 1) = (weighted / total);
    end
  end
end

% Pass one structure with the fields in the frame signature and flat row-major vectors.
% PU-NTM frame in row-major order. Dimensions follow SIZE_L, X, R, W, M, S as applicable.
% keys[heads,length,width], values[heads,length,depth], queries[heads,width], mask[length] ->
% result[heads * depth].
function result = accelerator_masked_scaled_dot_product_attention_frame(length, heads, width, ...
    depth, keys, values, queries, mask)
  assert(~(length <= 0 || length ~= fix(length) || heads <= 0 || heads ~= fix(heads) || width <= 0 || ...
      width ~= fix(width) || depth <= 0 || depth ~= fix(depth) || ...
      numel(keys) ~= heads * length * width || numel(values) ~= heads * length * depth || ...
      numel(queries) ~= heads * width || numel(mask) ~= length));
  scores = zeros(1, length);
  result = zeros(1, heads * depth);
  % Normalize each head over positions. Excluded positions keep zero weight.
  for i = 0:(heads - 1)
    peak = 0.0;
    active = 0.0;
    for j = 0:(length - 1)
      score = 0.0;
      for k = 0:(width - 1)
        score = score + keys((i * length + j) * width + k + 1) * queries(i * width + k + 1);
      end
      scores(j + 1) = score / sqrt(width);
      if mask(j + 1) ~= 0.0
        if active == 0.0 || scores(j + 1) > peak
          peak = scores(j + 1);
        end
        active = 1.0;
      end
    end
    total = 0.0;
    for j = 0:(length - 1)
      if mask(j + 1) == 0.0
        scores(j + 1) = 0.0;
      end
      if mask(j + 1) ~= 0.0
        scores(j + 1) = exp(scores(j + 1) - peak);
      end
      total = total + scores(j + 1);
    end
    if total > 0.0
      for j = 0:(length - 1)
        scores(j + 1) = scores(j + 1) / total;
      end
    end
    for k = 0:(depth - 1)
      weighted = 0.0;
      for j = 0:(length - 1)
        weighted = weighted + scores(j + 1) * values((i * length + j) * depth + k + 1);
      end
      result(i * depth + k + 1) = weighted;
    end
  end
end
