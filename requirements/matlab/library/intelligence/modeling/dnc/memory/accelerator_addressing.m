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

function result = accelerator_addressing(keys, strength, memory, usage, allocation_gate, write_gate)
% Combine content addressing with usage-based write allocation.
% keys[n], strength, memory[m,n], usage[m], allocation_gate, write_gate -> result[m].
  assert(isvector(keys) && ~isempty(keys));
  keys = keys(:);
  n = size(keys, 1);
  assert(isscalar(strength));
  assert(ndims(memory) <= 2 && ~isempty(memory));
  m = size(memory, 1);
  assert(size(memory, 2) == n);
  assert(isvector(usage) && ~isempty(usage));
  usage = usage(:);
  assert(size(usage, 1) == m);
  assert(isscalar(allocation_gate));
  assert(isscalar(write_gate));
  scores = zeros(m, 1);
  lookup = zeros(m, 1);
  order = zeros(m, 1);
  result = zeros(m, 1);
  for i = 0:(m - 1)
    dot = 0.0;
    aa = 0.0;
    bb = 0.0;
    for j = 0:(n - 1)
      dot = dot + (keys(j + 1) * memory(i + 1, j + 1));
      aa = aa + (keys(j + 1) * keys(j + 1));
      bb = bb + (memory(i + 1, j + 1) * memory(i + 1, j + 1));
    end
    scores(i + 1) = ((strength * dot) / (sqrt((aa * bb)) + 1e-08));
  end
  peak = scores(0 + 1);
  for i = 0:(m - 1)
    if scores(i + 1) > peak
      peak = scores(i + 1);
    end
  end
  total = 0.0;
  for i = 0:(m - 1)
    scores(i + 1) = exp((scores(i + 1) - peak));
    total = total + scores(i + 1);
  end
  for i = 0:(m - 1)
    lookup(i + 1) = (scores(i + 1) / total);
  end
  for i = 0:(m - 1)
    position = 0;
    for j = 0:(m - 1)
      if (usage(j + 1) < usage(i + 1) || (usage(j + 1) == usage(i + 1) && j < i))
        position = position + 1;
      end
    end
    order(position + 1) = i;
  end
  prefix = 1.0;
  for i = 0:(m - 1)
    slot = order(i + 1);
    result(slot + 1) = ((1.0 - usage(slot + 1)) * prefix);
    prefix = prefix * usage(slot + 1);
  end
  for i = 0:(m - 1)
    result(i + 1) = (write_gate * ((allocation_gate * result(i + 1)) + ((1.0 - allocation_gate) * lookup(i + 1))));
  end
end
