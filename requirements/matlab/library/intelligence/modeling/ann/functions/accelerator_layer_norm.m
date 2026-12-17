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

function result = accelerator_layer_norm(data, gain, bias)
  if nargin == 1 && isstruct(data)
    frame = data;
    result = accelerator_layer_norm_frame( ...
        frame.length, ...
        frame.bias, ...
        frame.xi, ...
        frame.hidden);
    return;
  end
% Normalize each token and apply learned scale and bias.
% data[m,n], gain[n], bias[n] -> result[m,n].
  assert(ndims(data) <= 2 && ~isempty(data));
  m = size(data, 1);
  n = size(data, 2);
  assert(isvector(gain) && ~isempty(gain));
  gain = gain(:);
  assert(size(gain, 1) == n);
  assert(isvector(bias) && ~isempty(bias));
  bias = bias(:);
  assert(size(bias, 1) == n);
  result = zeros(m, n);
  for i = 0:(m - 1)
    total = 0.0;
    for j = 0:(n - 1)
      total = total + data(i + 1, j + 1);
    end
    mean = (total / double(n));
    variance = 0.0;
    for j = 0:(n - 1)
      diff = (data(i + 1, j + 1) - mean);
      variance = variance + (diff * diff);
    end
    scale = sqrt(((variance / double(n)) + 1e-05));
    for j = 0:(n - 1)
      result(i + 1, j + 1) = ((((data(i + 1, j + 1) - mean) / scale) * gain(j + 1)) + bias(j + 1));
    end
  end
end

% Pass one structure with the fields in the frame signature and flat row-major vectors.
% PU-NTM frame in row-major order. Dimensions follow SIZE_L, X, R, W, M, S as applicable.
% bias[length], xi[length], hidden[length] -> result[length].
function result = accelerator_layer_norm_frame(length, bias, xi, hidden)
  assert(~(length <= 0 || length ~= fix(length) || numel(bias) ~= length || numel(xi) ~= length || ...
      numel(hidden) ~= length));
  result = zeros(1, length);
  mean = 0.0;
  for j = 0:(length - 1)
    mean = mean + hidden(j + 1);
  end
  mean = mean / length;
  variance = 0.0;
  for j = 0:(length - 1)
    diff = hidden(j + 1) - mean;
    variance = variance + diff * diff;
  end
  scale = 1.0 / sqrt(variance / length + 0.00001);
  for j = 0:(length - 1)
    result(j + 1) = (hidden(j + 1) - mean) * scale * xi(j + 1) + bias(j + 1);
  end
end
