///////////////////////////////////////////////////////////////////////////////////
//                                            __ _      _     _                  //
//                                           / _(_)    | |   | |                 //
//                __ _ _   _  ___  ___ _ __ | |_ _  ___| | __| |                 //
//               / _` | | | |/ _ \/ _ \ '_ \|  _| |/ _ \ |/ _` |                 //
//              | (_| | |_| |  __/  __/ | | | | | |  __/ | (_| |                 //
//               \__, |\__,_|\___|\___|_| |_|_| |_|\___|_|\__,_|                 //
//                  | |                                                          //
//                  |_|                                                          //
//                                                                               //
//                                                                               //
//              PU-NTM                                                           //
//              Numerical accelerator model                                      //
//                                                                               //
///////////////////////////////////////////////////////////////////////////////////

///////////////////////////////////////////////////////////////////////////////////
//                                                                               //
// Copyright (c) 2020-2024 by the author(s)                                      //
//                                                                               //
// Permission is hereby granted, free of charge, to any person obtaining a copy  //
// of this software and associated documentation files (the "Software"), to deal //
// in the Software without restriction, including without limitation the rights  //
// to use, copy, modify, merge, publish, distribute, sublicense, and/or sell     //
// copies of the Software, and to permit persons to whom the Software is         //
// furnished to do so, subject to the following conditions:                      //
//                                                                               //
// The above copyright notice and this permission notice shall be included in    //
// all copies or substantial portions of the Software.                           //
//                                                                               //
// THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR    //
// IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,      //
// FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE   //
// AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER        //
// LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, //
// OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN     //
// THE SOFTWARE.                                                                 //
//                                                                               //
// ============================================================================= //
// Author(s):                                                                    //
//   Paco Reina Campo <pacoreinacampo@queenfield.tech>                           //
//                                                                               //
///////////////////////////////////////////////////////////////////////////////////

package inputs

// Embed input tokens with bias.
// weights[n,d], data[m,n], bias[d] -> result[m,d].
func AcceleratorInputsVector(n int, d int, m int, weights []float64, data []float64, bias []float64) []float64 {
	if n <= 0 || d <= 0 || m <= 0 || len(weights) != n*d || len(data) != m*n || len(bias) != d {
		panic("Invalid inputs_vector dimensions")
	}
	result := make([]float64, m*d)
	for i := 0; i < m; i++ {
		for j := 0; j < d; j++ {
			result[i*d+j] = bias[j]
			for k := 0; k < n; k++ {
				result[i*d+j] = result[i*d+j] + (data[i*n+k] * weights[k*d+j])
			}
		}
	}
	return result
}

// PU-NTM frame in row-major order. Dimensions follow SIZE_L, X, R, W, M, S as applicable.
// weights[length,inputs], bias[length], data[inputs] -> result[length].
func AcceleratorInputsVectorFrame(length int, inputs int, weights []float64, bias []float64,
	data []float64) []float64 {
	if length <= 0 || inputs <= 0 || len(weights) != length*inputs || len(bias) != length ||
		len(data) != inputs {
		panic("Invalid frame dimensions")
	}
	result := make([]float64, length)
	for j := 0; j < length; j++ {
		z := 0.0
		for k := 0; k < inputs; k++ {
			z = z + weights[j*inputs+k]*data[k]
		}
		result[j] = z + bias[j]
	}
	return result
}
