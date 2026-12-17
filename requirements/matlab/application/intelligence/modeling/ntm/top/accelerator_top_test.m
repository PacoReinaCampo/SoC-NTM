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

function accelerator_top_test()
  addpath(fullfile(fileparts(mfilename('fullpath')), '../../../../../library/intelligence/modeling/ntm/top'), '-begin');
  actual = accelerator_top(permute(reshape([0.75, 0.25, 0.625, 0.125], [2 2]), [2 1]), permute(reshape([0.875, 0.375, 0.75, 0.25], [2 2]), [2 1]), permute(reshape([0.125, 0.5, 0.875, 0.375, 0.75, 0.25, 0.625, 0.125], [2 2 2]), [3 2 1]), permute(reshape([0.25, 0.625, 0.125, 0.5], [2 2]), [2 1]), permute(reshape([0.375, 0.75], [1 2]), [2 1]));
  expected = permute(reshape([1.6527512663613795, 1.6605634716932394], [1 2]), [2 1]);
  assert(isequal(size(actual), size(expected)));
  assert(all(abs(actual(:) - expected(:)) < 1e-10));

  % PU-NTM reset case.
  frame.inputs = 1;
  frame.outputs = 1;
  frame.slots = 1;
  frame.width = 1;
  frame.neurons = 1;
  frame.heads = 1;
  frame.weights = [0.0];
  frame.keys = [0.0];
  frame.recurrent = [0.0];
  frame.projection = [1.0, 1.0];
  frame.decoder = [0.0, 0.0, 0.0, 0.0, 0.0];
  frame.bias = [0.0];
  frame.data = [0.0];
  frame.readout = [1.0];
  frame.direct = [0.0];
  actual = accelerator_top(frame);
  expected = [0.5];
  assert(isequal(size(actual), size(expected)));
  assert(all(abs(actual - expected) < 1e-10));

  % PU-NTM asymmetric multi-head case.
  frame.inputs = 2;
  frame.outputs = 1;
  frame.slots = 2;
  frame.width = 1;
  frame.neurons = 2;
  frame.heads = 2;
  frame.weights = [0.25, 0.375, -0.125, 0.5];
  frame.keys = [-0.25, -0.25, -0.5, 0.25];
  frame.recurrent = [-0.375, 0.125, 0.25, 0.25];
  frame.projection = [0.25, 0.5, -0.375, -0.125];
  frame.decoder = [-0.25, -0.125, -0.125, 0.0, 0.125, 0.0, -0.375, -0.125, 0.0, -0.5, 0.375, 0.0, 0.5, 0.5, -0.125, -0.25, 0.25, 0.25, -0.25, 0.125, 0.0, -0.125, -0.125, -0.125];
  frame.bias = [-0.25, -0.25];
  frame.data = [0.125, -0.25];
  frame.readout = [0.125, 0.375];
  frame.direct = [0.125, 0.0];
  actual = accelerator_top(frame);
  expected = [0.04124624017575229];
  assert(isequal(size(actual), size(expected)));
  assert(all(abs(actual - expected) < 1e-10));
end
