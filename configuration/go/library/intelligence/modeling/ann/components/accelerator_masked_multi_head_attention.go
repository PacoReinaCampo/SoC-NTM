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

package components

import "math"

// Scaled dot-product attention per head with additive mask.
// keys[h,p,n], queries[h,m,n], values[h,p,d], mask[m,p] -> result[h,m,d].
func AcceleratorMaskedMultiHeadAttention(h int, p int, n int, m int, d int, keys []float64, queries []float64, values []float64, mask []float64) []float64 {
	if h <= 0 || p <= 0 || n <= 0 || m <= 0 || d <= 0 || len(keys) != h*p*n || len(queries) != h*m*n || len(values) != h*p*d || len(mask) != m*p {
		panic("Invalid masked_multi_head_attention dimensions")
	}
	scores := make([]float64, p)
	result := make([]float64, h*m*d)
	var peak float64
	var total float64
	var dot float64
	var weighted float64
	for z := 0; z < h; z++ {
		for i := 0; i < m; i++ {
			for j := 0; j < p; j++ {
				dot = 0.0
				for k := 0; k < n; k++ {
					dot = dot + (queries[(z*m+i)*n+k] * keys[(z*p+j)*n+k])
				}
				scores[j] = ((dot / math.Sqrt(float64(n))) + mask[i*p+j])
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
			for k := 0; k < d; k++ {
				weighted = 0.0
				for j := 0; j < p; j++ {
					weighted = weighted + (scores[j] * values[(z*p+j)*d+k])
				}
				result[(z*m+i)*d+k] = (weighted / total)
			}
		}
	}
	return result
}

// PU-NTM frame in row-major order. Dimensions follow SIZE_L, X, R, W, M, S as applicable.
// weights[length,heads,depth], keys[heads,length,width], values[heads,length,depth],
// queries[heads,width], mask[length] -> result[length].
func AcceleratorMaskedMultiHeadAttentionFrame(length int, heads int, width int, depth int,
	weights []float64, keys []float64, values []float64, queries []float64, mask []float64) []float64 {
	if length <= 0 || heads <= 0 || width <= 0 || depth <= 0 ||
		len(weights) != length*heads*depth || len(keys) != heads*length*width ||
		len(values) != heads*length*depth || len(queries) != heads*width || len(mask) != length {
		panic("Invalid frame dimensions")
	}
	scores := make([]float64, length)
	attended := make([]float64, heads*depth)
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
			if mask[j] != 0.0 {
				if active == 0.0 || scores[j] > peak {
					peak = scores[j]
				}
				active = 1.0
			}
		}
		total := 0.0
		for j := 0; j < length; j++ {
			if mask[j] == 0.0 {
				scores[j] = 0.0
			}
			if mask[j] != 0.0 {
				scores[j] = math.Exp(scores[j] - peak)
			}
			total = total + scores[j]
		}
		if total > 0.0 {
			for j := 0; j < length; j++ {
				scores[j] = scores[j] / total
			}
		}
		for k := 0; k < depth; k++ {
			weighted := 0.0
			for j := 0; j < length; j++ {
				weighted = weighted + scores[j]*values[(i*length+j)*depth+k]
			}
			attended[i*depth+k] = weighted
		}
	}
	for j := 0; j < length; j++ {
		z := 0.0
		for k := 0; k < heads*depth; k++ {
			z = z + weights[j*heads*depth+k]*attended[k]
		}
		result[j] = z
	}
	return result
}
