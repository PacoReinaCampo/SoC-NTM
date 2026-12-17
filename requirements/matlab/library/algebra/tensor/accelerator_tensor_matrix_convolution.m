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

function result = accelerator_tensor_matrix_convolution(weights, data)
% Sum causal tensor and matrix convolutions over depth.
% weights[b,m,n], data[b,m] -> result[b,m].
  assert(ndims(weights) <= 3 && ~isempty(weights));
  b = size(weights, 1);
  m = size(weights, 2);
  n = size(weights, 3);
  assert(ndims(data) <= 2 && ~isempty(data));
  assert(size(data, 1) == b);
  assert(size(data, 2) == m);
  result = zeros(b, m);
  for i = 0:(b - 1)
    for j = 0:(m - 1)
      total = 0.0;
      for k = 0:(n - 1)
        for l = 0:((i + 1) - 1)
          for u = 0:((j + 1) - 1)
            for v = 0:((k + 1) - 1)
              total = total + (weights(l + 1, u + 1, v + 1) * data((i - l) + 1, (j - u) + 1));
            end
          end
        end
      end
      result(i + 1, j + 1) = total;
    end
  end
end
