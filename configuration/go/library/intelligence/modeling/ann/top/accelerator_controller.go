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

package top

import "math"

// Cross attention with residual feed-forward block and output projection.
// data[m,n], context[p,n], first[n,h], bias1[h], second[h,n], bias2[n], projection[n,d] -> result[m,d].
func AcceleratorController(m int, n int, p int, h int, d int, data []float64, context []float64, first []float64, bias1 []float64, second []float64, bias2 []float64, projection []float64) []float64 {
	if m <= 0 || n <= 0 || p <= 0 || h <= 0 || d <= 0 || len(data) != m*n || len(context) != p*n || len(first) != n*h || len(bias1) != h || len(second) != h*n || len(bias2) != n || len(projection) != n*d {
		panic("Invalid controller dimensions")
	}
	scores := make([]float64, p)
	attended := make([]float64, m*n)
	hidden := make([]float64, h)
	layer := make([]float64, m*n)
	result := make([]float64, m*d)
	var peak float64
	var total float64
	var dot float64
	var weighted float64
	for i := 0; i < m; i++ {
		for j := 0; j < p; j++ {
			dot = 0.0
			for k := 0; k < n; k++ {
				dot = dot + (data[i*n+k] * context[j*n+k])
			}
			scores[j] = (dot / math.Sqrt(float64(n)))
		}
		peak = scores[0]
		for j := 0; j < p; j++ {
			if scores[j] > peak {
				peak = scores[j]
			}
		}
		total = 0.0
		for j := 0; j < p; j++ {
			scores[j] = math.Exp((scores[j] - peak))
			total = total + scores[j]
		}
		for k := 0; k < n; k++ {
			weighted = 0.0
			for j := 0; j < p; j++ {
				weighted = weighted + (scores[j] * context[j*n+k])
			}
			attended[i*n+k] = (data[i*n+k] + (weighted / total))
		}
	}
	for i := 0; i < m; i++ {
		for j := 0; j < h; j++ {
			hidden[j] = bias1[j]
			for k := 0; k < n; k++ {
				hidden[j] = hidden[j] + (attended[i*n+k] * first[k*h+j])
			}
			if hidden[j] < 0.0 {
				hidden[j] = 0.0
			}
		}
		for j := 0; j < n; j++ {
			layer[i*n+j] = (attended[i*n+j] + bias2[j])
			for k := 0; k < h; k++ {
				layer[i*n+j] = layer[i*n+j] + (hidden[k] * second[k*n+j])
			}
		}
	}
	for i := 0; i < m; i++ {
		for j := 0; j < d; j++ {
			for k := 0; k < n; k++ {
				result[i*d+j] = result[i*d+j] + (layer[i*n+k] * projection[k*d+j])
			}
		}
	}
	return result
}

// PU-NTM frame in row-major order. Dimensions follow SIZE_L, X, R, W, M, S as applicable.
// weights[length,inputs], keys[heads,length,width], values[heads,length,depth],
// recurrent[length,length], projection[length,channels], bias[length], data[inputs],
// queries[heads,width], rho[heads,depth], xi[channels], hidden[length] -> result[length].
func AcceleratorControllerFrame(length int, inputs int, heads int, width int, depth int,
	channels int, weights []float64, keys []float64, values []float64, recurrent []float64,
	projection []float64, bias []float64, data []float64, queries []float64, rho []float64,
	xi []float64, hidden []float64) []float64 {
	if length <= 0 || inputs <= 0 || heads <= 0 || width <= 0 || depth <= 0 || channels <= 0 ||
		len(weights) != length*inputs || len(keys) != heads*length*width ||
		len(values) != heads*length*depth || len(recurrent) != length*length ||
		len(projection) != length*channels || len(bias) != length || len(data) != inputs ||
		len(queries) != heads*width || len(rho) != heads*depth || len(xi) != channels ||
		len(hidden) != length {
		panic("Invalid frame dimensions")
	}
	scores := make([]float64, length)
	result := make([]float64, length)
	// Normalize each head over positions. Excluded positions keep zero weight.
	for i := 0; i < heads; i++ {
		peak := 0.0
		active := 0.0
		for j := 0; j < length; j++ {
			score := 0.0
			for k := 0; k < width; k++ {
				score = score + keys[(i*length+j)*width+k]*queries[i*width+k]
			}
			scores[j] = score / math.Sqrt(float64(width))
			if active == 0.0 || scores[j] > peak {
				peak = scores[j]
			}
			active = 1.0
		}
		total := 0.0
		for j := 0; j < length; j++ {
			scores[j] = math.Exp(scores[j] - peak)
			total = total + scores[j]
		}
		if total > 0.0 {
			for j := 0; j < length; j++ {
				scores[j] = scores[j] / total
			}
		}
		for j := 0; j < length; j++ {
			for k := 0; k < depth; k++ {
				result[j] = result[j] + scores[j]*(values[(i*length+j)*depth+k]*rho[i*depth+k])
			}
		}
	}
	for j := 0; j < length; j++ {
		z := bias[j]
		for k := 0; k < inputs; k++ {
			z = z + weights[j*inputs+k]*data[k]
		}
		for k := 0; k < length; k++ {
			z = z + recurrent[j*length+k]*hidden[k]
		}
		for k := 0; k < channels; k++ {
			z = z + projection[j*channels+k]*xi[k]
		}
		z = z + result[j]
		gate := 0.0
		if z >= 0.0 {
			gate = 1.0 / (1.0 + math.Exp(-z))
		}
		if z < 0.0 {
			gate = math.Exp(z) / (1.0 + math.Exp(z))
		}
		result[j] = gate
	}
	return result
}
