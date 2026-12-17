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

function accelerator_fnn_test()
  addpath(fullfile(fileparts(mfilename('fullpath')), '../../../../../../library/intelligence/modeling/ann/controller/fnn'), '-begin');
  actual = accelerator_fnn(permute(reshape([0.625, 0.125, 0.5, 0.875], [2 2]), [2 1]), permute(reshape([0.75, 0.25], [1 2]), [2 1]), permute(reshape([0.875, 0.375, 0.75, 0.25], [2 2]), [2 1]), permute(reshape([0.125, 0.5], [1 2]), [2 1]), permute(reshape([0.25, 0.625, 0.125, 0.5], [2 2]), [2 1]));
  expected = permute(reshape([1.8125, 1.1640625, 1.595703125, 1.080078125], [2 2]), [2 1]);
  assert(isequal(size(actual), size(expected)));
  assert(all(abs(actual(:) - expected(:)) < 1e-10));

  % Two-position PU-NTM frame with standard products.
  frame.length = 2;
  frame.inputs = 2;
  frame.heads = 1;
  frame.width = 1;
  frame.depth = 2;
  frame.channels = 2;
  frame.mode = 0;
  frame.weights = [1.0, 0.5, -0.5, 1.0];
  frame.keys = [1.0, -1.0];
  frame.values = [1.0, 0.0, 0.0, 1.0];
  frame.recurrent = [0.0, 1.0, 1.0, 0.0];
  frame.projection = [0.5, 0.0, 0.0, 0.25];
  frame.bias = [1.0, 1.0];
  frame.data = [0.5, -0.25];
  frame.queries = [0.5];
  frame.rho = [1.0, -1.0];
  frame.xi = [1.0, -1.0];
  frame.hidden = [0.25, -0.5];
  actual = accelerator_fnn(frame);
  expected = [0.9465966702001758, 0.2689414213699951];
  assert(isequal(size(actual), size(expected)));
  assert(all(abs(actual - expected) < 1e-10));

  % Two-position PU-NTM frame with causal convolution.
  frame.length = 2;
  frame.inputs = 2;
  frame.heads = 1;
  frame.width = 1;
  frame.depth = 2;
  frame.channels = 2;
  frame.mode = 1;
  frame.weights = [1.0, 0.5, -0.5, 1.0];
  frame.keys = [1.0, -1.0];
  frame.values = [1.0, 0.0, 0.0, 1.0];
  frame.recurrent = [0.0, 1.0, 1.0, 0.0];
  frame.projection = [0.5, 0.0, 0.0, 0.25];
  frame.bias = [1.0, 1.0];
  frame.data = [0.5, -0.25];
  frame.queries = [0.5];
  frame.rho = [1.0, -1.0];
  frame.xi = [1.0, -1.0];
  frame.hidden = [0.25, -0.5];
  actual = accelerator_fnn(frame);
  expected = [0.9820137900379085, 0.46879062662624377];
  assert(isequal(size(actual), size(expected)));
  assert(all(abs(actual - expected) < 1e-10));
end
