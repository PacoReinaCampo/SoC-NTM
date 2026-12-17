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

function result = accelerator_controller(weights, recurrent, bias, previous, hidden, data)
% Convolutional LSTM step with candidate, input, forget and output rows.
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
        value = value + (weights(z + 1, i + 1, j + 1) * data(mod(((i + n) - j), n) + 1));
      end
      for j = 0:(m - 1)
        value = value + (recurrent(z + 1, i + 1, j + 1) * hidden(mod(((i + m) - j), m) + 1));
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
