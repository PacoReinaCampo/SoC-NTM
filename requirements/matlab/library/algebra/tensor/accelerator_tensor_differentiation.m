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

function result = accelerator_tensor_differentiation(data, step0, step1, step2, axis)
% Backward difference with zero initial sample.
% data[b,m,n], step0, step1, step2, axis -> result[b,m,n].
  assert(ndims(data) <= 3 && ~isempty(data));
  b = size(data, 1);
  m = size(data, 2);
  n = size(data, 3);
  assert(isscalar(step0));
  assert(isscalar(step1));
  assert(isscalar(step2));
  assert(isscalar(axis) && axis >= 0 && axis == floor(axis));
  result = zeros(b, m, n);
  assert(axis < 3, 'tensor_differentiation: invalid input');
  for i = 0:(b - 1)
    for j = 0:(m - 1)
      for k = 0:(n - 1)
        if axis == 0
          assert(step0 ~= 0.0, 'tensor_differentiation: invalid input');
          if i > 0
            result(i + 1, j + 1, k + 1) = ((data(i + 1, j + 1, k + 1) - data((i - 1) + 1, j + 1, k + 1)) / step0);
          end
        end
        if axis == 1
          assert(step1 ~= 0.0, 'tensor_differentiation: invalid input');
          if j > 0
            result(i + 1, j + 1, k + 1) = ((data(i + 1, j + 1, k + 1) - data(i + 1, (j - 1) + 1, k + 1)) / step1);
          end
        end
        if axis == 2
          assert(step2 ~= 0.0, 'tensor_differentiation: invalid input');
          if k > 0
            result(i + 1, j + 1, k + 1) = ((data(i + 1, j + 1, k + 1) - data(i + 1, j + 1, (k - 1) + 1)) / step2);
          end
        end
      end
    end
  end
end
