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

function accelerator_masked_multi_head_attention_test()
  addpath(fullfile(fileparts(mfilename('fullpath')), '../../../../../library/intelligence/modeling/ann/components'), '-begin');
  actual = accelerator_masked_multi_head_attention(permute(reshape([0.75, 0.25, 0.625, 0.125, 0.5, 0.875, 0.375, 0.75], [2 2 2]), [3 2 1]), permute(reshape([0.875, 0.375, 0.75, 0.25, 0.625, 0.125, 0.5, 0.875], [2 2 2]), [3 2 1]), permute(reshape([0.125, 0.5, 0.875, 0.375, 0.75, 0.25, 0.625, 0.125], [2 2 2]), [3 2 1]), permute(reshape([-2.0, -5.0, -1.0, -4.0], [2 2]), [2 1]));
  expected = permute(reshape([0.15700760535837743, 0.49466539910693713, 0.15769158004650088, 0.49455140332558317, 0.7444350848367475, 0.24443508483674753, 0.7447215390913907, 0.24472153909139074], [2 2 2]), [3 2 1]);
  assert(isequal(size(actual), size(expected)));
  assert(all(abs(actual(:) - expected(:)) < 1e-10));

  % Two-position PU-NTM frame.
  frame.length = 2;
  frame.heads = 1;
  frame.width = 1;
  frame.depth = 2;
  frame.weights = [1.0, 0.5, -0.5, 1.0];
  frame.keys = [1.0, -1.0];
  frame.values = [1.0, 0.0, 0.0, 1.0];
  frame.queries = [0.5];
  frame.mask = [1.0, 1.0];
  actual = accelerator_masked_multi_head_attention(frame);
  expected = [0.8655292893150024, -0.09658786794500734];
  assert(isequal(size(actual), size(expected)));
  assert(all(abs(actual - expected) < 1e-10));

  % Two-position PU-NTM frame with all positions masked.
  frame.length = 2;
  frame.heads = 1;
  frame.width = 1;
  frame.depth = 2;
  frame.weights = [1.0, 0.5, -0.5, 1.0];
  frame.keys = [1.0, -1.0];
  frame.values = [1.0, 0.0, 0.0, 1.0];
  frame.queries = [0.75];
  frame.mask = [0.0, 0.0];
  actual = accelerator_masked_multi_head_attention(frame);
  expected = [0.0, 0.0];
  assert(isequal(size(actual), size(expected)));
  assert(all(abs(actual - expected) < 1e-10));
end
