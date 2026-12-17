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

function result = accelerator_matrix_oneplus_function(data, operation)
% Apply one plus softplus to each element.
% data[m,n] -> result[m,n].
  if nargin == 1
    operation = 'oneplus';
  end
  switch operation
    case 'oneplus'
      assert(ndims(data) <= 2 && ~isempty(data));
      m = size(data, 1);
      n = size(data, 2);
      result = zeros(m, n);
      for i = 0:(m - 1)
        for j = 0:(n - 1)
          value = data(i + 1, j + 1);
          answer = (1.0 + log((1.0 + exp((-abs(value))))));
          if value > 0.0
            answer = answer + value;
          end
          result(i + 1, j + 1) = answer;
        end
      end
    case 'cosh'
      assert(ndims(data) <= 2 && ~isempty(data));
      m = size(data, 1);
      n = size(data, 2);
      result = zeros(m, n);
      for i = 0:(m - 1)
        for j = 0:(n - 1)
          value = data(i + 1, j + 1);
          answer = cosh(value);
          result(i + 1, j + 1) = answer;
        end
      end
    case 'sinh'
      assert(ndims(data) <= 2 && ~isempty(data));
      m = size(data, 1);
      n = size(data, 2);
      result = zeros(m, n);
      for i = 0:(m - 1)
        for j = 0:(n - 1)
          value = data(i + 1, j + 1);
          answer = sinh(value);
          result(i + 1, j + 1) = answer;
        end
      end
    case 'tanh'
      assert(ndims(data) <= 2 && ~isempty(data));
      m = size(data, 1);
      n = size(data, 2);
      result = zeros(m, n);
      for i = 0:(m - 1)
        for j = 0:(n - 1)
          value = data(i + 1, j + 1);
          answer = tanh(value);
          result(i + 1, j + 1) = answer;
        end
      end
    case 'exponentiator'
      assert(ndims(data) <= 2 && ~isempty(data));
      m = size(data, 1);
      n = size(data, 2);
      result = zeros(m, n);
      for i = 0:(m - 1)
        for j = 0:(n - 1)
          value = data(i + 1, j + 1);
          answer = exp(value);
          result(i + 1, j + 1) = answer;
        end
      end
    case 'logarithm'
      assert(ndims(data) <= 2 && ~isempty(data));
      m = size(data, 1);
      n = size(data, 2);
      result = zeros(m, n);
      for i = 0:(m - 1)
        for j = 0:(n - 1)
          value = data(i + 1, j + 1);
          assert(value > 0.0, 'matrix_logarithm_function: invalid input');
          answer = log(value);
          result(i + 1, j + 1) = answer;
        end
      end
    otherwise
      error('Unknown math operation');
  end
end
