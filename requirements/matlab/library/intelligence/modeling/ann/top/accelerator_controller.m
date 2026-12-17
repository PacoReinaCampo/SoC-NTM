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

function result = accelerator_controller(data, context, first, bias1, second, bias2, projection)
  if nargin == 1 && isstruct(data)
    frame = data;
    result = accelerator_controller_frame( ...
        frame.length, ...
        frame.inputs, ...
        frame.heads, ...
        frame.width, ...
        frame.depth, ...
        frame.channels, ...
        frame.weights, ...
        frame.keys, ...
        frame.values, ...
        frame.recurrent, ...
        frame.projection, ...
        frame.bias, ...
        frame.data, ...
        frame.queries, ...
        frame.rho, ...
        frame.xi, ...
        frame.hidden);
    return;
  end
% Cross attention with residual feed-forward block and output projection.
% data[m,n], context[p,n], first[n,h], bias1[h], second[h,n], bias2[n], projection[n,d] -> result[m,d].
  assert(ndims(data) <= 2 && ~isempty(data));
  m = size(data, 1);
  n = size(data, 2);
  assert(ndims(context) <= 2 && ~isempty(context));
  p = size(context, 1);
  assert(size(context, 2) == n);
  assert(ndims(first) <= 2 && ~isempty(first));
  assert(size(first, 1) == n);
  h = size(first, 2);
  assert(isvector(bias1) && ~isempty(bias1));
  bias1 = bias1(:);
  assert(size(bias1, 1) == h);
  assert(ndims(second) <= 2 && ~isempty(second));
  assert(size(second, 1) == h);
  assert(size(second, 2) == n);
  assert(isvector(bias2) && ~isempty(bias2));
  bias2 = bias2(:);
  assert(size(bias2, 1) == n);
  assert(ndims(projection) <= 2 && ~isempty(projection));
  assert(size(projection, 1) == n);
  d = size(projection, 2);
  scores = zeros(p, 1);
  attended = zeros(m, n);
  hidden = zeros(h, 1);
  layer = zeros(m, n);
  result = zeros(m, d);
  for i = 0:(m - 1)
    for j = 0:(p - 1)
      dot = 0.0;
      for k = 0:(n - 1)
        dot = dot + (data(i + 1, k + 1) * context(j + 1, k + 1));
      end
      scores(j + 1) = (dot / sqrt(double(n)));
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
    for k = 0:(n - 1)
      weighted = 0.0;
      for j = 0:(p - 1)
        weighted = weighted + (scores(j + 1) * context(j + 1, k + 1));
      end
      attended(i + 1, k + 1) = (data(i + 1, k + 1) + (weighted / total));
    end
  end
  for i = 0:(m - 1)
    for j = 0:(h - 1)
      hidden(j + 1) = bias1(j + 1);
      for k = 0:(n - 1)
        hidden(j + 1) = hidden(j + 1) + (attended(i + 1, k + 1) * first(k + 1, j + 1));
      end
      if hidden(j + 1) < 0.0
        hidden(j + 1) = 0.0;
      end
    end
    for j = 0:(n - 1)
      layer(i + 1, j + 1) = (attended(i + 1, j + 1) + bias2(j + 1));
      for k = 0:(h - 1)
        layer(i + 1, j + 1) = layer(i + 1, j + 1) + (hidden(k + 1) * second(k + 1, j + 1));
      end
    end
  end
  for i = 0:(m - 1)
    for j = 0:(d - 1)
      for k = 0:(n - 1)
        result(i + 1, j + 1) = result(i + 1, j + 1) + (layer(i + 1, k + 1) * projection(k + 1, j + 1));
      end
    end
  end
end

% Pass one structure with the fields in the frame signature and flat row-major vectors.
% PU-NTM frame in row-major order. Dimensions follow SIZE_L, X, R, W, M, S as applicable.
% weights[length,inputs], keys[heads,length,width], values[heads,length,depth],
% recurrent[length,length], projection[length,channels], bias[length], data[inputs],
% queries[heads,width], rho[heads,depth], xi[channels], hidden[length] -> result[length].
function result = accelerator_controller_frame(length, inputs, heads, width, depth, channels, ...
    weights, keys, values, recurrent, projection, bias, data, queries, rho, xi, hidden)
  assert(~(length <= 0 || length ~= fix(length) || inputs <= 0 || inputs ~= fix(inputs) || heads <= 0 || ...
      heads ~= fix(heads) || width <= 0 || width ~= fix(width) || depth <= 0 || depth ~= fix(depth) || ...
      channels <= 0 || channels ~= fix(channels) || numel(weights) ~= length * inputs || ...
      numel(keys) ~= heads * length * width || numel(values) ~= heads * length * depth || ...
      numel(recurrent) ~= length * length || numel(projection) ~= length * channels || ...
      numel(bias) ~= length || numel(data) ~= inputs || numel(queries) ~= heads * width || ...
      numel(rho) ~= heads * depth || numel(xi) ~= channels || numel(hidden) ~= length));
  scores = zeros(1, length);
  result = zeros(1, length);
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
      if active == 0.0 || scores(j + 1) > peak
        peak = scores(j + 1);
      end
      active = 1.0;
    end
    total = 0.0;
    for j = 0:(length - 1)
      scores(j + 1) = exp(scores(j + 1) - peak);
      total = total + scores(j + 1);
    end
    if total > 0.0
      for j = 0:(length - 1)
        scores(j + 1) = scores(j + 1) / total;
      end
    end
    for j = 0:(length - 1)
      for k = 0:(depth - 1)
        result(j + 1) = result(j + 1) + scores(j + 1) * (values((i * length + j) * depth + k + 1) * rho(i * depth + k + 1));
      end
    end
  end
  for j = 0:(length - 1)
    z = bias(j + 1);
    for k = 0:(inputs - 1)
      z = z + weights(j * inputs + k + 1) * data(k + 1);
    end
    for k = 0:(length - 1)
      z = z + recurrent(j * length + k + 1) * hidden(k + 1);
    end
    for k = 0:(channels - 1)
      z = z + projection(j * channels + k + 1) * xi(k + 1);
    end
    z = z + result(j + 1);
    gate = 0.0;
    if z >= 0.0
      gate = 1.0 / (1.0 + exp(-z));
    end
    if z < 0.0
      gate = exp(z) / (1.0 + exp(z));
    end
    result(j + 1) = gate;
  end
end
