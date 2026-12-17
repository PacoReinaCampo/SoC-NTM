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

package lstm

import "math"

// Standard LSTM step with candidate, input, forget and output rows.
// weights[4,m,n], recurrent[4,m,m], bias[4,m], previous[m], hidden[m], data[n] -> result[m].
func AcceleratorLstm(m int, n int, weights []float64, recurrent []float64, bias []float64, previous []float64, hidden []float64, data []float64) []float64 {
	if m <= 0 || n <= 0 || len(weights) != 4*m*n || len(recurrent) != 4*m*m || len(bias) != 4*m || len(previous) != m || len(hidden) != m || len(data) != n {
		panic("Invalid lstm dimensions")
	}
	gates := make([]float64, 4)
	result := make([]float64, m)
	var cell float64
	var value float64
	for i := 0; i < m; i++ {
		for z := 0; z < 4; z++ {
			value = bias[z*m+i]
			for j := 0; j < n; j++ {
				value = value + (weights[(z*m+i)*n+j] * data[j])
			}
			for j := 0; j < m; j++ {
				value = value + (recurrent[(z*m+i)*m+j] * hidden[j])
			}
			if z == 0 {
				gates[z] = math.Tanh(value)
			} else {
				gates[z] = (0.5 + (0.5 * math.Tanh((value * 0.5))))
			}
		}
		cell = ((gates[2] * previous[i]) + (gates[1] * gates[0]))
		result[i] = (gates[3] * math.Tanh(cell))
	}
	return result
}

// PU-NTM frame in row-major order. Dimensions follow SIZE_L, X, R, W, M, S as applicable.
// weights[length,inputs], keys[heads,length,width], values[heads,length,depth],
// recurrent[length,length], projection[length,channels], bias[length], data[inputs],
// queries[heads,width], rho[heads,depth], xi[channels], hidden[length], previous[length] ->
// result[2 * length].
// Mode 0 selects standard products and mode 1 selects causal convolution.
// Pass zero previous cells after reset or resize. The result contains H followed by the new cells.
func AcceleratorLstmFrame(length int, inputs int, heads int, width int, depth int, channels int,
	mode int, weights []float64, keys []float64, values []float64, recurrent []float64,
	projection []float64, bias []float64, data []float64, queries []float64, rho []float64,
	xi []float64, hidden []float64, previous []float64) []float64 {
	if length <= 0 || inputs <= 0 || heads <= 0 || width <= 0 || depth <= 0 || channels <= 0 ||
		mode < 0 || mode > 1 || len(weights) != length*inputs || len(keys) != heads*length*width ||
		len(values) != heads*length*depth || len(recurrent) != length*length ||
		len(projection) != length*channels || len(bias) != length || len(data) != inputs ||
		len(queries) != heads*width || len(rho) != heads*depth || len(xi) != channels ||
		len(hidden) != length || len(previous) != length {
		panic("Invalid frame dimensions")
	}
	result := make([]float64, 2*length)
	for j := 0; j < length; j++ {
		z := bias[j]
		if mode == 0 {
			for k := 0; k < inputs; k++ {
				z = z + weights[j*inputs+k]*data[k]
			}
			for i := 0; i < heads; i++ {
				for k := 0; k < width; k++ {
					z = z + keys[(i*length+j)*width+k]*queries[i*width+k]
				}
			}
			for i := 0; i < heads; i++ {
				for k := 0; k < depth; k++ {
					z = z + values[(i*length+j)*depth+k]*rho[i*depth+k]
				}
			}
			for k := 0; k < channels; k++ {
				z = z + projection[j*channels+k]*xi[k]
			}
			for k := 0; k < length; k++ {
				z = z + recurrent[j*length+k]*hidden[k]
			}
		}
		if mode == 1 {
			// Causal convolution along the position and head axes.
			for t := 0; t < j+1; t++ {
				if j-t < inputs {
					for k := 0; k < inputs; k++ {
						z = z + weights[t*inputs+k]*data[j-t]
					}
				}
			}
			for i := 0; i < heads; i++ {
				for g := 0; g < i+1; g++ {
					for t := 0; t < j+1; t++ {
						if j-t < width {
							for k := 0; k < width; k++ {
								z = z + keys[(g*length+t)*width+k]*queries[(i-g)*width+j-t]
							}
						}
					}
				}
			}
			for i := 0; i < heads; i++ {
				for g := 0; g < i+1; g++ {
					for t := 0; t < j+1; t++ {
						if j-t < depth {
							for k := 0; k < depth; k++ {
								z = z + values[(g*length+t)*depth+k]*rho[(i-g)*depth+j-t]
							}
						}
					}
				}
			}
			for t := 0; t < j+1; t++ {
				if j-t < channels {
					for k := 0; k < channels; k++ {
						z = z + projection[t*channels+k]*xi[j-t]
					}
				}
			}
			for t := 0; t < j+1; t++ {
				for k := 0; k < length; k++ {
					z = z + recurrent[t*length+k]*hidden[j-t]
				}
			}
		}
		gate := 0.0
		if z >= 0.0 {
			gate = 1.0 / (1.0 + math.Exp(-z))
		}
		if z < 0.0 {
			gate = math.Exp(z) / (1.0 + math.Exp(z))
		}
		result[length+j] = gate*previous[j] + gate*math.Tanh(z)
		result[j] = gate * math.Tanh(result[length+j])
	}
	return result
}
