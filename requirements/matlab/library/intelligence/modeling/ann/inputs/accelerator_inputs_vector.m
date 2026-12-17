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

function result = accelerator_inputs_vector(weights, data, bias)
  if nargin == 1 && isstruct(weights)
    frame = weights;
    result = accelerator_inputs_vector_frame( ...
        frame.length, ...
        frame.inputs, ...
        frame.weights, ...
        frame.bias, ...
        frame.data);
    return;
  end
% Embed input tokens with bias.
% weights[n,d], data[m,n], bias[d] -> result[m,d].
  assert(ndims(weights) <= 2 && ~isempty(weights));
  n = size(weights, 1);
  d = size(weights, 2);
  assert(ndims(data) <= 2 && ~isempty(data));
  m = size(data, 1);
  assert(size(data, 2) == n);
  assert(isvector(bias) && ~isempty(bias));
  bias = bias(:);
  assert(size(bias, 1) == d);
  result = zeros(m, d);
  for i = 0:(m - 1)
    for j = 0:(d - 1)
      result(i + 1, j + 1) = bias(j + 1);
      for k = 0:(n - 1)
        result(i + 1, j + 1) = result(i + 1, j + 1) + (data(i + 1, k + 1) * weights(k + 1, j + 1));
      end
    end
  end
end

% Pass one structure with the fields in the frame signature and flat row-major vectors.
% PU-NTM frame in row-major order. Dimensions follow SIZE_L, X, R, W, M, S as applicable.
% weights[length,inputs], bias[length], data[inputs] -> result[length].
function result = accelerator_inputs_vector_frame(length, inputs, weights, bias, data)
  assert(~(length <= 0 || length ~= fix(length) || inputs <= 0 || inputs ~= fix(inputs) || ...
      numel(weights) ~= length * inputs || numel(bias) ~= length || numel(data) ~= inputs));
  result = zeros(1, length);
  for j = 0:(length - 1)
    z = 0.0;
    for k = 0:(inputs - 1)
      z = z + weights(j * inputs + k + 1) * data(k + 1);
    end
    result(j + 1) = z + bias(j + 1);
  end
end
