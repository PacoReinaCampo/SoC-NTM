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

function result = accelerator_lstm(weights, recurrent, bias, previous, hidden, data)
  if nargin == 1 && isstruct(weights)
    frame = weights;
    result = accelerator_lstm_frame( ...
        frame.length, ...
        frame.inputs, ...
        frame.heads, ...
        frame.width, ...
        frame.depth, ...
        frame.channels, ...
        frame.mode, ...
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
        frame.hidden, ...
        frame.previous);
    return;
  end
% Standard LSTM step with candidate, input, forget and output rows.
% weights[4,m,n], recurrent[4,m,m], bias[4,m], previous[m], hidden[m], data[n] -> result[m].
  assert(ndims(weights) <= 3 && ~isempty(weights));
  assert(size(weights, 1) == 4);
  m = size(weights, 2);
  n = size(weights, 3);
  assert(ndims(recurrent) <= 3 && ~isempty(recurrent));
  assert(size(recurrent, 1) == 4);
  assert(size(recurrent, 2) == m);
  assert(size(recurrent, 3) == m);
  assert(ndims(bias) <= 2 && ~isempty(bias));
  assert(size(bias, 1) == 4);
  assert(size(bias, 2) == m);
  assert(isvector(previous) && ~isempty(previous));
  previous = previous(:);
  assert(size(previous, 1) == m);
  assert(isvector(hidden) && ~isempty(hidden));
  hidden = hidden(:);
  assert(size(hidden, 1) == m);
  assert(isvector(data) && ~isempty(data));
  data = data(:);
  assert(size(data, 1) == n);
  gates = zeros(4, 1);
  result = zeros(m, 1);
  for i = 0:(m - 1)
    for z = 0:(4 - 1)
      value = bias(z + 1, i + 1);
      for j = 0:(n - 1)
        value = value + (weights(z + 1, i + 1, j + 1) * data(j + 1));
      end
      for j = 0:(m - 1)
        value = value + (recurrent(z + 1, i + 1, j + 1) * hidden(j + 1));
      end
      if z == 0
        gates(z + 1) = tanh(value);
      else
        gates(z + 1) = (0.5 + (0.5 * tanh((value * 0.5))));
      end
    end
    cell = ((gates(2 + 1) * previous(i + 1)) + (gates(1 + 1) * gates(0 + 1)));
    result(i + 1) = (gates(3 + 1) * tanh(cell));
  end
end

% Pass one structure with the fields in the frame signature and flat row-major vectors.
% PU-NTM frame in row-major order. Dimensions follow SIZE_L, X, R, W, M, S as applicable.
% weights[length,inputs], keys[heads,length,width], values[heads,length,depth],
% recurrent[length,length], projection[length,channels], bias[length], data[inputs],
% queries[heads,width], rho[heads,depth], xi[channels], hidden[length], previous[length] ->
% result[2 * length].
% Mode 0 selects standard products and mode 1 selects causal convolution.
% Pass zero previous cells after reset or resize. The result contains H followed by the new cells.
function result = accelerator_lstm_frame(length, inputs, heads, width, depth, channels, mode, ...
    weights, keys, values, recurrent, projection, bias, data, queries, rho, xi, hidden, previous)
  assert(~(length <= 0 || length ~= fix(length) || inputs <= 0 || inputs ~= fix(inputs) || heads <= 0 || ...
      heads ~= fix(heads) || width <= 0 || width ~= fix(width) || depth <= 0 || depth ~= fix(depth) || ...
      channels <= 0 || channels ~= fix(channels) || mode < 0 || mode > 1 || mode ~= fix(mode) || ...
      numel(weights) ~= length * inputs || numel(keys) ~= heads * length * width || ...
      numel(values) ~= heads * length * depth || numel(recurrent) ~= length * length || ...
      numel(projection) ~= length * channels || numel(bias) ~= length || numel(data) ~= inputs || ...
      numel(queries) ~= heads * width || numel(rho) ~= heads * depth || numel(xi) ~= channels || ...
      numel(hidden) ~= length || numel(previous) ~= length));
  result = zeros(1, 2 * length);
  for j = 0:(length - 1)
    z = bias(j + 1);
    if mode == 0
      for k = 0:(inputs - 1)
        z = z + weights(j * inputs + k + 1) * data(k + 1);
      end
      for i = 0:(heads - 1)
        for k = 0:(width - 1)
          z = z + keys((i * length + j) * width + k + 1) * queries(i * width + k + 1);
        end
      end
      for i = 0:(heads - 1)
        for k = 0:(depth - 1)
          z = z + values((i * length + j) * depth + k + 1) * rho(i * depth + k + 1);
        end
      end
      for k = 0:(channels - 1)
        z = z + projection(j * channels + k + 1) * xi(k + 1);
      end
      for k = 0:(length - 1)
        z = z + recurrent(j * length + k + 1) * hidden(k + 1);
      end
    end
    if mode == 1
      % Causal convolution along the position and head axes.
      for t = 0:(j + 1 - 1)
        if j - t < inputs
          for k = 0:(inputs - 1)
            z = z + weights(t * inputs + k + 1) * data(j - t + 1);
          end
        end
      end
      for i = 0:(heads - 1)
        for g = 0:(i + 1 - 1)
          for t = 0:(j + 1 - 1)
            if j - t < width
              for k = 0:(width - 1)
                z = z + keys((g * length + t) * width + k + 1) * queries((i - g) * width + j - t + 1);
              end
            end
          end
        end
      end
      for i = 0:(heads - 1)
        for g = 0:(i + 1 - 1)
          for t = 0:(j + 1 - 1)
            if j - t < depth
              for k = 0:(depth - 1)
                z = z + values((g * length + t) * depth + k + 1) * rho((i - g) * depth + j - t + 1);
              end
            end
          end
        end
      end
      for t = 0:(j + 1 - 1)
        if j - t < channels
          for k = 0:(channels - 1)
            z = z + projection(t * channels + k + 1) * xi(j - t + 1);
          end
        end
      end
      for t = 0:(j + 1 - 1)
        for k = 0:(length - 1)
          z = z + recurrent(t * length + k + 1) * hidden(j - t + 1);
        end
      end
    end
    gate = 0.0;
    if z >= 0.0
      gate = 1.0 / (1.0 + exp(-z));
    end
    if z < 0.0
      gate = exp(z) / (1.0 + exp(z));
    end
    result(length + j + 1) = gate * previous(j + 1) + gate * tanh(z);
    result(j + 1) = gate * tanh(result(length + j + 1));
  end
end
