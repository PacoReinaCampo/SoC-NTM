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

function result = accelerator_trained_top(keys, memory, projection, direct, hidden, bias)
% Read external memory and project controller output with learned bias.
% keys[h,n], memory[m,n], projection[p,h,n], direct[p,d], hidden[d], bias[p] -> result[p].
  assert(ndims(keys) <= 2 && ~isempty(keys));
  h = size(keys, 1);
  n = size(keys, 2);
  assert(ndims(memory) <= 2 && ~isempty(memory));
  m = size(memory, 1);
  assert(size(memory, 2) == n);
  assert(ndims(projection) <= 3 && ~isempty(projection));
  p = size(projection, 1);
  assert(size(projection, 2) == h);
  assert(size(projection, 3) == n);
  assert(ndims(direct) <= 2 && ~isempty(direct));
  assert(size(direct, 1) == p);
  d = size(direct, 2);
  assert(isvector(hidden) && ~isempty(hidden));
  hidden = hidden(:);
  assert(size(hidden, 1) == d);
  assert(isvector(bias) && ~isempty(bias));
  bias = bias(:);
  assert(size(bias, 1) == p);
  reads = zeros(h, n);
  scores = zeros(m, 1);
  result = zeros(p, 1);
  for i = 0:(h - 1)
    for j = 0:(m - 1)
      dot = 0.0;
      for k = 0:(n - 1)
        dot = dot + (keys(i + 1, k + 1) * memory(j + 1, k + 1));
      end
      scores(j + 1) = (dot / sqrt(double(n)));
    end
    peak = scores(0 + 1);
    for j = 0:(m - 1)
      if scores(j + 1) > peak
        peak = scores(j + 1);
      end
    end
    total = 0.0;
    for j = 0:(m - 1)
      scores(j + 1) = exp((scores(j + 1) - peak));
      total = total + scores(j + 1);
    end
    for j = 0:(m - 1)
      for k = 0:(n - 1)
        reads(i + 1, k + 1) = reads(i + 1, k + 1) + ((scores(j + 1) / total) * memory(j + 1, k + 1));
      end
    end
  end
  for i = 0:(p - 1)
    for j = 0:(h - 1)
      for k = 0:(n - 1)
        result(i + 1) = result(i + 1) + (projection(i + 1, j + 1, k + 1) * reads(j + 1, k + 1));
      end
    end
    for j = 0:(d - 1)
      result(i + 1) = result(i + 1) + (direct(i + 1, j + 1) * hidden(j + 1));
    end
  end
  for i = 0:(p - 1)
    result(i + 1) = result(i + 1) + bias(i + 1);
  end
end
