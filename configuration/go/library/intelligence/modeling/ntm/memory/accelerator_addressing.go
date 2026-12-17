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

package memory

import "math"

// Interpolate, apply the causal shift and normalize each head.
// keys[n], strength, gate, shift[m], gamma, memory[m,n], previous[m] -> result[m].
func AcceleratorAddressing(n int, m int, keys []float64, strength float64, gate float64, shift []float64, gamma float64, memory []float64, previous []float64) []float64 {
	if n <= 0 || m <= 0 || len(keys) != n || len(shift) != m || len(memory) != m*n || len(previous) != m {
		panic("Invalid addressing dimensions")
	}
	scores := make([]float64, m)
	lookup := make([]float64, m)
	result := make([]float64, m)
	var peak float64
	var total float64
	var dot float64
	var aa float64
	var bb float64
	var shifted float64
	peak = 0.0
	total = 0.0
	for i := 0; i < m; i++ {
		dot = 0.0
		aa = 0.0
		bb = 0.0
		for j := 0; j < n; j++ {
			dot = dot + (keys[j] * memory[(i)*n+j])
			aa = aa + (keys[j] * keys[j])
			bb = bb + (memory[(i)*n+j] * memory[(i)*n+j])
		}
		scores[i] = 0.0
		if aa > 0.0 && bb > 0.0 {
			scores[i] = strength * (dot / (math.Sqrt(aa) * math.Sqrt(bb)))
		}
	}
	for i := 0; i < m; i++ {
		if total == 0.0 {
			peak = scores[i]
		}
		if scores[i] > peak {
			total = total * math.Exp((peak - scores[i]))
			peak = scores[i]
		}
		scores[i] = math.Exp((scores[i] - peak))
		total = total + scores[i]
		lookup[i] = ((gate * scores[i]) / total) + ((1.0 - gate) * previous[i])
	}
	if !(gamma >= 0.0) {
		panic("addressing")
	}
	total = 0.0
	for i := 0; i < m; i++ {
		shifted = 0.0
		for j := 0; j < (i + 1); j++ {
			shifted = shifted + (lookup[j] * shift[(i-j)])
		}
		if gamma == 0.0 {
			result[i] = 1.0
		} else {
			if !(shifted >= 0.0) {
				panic("addressing")
			}
			if shifted > 0.0 {
				result[i] = math.Exp((gamma * math.Log(shifted)))
			}
		}
		total = total + result[i]
	}
	if total > 0.0 {
		for i := 0; i < m; i++ {
			result[i] = result[i] / total
		}
	}
	return result
}

// PU-NTM frame. Use flat row-major arrays and extents from 1 to 4.
// Pass N, W, R sizes. Each head has its own shift and previous weights.
// Use nonnegative gates, weights, shifts and exponents. Gamma zero resets a head.
// keys[heads * width], strength[heads], gate[heads], shift[heads * slots], gamma[heads],
// memory[slots * width], previous[heads * slots] -> result[heads * slots].
func AcceleratorAddressingFrame(slots int, width int, heads int, keys []float64,
	strength []float64, gate []float64, shift []float64, gamma []float64, memory []float64,
	previous []float64) []float64 {
	if slots > 4 || slots <= 0 || width > 4 || width <= 0 || heads > 4 || heads <= 0 ||
		len(keys) != heads*width || len(strength) != heads || len(gate) != heads ||
		len(shift) != heads*slots || len(gamma) != heads || len(memory) != slots*width ||
		len(previous) != heads*slots {
		panic("Invalid frame dimensions")
	}
	scores := make([]float64, slots)
	mixed := make([]float64, slots)
	result := make([]float64, heads*slots)
	// Carry the prefix denominator across heads as in function_matrix_softmax.
	peak := 0.0
	total := 0.0
	for i := 0; i < heads; i++ {
		for j := 0; j < slots; j++ {
			dot := 0.0
			keyNorm := 0.0
			rowNorm := 0.0
			for k := 0; k < width; k++ {
				keyValue := keys[i*width+k]
				cellValue := memory[j*width+k]
				dot = dot + keyValue*cellValue
				keyNorm = keyNorm + keyValue*keyValue
				rowNorm = rowNorm + cellValue*cellValue
			}
			scores[j] = 0.0
			if keyNorm > 0.0 && rowNorm > 0.0 {
				scores[j] = strength[i] * (dot / (math.Sqrt(keyNorm) * math.Sqrt(rowNorm)))
			}
		}
		for j := 0; j < slots; j++ {
			if total == 0.0 {
				peak = scores[j]
			}
			if scores[j] > peak {
				total = total * math.Exp(peak-scores[j])
				peak = scores[j]
			}
			scores[j] = math.Exp(scores[j] - peak)
			total = total + scores[j]
			mixed[j] = gate[i]*(scores[j]/total) + (1.0-gate[i])*previous[i*slots+j]
		}
		// The HDL convolution truncates each sum at the current memory location.
		weightSum := 0.0
		for j := 0; j < slots; j++ {
			shifted := 0.0
			for t := 0; t < j+1; t++ {
				shifted = shifted + mixed[t]*shift[i*slots+j-t]
			}
			result[i*slots+j] = 0.0
			if gamma[i] == 0.0 {
				result[i*slots+j] = 1.0
			}
			if gamma[i] > 0.0 && shifted > 0.0 {
				result[i*slots+j] = math.Exp(gamma[i] * math.Log(shifted))
			}
			weightSum = weightSum + result[i*slots+j]
		}
		if weightSum > 0.0 {
			for j := 0; j < slots; j++ {
				result[i*slots+j] = result[i*slots+j] / weightSum
			}
		}
	}
	return result
}
