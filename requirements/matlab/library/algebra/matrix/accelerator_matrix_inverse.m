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

function result = accelerator_matrix_inverse(data)
% Gauss-Jordan inverse with partial pivoting.
% data[n,n] -> result[n,n].
  assert(ndims(data) <= 2 && ~isempty(data));
  n = size(data, 1);
  assert(size(data, 2) == n);
  work = zeros(n, n);
  result = zeros(n, n);
  for i = 0:(n - 1)
    for j = 0:(n - 1)
      work(i + 1, j + 1) = data(i + 1, j + 1);
    end
    result(i + 1, i + 1) = 1.0;
  end
  for i = 0:(n - 1)
    pivot = i;
    for j = (i + 1):(n - 1)
      if abs(work(j + 1, i + 1)) > abs(work(pivot + 1, i + 1))
        pivot = j;
      end
    end
    divisor = work(pivot + 1, i + 1);
    assert(divisor ~= 0.0, 'matrix_inverse: invalid input');
    for k = 0:(n - 1)
      swap = work(i + 1, k + 1);
      work(i + 1, k + 1) = work(pivot + 1, k + 1);
      work(pivot + 1, k + 1) = swap;
      swap = result(i + 1, k + 1);
      result(i + 1, k + 1) = result(pivot + 1, k + 1);
      result(pivot + 1, k + 1) = swap;
      work(i + 1, k + 1) = work(i + 1, k + 1) / divisor;
      result(i + 1, k + 1) = result(i + 1, k + 1) / divisor;
    end
    for j = 0:(n - 1)
      if j ~= i
        factor = work(j + 1, i + 1);
        for k = 0:(n - 1)
          work(j + 1, k + 1) = work(j + 1, k + 1) - (factor * work(i + 1, k + 1));
          result(j + 1, k + 1) = result(j + 1, k + 1) - (factor * result(i + 1, k + 1));
        end
      end
    end
  end
end
