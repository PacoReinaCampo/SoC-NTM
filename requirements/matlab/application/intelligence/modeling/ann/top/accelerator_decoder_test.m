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

function accelerator_decoder_test()
  addpath(fullfile(fileparts(mfilename('fullpath')), '../../../../../library/intelligence/modeling/ann/top'), '-begin');
  actual = accelerator_decoder(permute(reshape([0.625, 0.125, 0.5, 0.875], [2 2]), [2 1]), permute(reshape([0.75, 0.25, 0.625, 0.125], [2 2]), [2 1]), permute(reshape([0.875, 0.375, 0.75, 0.25], [2 2]), [2 1]), permute(reshape([0.125, 0.5], [1 2]), [2 1]), permute(reshape([0.25, 0.625, 0.125, 0.5], [2 2]), [2 1]), permute(reshape([0.375, 0.75], [1 2]), [2 1]));
  expected = permute(reshape([2.2013160959508995, 2.5448602452282527, 2.2097321960526215, 3.652385891703585], [2 2]), [2 1]);
  assert(isequal(size(actual), size(expected)));
  assert(all(abs(actual(:) - expected(:)) < 1e-10));

  % Two-position PU-NTM frame.
  frame.length = 2;
  frame.inputs = 2;
  frame.heads = 1;
  frame.width = 1;
  frame.depth = 2;
  frame.channels = 2;
  frame.weights = [1.0, 0.5, -0.5, 1.0];
  frame.keys = [1.0, -1.0];
  frame.values = [1.0, 0.0, 0.0, 1.0];
  frame.recurrent = [0.0, 1.0, 1.0, 0.0];
  frame.projection = [0.5, 0.0, 0.0, 0.25];
  frame.data = [0.5, -0.25];
  frame.queries = [0.5];
  frame.rho = [1.0, -1.0];
  frame.xi = [1.0, -1.0];
  frame.hidden = [0.25, -0.5];
  frame.mask = [1.0, 1.0];
  actual = accelerator_decoder(frame);
  expected = [0.7513935786809519, 0.3167081425530559];
  assert(isequal(size(actual), size(expected)));
  assert(all(abs(actual - expected) < 1e-10));

  % Two-position PU-NTM frame with all positions masked.
  frame.length = 2;
  frame.inputs = 2;
  frame.heads = 1;
  frame.width = 1;
  frame.depth = 2;
  frame.channels = 2;
  frame.weights = [1.0, 0.5, -0.5, 1.0];
  frame.keys = [1.0, -1.0];
  frame.values = [1.0, 0.0, 0.0, 1.0];
  frame.recurrent = [0.0, 1.0, 1.0, 0.0];
  frame.projection = [0.5, 0.0, 0.0, 0.25];
  frame.data = [0.75, -0.25];
  frame.queries = [0.75];
  frame.rho = [1.0, -1.0];
  frame.xi = [1.0, -1.0];
  frame.hidden = [0.25, -0.5];
  frame.mask = [0.0, 0.0];
  actual = accelerator_decoder(frame);
  expected = [0.6513548646660543, 0.34864513533394575];
  assert(isequal(size(actual), size(expected)));
  assert(all(abs(actual - expected) < 1e-10));
end
