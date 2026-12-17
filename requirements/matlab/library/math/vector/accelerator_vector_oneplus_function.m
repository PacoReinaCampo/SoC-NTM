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

function result = accelerator_vector_oneplus_function(data, operation)
% Apply one plus softplus to each element.
% data[n] -> result[n].
  if nargin == 1
    operation = 'oneplus';
  end
  switch operation
    case 'oneplus'
      assert(isvector(data) && ~isempty(data));
      data = data(:);
      n = size(data, 1);
      result = zeros(n, 1);
      for i = 0:(n - 1)
        value = data(i + 1);
        answer = (1.0 + log((1.0 + exp((-abs(value))))));
        if value > 0.0
          answer = answer + value;
        end
        result(i + 1) = answer;
      end
    case 'cosh'
      assert(isvector(data) && ~isempty(data));
      data = data(:);
      n = size(data, 1);
      result = zeros(n, 1);
      for i = 0:(n - 1)
        value = data(i + 1);
        answer = cosh(value);
        result(i + 1) = answer;
      end
    case 'sinh'
      assert(isvector(data) && ~isempty(data));
      data = data(:);
      n = size(data, 1);
      result = zeros(n, 1);
      for i = 0:(n - 1)
        value = data(i + 1);
        answer = sinh(value);
        result(i + 1) = answer;
      end
    case 'tanh'
      assert(isvector(data) && ~isempty(data));
      data = data(:);
      n = size(data, 1);
      result = zeros(n, 1);
      for i = 0:(n - 1)
        value = data(i + 1);
        answer = tanh(value);
        result(i + 1) = answer;
      end
    case 'exponentiator'
      assert(isvector(data) && ~isempty(data));
      data = data(:);
      n = size(data, 1);
      result = zeros(n, 1);
      for i = 0:(n - 1)
        value = data(i + 1);
        answer = exp(value);
        result(i + 1) = answer;
      end
    case 'logarithm'
      assert(isvector(data) && ~isempty(data));
      data = data(:);
      n = size(data, 1);
      result = zeros(n, 1);
      for i = 0:(n - 1)
        value = data(i + 1);
        assert(value > 0.0, 'vector_logarithm_function: invalid input');
        answer = log(value);
        result(i + 1) = answer;
      end
    otherwise
      error('Unknown math operation');
  end
end
