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

function accelerator_scalar_oneplus_function_test()
  addpath(fullfile(fileparts(mfilename('fullpath')), '../../../library/math/scalar'), '-begin');
  actual = accelerator_scalar_oneplus_function(0.5);
  expected = 1.9740769841801067;
  assert(isequal(size(actual), size(expected)));
  assert(all(abs(actual(:) - expected(:)) < 1e-10));
  actual = accelerator_scalar_oneplus_function(0.5, 'cosh');
  expected = 1.1276259652063807;
  assert(isequal(size(actual), size(expected)));
  assert(all(abs(actual(:) - expected(:)) < 1e-10));
  actual = accelerator_scalar_oneplus_function(0.5, 'sinh');
  expected = 0.5210953054937474;
  assert(isequal(size(actual), size(expected)));
  assert(all(abs(actual(:) - expected(:)) < 1e-10));
  actual = accelerator_scalar_oneplus_function(0.5, 'tanh');
  expected = 0.46211715726000974;
  assert(isequal(size(actual), size(expected)));
  assert(all(abs(actual(:) - expected(:)) < 1e-10));
  actual = accelerator_scalar_oneplus_function(0.5, 'exponentiator');
  expected = 1.6487212707001282;
  assert(isequal(size(actual), size(expected)));
  assert(all(abs(actual(:) - expected(:)) < 1e-10));
  actual = accelerator_scalar_oneplus_function(0.5, 'logarithm');
  expected = -0.6931471805599453;
  assert(isequal(size(actual), size(expected)));
  assert(all(abs(actual(:) - expected(:)) < 1e-10));
end
