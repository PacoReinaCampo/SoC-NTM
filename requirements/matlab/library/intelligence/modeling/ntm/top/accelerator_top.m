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

function result = accelerator_top(keys, memory, projection, direct, hidden)
  if nargin == 1 && isstruct(keys)
    frame = keys;
    result = accelerator_top_frame( ...
        frame.inputs, ...
        frame.outputs, ...
        frame.slots, ...
        frame.width, ...
        frame.neurons, ...
        frame.heads, ...
        frame.weights, ...
        frame.keys, ...
        frame.recurrent, ...
        frame.projection, ...
        frame.decoder, ...
        frame.bias, ...
        frame.data, ...
        frame.readout, ...
        frame.direct);
    return;
  end
% Read external memory and project controller output.
% keys[h,n], memory[m,n], projection[p,h,n], direct[p,d], hidden[d] -> result[p].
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
end

% Pass one structure with the fields in the frame signature and flat row-major vectors.
% PU-NTM frame. Use flat row-major arrays and extents from 1 to 4.
% Pass X, Y, N, W, L, R sizes and the W, K, U, V, D, B, X, P, Q input streams.
% Return Y after the two updates of model_top. Each call starts from reset.
% weights[neurons * inputs], keys[heads * neurons * width], recurrent[neurons * neurons],
% projection[neurons * 2 * width], decoder[heads * neurons * (slots + width + 3)],
% bias[neurons], data[inputs], readout[heads * outputs * width], direct[outputs * neurons] ->
% result[outputs].
function result = accelerator_top_frame(inputs, outputs, slots, width, neurons, heads, weights, ...
    keys, recurrent, projection, decoder, bias, data, readout, direct)
  assert(~(inputs > 4 || inputs <= 0 || inputs ~= fix(inputs) || outputs > 4 || outputs <= 0 || ...
      outputs ~= fix(outputs) || slots > 4 || slots <= 0 || slots ~= fix(slots) || width > 4 || ...
      width <= 0 || width ~= fix(width) || neurons > 4 || neurons <= 0 || neurons ~= fix(neurons) || ...
      heads > 4 || heads <= 0 || heads ~= fix(heads) || numel(weights) ~= neurons * inputs || ...
      numel(keys) ~= heads * neurons * width || numel(recurrent) ~= neurons * neurons || ...
      numel(projection) ~= neurons * 2 * width || ...
      numel(decoder) ~= heads * neurons * (slots + width + 3) || numel(bias) ~= neurons || ...
      numel(data) ~= inputs || numel(readout) ~= heads * outputs * width || ...
      numel(direct) ~= outputs * neurons));
  hidden = zeros(1, neurons);
  following = zeros(1, neurons);
  xi = zeros(1, 2 * width);
  rho = zeros(1, heads * (slots + width + 3));
  memory = zeros(1, slots * width);
  reads = zeros(1, heads * width);
  attention = zeros(1, heads * slots);
  result = zeros(1, outputs);
  % SIZE_T_IN = 3. Reset is followed by two controller steps on the same input.
  for l = 0:(neurons - 1)
    hidden(l + 1) = 0.0;
  end
  for j = 0:(slots * width - 1)
    memory(j + 1) = 0.0;
  end
  for j = 0:(heads * slots - 1)
    attention(j + 1) = 0.0;
  end
  for step = 0:(2 - 1)
    % XI packs the add vector followed by the erase vector. RHO is head-major.
    for s = 0:(2 * width - 1)
      xiSum = 0.0;
      for l = 0:(neurons - 1)
        xiSum = xiSum + projection(l * 2 * width + s + 1) * hidden(l + 1);
      end
      xi(s + 1) = xiSum;
    end
    for i = 0:(heads - 1)
      for t = 0:(slots + width + 3 - 1)
        rhoSum = 0.0;
        for l = 0:(neurons - 1)
          rhoSum = rhoSum + decoder((i * neurons + l) * (slots + width + 3) + t + 1) * hidden(l + 1);
        end
        rho(i * (slots + width + 3) + t + 1) = rhoSum;
      end
    end
    % All heads use the previous weights. Apply every erase term before adding.
    for j = 0:(slots - 1)
      for k = 0:(width - 1)
        mask = 1.0;
        addition = 0.0;
        for i = 0:(heads - 1)
          mask = mask - attention(i * slots + j + 1) * xi(width + k + 1);
          addition = addition + attention(i * slots + j + 1) * xi(k + 1);
        end
        memory(j * width + k + 1) = memory(j * width + k + 1) * mask + addition;
      end
    end
    for i = 0:(heads - 1)
      for k = 0:(width - 1)
        readSum = 0.0;
        for j = 0:(slots - 1)
          readSum = readSum + attention(i * slots + j + 1) * memory(j * width + k + 1);
        end
        reads(i * width + k + 1) = readSum;
      end
    end
    % Only the first address is consumed. At reset RHO is zero, so gamma is zero
    % and the normalized weights are uniform regardless of the initial memory.
    if step == 0
      for j = 0:(heads * slots - 1)
        attention(j + 1) = 1.0 / slots;
      end
    end
    % Compute every row from the same previous hidden vector.
    for l = 0:(neurons - 1)
      activation = bias(l + 1);
      for x = 0:(inputs - 1)
        activation = activation + weights(l * inputs + x + 1) * data(x + 1);
      end
      for i = 0:(heads - 1)
        for k = 0:(width - 1)
          activation = activation + keys((i * neurons + l) * width + k + 1) * reads(i * width + k + 1);
        end
        for t = 0:(slots + width + 3 - 1)
          activation = activation + decoder((i * neurons + l) * (slots + width + 3) + t + 1) * rho(i * (slots + width + 3) + t + 1);
        end
      end
      for s = 0:(2 * width - 1)
        activation = activation + projection(l * 2 * width + s + 1) * xi(s + 1);
      end
      for t = 0:(neurons - 1)
        activation = activation + recurrent(l * neurons + t + 1) * hidden(t + 1);
      end
      decay = exp(-abs(activation));
      following(l + 1) = 1.0 / (1.0 + decay);
      if activation < 0.0
        following(l + 1) = decay / (1.0 + decay);
      end
    end
    for l = 0:(neurons - 1)
      hidden(l + 1) = following(l + 1);
    end
  end
  % P has axes R,Y,W. Q has axes Y,L.
  for y = 0:(outputs - 1)
    projected = 0.0;
    for l = 0:(neurons - 1)
      projected = projected + direct(y * neurons + l + 1) * hidden(l + 1);
    end
    for i = 0:(heads - 1)
      for k = 0:(width - 1)
        projected = projected + readout((i * outputs + y) * width + k + 1) * reads(i * width + k + 1);
      end
    end
    result(y + 1) = projected;
  end
end
