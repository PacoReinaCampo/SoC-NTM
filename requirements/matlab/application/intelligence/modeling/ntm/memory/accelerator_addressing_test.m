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

function accelerator_addressing_test()
  addpath(fullfile(fileparts(mfilename('fullpath')), '../../../../../library/intelligence/modeling/ntm/memory'), '-begin');
  actual = accelerator_addressing(permute(reshape([0.375, 0.75], [1 2]), [2 1]), 0.5, 0.5, permute(reshape([0.75, 0.25], [1 2]), [2 1]), 1.25, permute(reshape([0.125, 0.5, 0.875, 0.375], [2 2]), [2 1]), permute(reshape([0.25, 0.625], [1 2]), [2 1]));
  expected = permute(reshape([0.4401839684682953, 0.5598160315317047], [1 2]), [2 1]);
  assert(isequal(size(actual), size(expected)));
  assert(all(abs(actual(:) - expected(:)) < 1e-10));

  % PU-NTM reset case.
  frame.slots = 2;
  frame.width = 1;
  frame.heads = 1;
  frame.keys = [0.375];
  frame.strength = [0.0];
  frame.gate = [0.25];
  frame.shift = [0.375, 0.125];
  frame.gamma = [0.0];
  frame.memory = [0.25, 0.125];
  frame.previous = [0.375, 0.375];
  actual = accelerator_addressing(frame);
  expected = [0.5, 0.5];
  assert(isequal(size(actual), size(expected)));
  assert(all(abs(actual - expected) < 1e-10));

  % PU-NTM asymmetric multi-head case.
  frame.slots = 3;
  frame.width = 2;
  frame.heads = 2;
  frame.keys = [0.25, 0.25, 0.375, 0.0];
  frame.strength = [0.25, 0.125];
  frame.gate = [0.5, 0.5];
  frame.shift = [0.0, 0.25, 0.5, 0.0, 0.5, 0.0];
  frame.gamma = [1.0, 1.25];
  frame.memory = [0.375, 0.125, 0.375, 0.5, 0.5, 0.0];
  frame.previous = [0.375, 0.0, 0.0, 0.25, 0.375, 0.25];
  actual = accelerator_addressing(frame);
  expected = [0.0, 0.29691404641046865, 0.7030859535895313, 0.0, 0.4551059056587813, 0.5448940943412186];
  assert(isequal(size(actual), size(expected)));
  assert(all(abs(actual - expected) < 1e-10));
end
