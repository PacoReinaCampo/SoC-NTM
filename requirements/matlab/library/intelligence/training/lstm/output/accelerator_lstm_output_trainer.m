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

function result = accelerator_lstm_output_trainer(features, upstream, cell, outputs)
% Accumulate output gradients for joint weights using concatenated features and a bias column.
% features[t,n], upstream[t,m], cell[t,m], outputs[t,m] -> result[m,n].
  assert(ndims(features) <= 2 && ~isempty(features));
  t = size(features, 1);
  n = size(features, 2);
  assert(ndims(upstream) <= 2 && ~isempty(upstream));
  assert(size(upstream, 1) == t);
  m = size(upstream, 2);
  assert(ndims(cell) <= 2 && ~isempty(cell));
  assert(size(cell, 1) == t);
  assert(size(cell, 2) == m);
  assert(ndims(outputs) <= 2 && ~isempty(outputs));
  assert(size(outputs, 1) == t);
  assert(size(outputs, 2) == m);
  result = zeros(m, n);
  for i = 0:(m - 1)
    for j = 0:(n - 1)
      total = 0.0;
      for z = 0:(t - 1)
        delta = (((upstream(z + 1, i + 1) * tanh(cell(z + 1, i + 1))) * outputs(z + 1, i + 1)) * (1.0 - outputs(z + 1, i + 1)));
        total = total + (delta * features(z + 1, j + 1));
      end
      result(i + 1, j + 1) = total;
    end
  end
end
