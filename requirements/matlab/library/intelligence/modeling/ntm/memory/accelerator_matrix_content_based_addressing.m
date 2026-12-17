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

function result = accelerator_matrix_content_based_addressing(keys, strength, memory)
% Stream the normalized exponential of strength-scaled cosine scores.
% keys[h,n], strength[h], memory[m,n] -> result[h,m].
  assert(ndims(keys) <= 2 && ~isempty(keys));
  h = size(keys, 1);
  n = size(keys, 2);
  assert(isvector(strength) && ~isempty(strength));
  strength = strength(:);
  assert(size(strength, 1) == h);
  assert(ndims(memory) <= 2 && ~isempty(memory));
  m = size(memory, 1);
  assert(size(memory, 2) == n);
  scores = zeros(m, 1);
  result = zeros(h, m);
  peak = 0.0;
  total = 0.0;
  for z = 0:(h - 1)
    for i = 0:(m - 1)
      dot = 0.0;
      aa = 0.0;
      bb = 0.0;
      for j = 0:(n - 1)
        dot = dot + (keys(z + 1, j + 1) * memory(i + 1, j + 1));
        aa = aa + (keys(z + 1, j + 1) * keys(z + 1, j + 1));
        bb = bb + (memory(i + 1, j + 1) * memory(i + 1, j + 1));
      end
      scores(i + 1) = 0.0;
      if (aa > 0.0 && bb > 0.0)
        scores(i + 1) = strength(z + 1) * (dot / (sqrt(aa) * sqrt(bb)));
      end
    end
    for i = 0:(m - 1)
      if total == 0.0
        peak = scores(i + 1);
      end
      if scores(i + 1) > peak
        total = total * exp((peak - scores(i + 1)));
        peak = scores(i + 1);
      end
      scores(i + 1) = exp((scores(i + 1) - peak));
      total = total + scores(i + 1);
      result(z + 1, i + 1) = scores(i + 1) / total;
    end
  end
end
