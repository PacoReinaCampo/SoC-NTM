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

// Read external memory and project controller output.
// keys[h,n], memory[m,n], projection[p,h,n], direct[p,d], hidden[d] -> result[p].
func AcceleratorTop(h int, n int, m int, p int, d int, keys []float64, memory []float64, projection []float64, direct []float64, hidden []float64) []float64 {
	if h <= 0 || n <= 0 || m <= 0 || p <= 0 || d <= 0 || len(keys) != h*n || len(memory) != m*n || len(projection) != p*h*n || len(direct) != p*d || len(hidden) != d {
		panic("Invalid top dimensions")
	}
	reads := make([]float64, h*n)
	scores := make([]float64, m)
	result := make([]float64, p)
	var peak float64
	var total float64
	var dot float64
	for i := 0; i < h; i++ {
		for j := 0; j < m; j++ {
			dot = 0.0
			for k := 0; k < n; k++ {
				dot = dot + (keys[i*n+k] * memory[j*n+k])
			}
			scores[j] = (dot / math.Sqrt(float64(n)))
		}
		peak = scores[0]
		for j := 0; j < m; j++ {
			if scores[j] > peak {
				peak = scores[j]
			}
		}
		total = 0.0
		for j := 0; j < m; j++ {
			scores[j] = math.Exp((scores[j] - peak))
			total = total + scores[j]
		}
		for j := 0; j < m; j++ {
			for k := 0; k < n; k++ {
				reads[i*n+k] = reads[i*n+k] + ((scores[j] / total) * memory[j*n+k])
			}
		}
	}
	for i := 0; i < p; i++ {
		for j := 0; j < h; j++ {
			for k := 0; k < n; k++ {
				result[i] = result[i] + (projection[(i*h+j)*n+k] * reads[j*n+k])
			}
		}
		for j := 0; j < d; j++ {
			result[i] = result[i] + (direct[i*d+j] * hidden[j])
		}
	}
	return result
}

// PU-NTM frame. Use flat row-major arrays and extents from 1 to 4.
// Pass X, Y, N, W, L, R sizes and the W, K, U, V, D, B, X, P, Q input streams.
// Return Y after the two updates of model_top. Each call starts from reset.
// weights[neurons * inputs], keys[heads * neurons * width], recurrent[neurons * neurons],
// projection[neurons * 2 * width], decoder[heads * neurons * (slots + width + 3)],
// bias[neurons], data[inputs], readout[heads * outputs * width], direct[outputs * neurons] ->
// result[outputs].
func AcceleratorTopFrame(inputs int, outputs int, slots int, width int, neurons int, heads int,
	weights []float64, keys []float64, recurrent []float64, projection []float64,
	decoder []float64, bias []float64, data []float64, readout []float64, direct []float64) []float64 {
	if inputs > 4 || inputs <= 0 || outputs > 4 || outputs <= 0 || slots > 4 || slots <= 0 ||
		width > 4 || width <= 0 || neurons > 4 || neurons <= 0 || heads > 4 || heads <= 0 ||
		len(weights) != neurons*inputs || len(keys) != heads*neurons*width ||
		len(recurrent) != neurons*neurons || len(projection) != neurons*2*width ||
		len(decoder) != heads*neurons*(slots+width+3) || len(bias) != neurons ||
		len(data) != inputs || len(readout) != heads*outputs*width ||
		len(direct) != outputs*neurons {
		panic("Invalid frame dimensions")
	}
	hidden := make([]float64, neurons)
	following := make([]float64, neurons)
	xi := make([]float64, 2*width)
	rho := make([]float64, heads*(slots+width+3))
	memory := make([]float64, slots*width)
	reads := make([]float64, heads*width)
	attention := make([]float64, heads*slots)
	result := make([]float64, outputs)
	// SIZE_T_IN = 3. Reset is followed by two controller steps on the same input.
	for l := 0; l < neurons; l++ {
		hidden[l] = 0.0
	}
	for j := 0; j < slots*width; j++ {
		memory[j] = 0.0
	}
	for j := 0; j < heads*slots; j++ {
		attention[j] = 0.0
	}
	for step := 0; step < 2; step++ {
		// XI packs the add vector followed by the erase vector. RHO is head-major.
		for s := 0; s < 2*width; s++ {
			xiSum := 0.0
			for l := 0; l < neurons; l++ {
				xiSum = xiSum + projection[l*2*width+s]*hidden[l]
			}
			xi[s] = xiSum
		}
		for i := 0; i < heads; i++ {
			for t := 0; t < slots+width+3; t++ {
				rhoSum := 0.0
				for l := 0; l < neurons; l++ {
					rhoSum = rhoSum + decoder[(i*neurons+l)*(slots+width+3)+t]*hidden[l]
				}
				rho[i*(slots+width+3)+t] = rhoSum
			}
		}
		// All heads use the previous weights. Apply every erase term before adding.
		for j := 0; j < slots; j++ {
			for k := 0; k < width; k++ {
				mask := 1.0
				addition := 0.0
				for i := 0; i < heads; i++ {
					mask = mask - attention[i*slots+j]*xi[width+k]
					addition = addition + attention[i*slots+j]*xi[k]
				}
				memory[j*width+k] = memory[j*width+k]*mask + addition
			}
		}
		for i := 0; i < heads; i++ {
			for k := 0; k < width; k++ {
				readSum := 0.0
				for j := 0; j < slots; j++ {
					readSum = readSum + attention[i*slots+j]*memory[j*width+k]
				}
				reads[i*width+k] = readSum
			}
		}
		// Only the first address is consumed. At reset RHO is zero, so gamma is zero
		// and the normalized weights are uniform regardless of the initial memory.
		if step == 0 {
			for j := 0; j < heads*slots; j++ {
				attention[j] = 1.0 / float64(slots)
			}
		}
		// Compute every row from the same previous hidden vector.
		for l := 0; l < neurons; l++ {
			activation := bias[l]
			for x := 0; x < inputs; x++ {
				activation = activation + weights[l*inputs+x]*data[x]
			}
			for i := 0; i < heads; i++ {
				for k := 0; k < width; k++ {
					activation = activation + keys[(i*neurons+l)*width+k]*reads[i*width+k]
				}
				for t := 0; t < slots+width+3; t++ {
					activation = activation + decoder[(i*neurons+l)*(slots+width+3)+t]*rho[i*(slots+width+3)+t]
				}
			}
			for s := 0; s < 2*width; s++ {
				activation = activation + projection[l*2*width+s]*xi[s]
			}
			for t := 0; t < neurons; t++ {
				activation = activation + recurrent[l*neurons+t]*hidden[t]
			}
			decay := math.Exp(-math.Abs(activation))
			following[l] = 1.0 / (1.0 + decay)
			if activation < 0.0 {
				following[l] = decay / (1.0 + decay)
			}
		}
		for l := 0; l < neurons; l++ {
			hidden[l] = following[l]
		}
	}
	// P has axes R,Y,W. Q has axes Y,L.
	for y := 0; y < outputs; y++ {
		projected := 0.0
		for l := 0; l < neurons; l++ {
			projected = projected + direct[y*neurons+l]*hidden[l]
		}
		for i := 0; i < heads; i++ {
			for k := 0; k < width; k++ {
				projected = projected + readout[(i*outputs+y)*width+k]*reads[i*width+k]
			}
		}
		result[y] = projected
	}
	return result
}
