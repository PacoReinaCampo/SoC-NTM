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

package trained

import "math"

// Read external memory and project controller output with learned bias.
// keys[h,n], memory[m,n], projection[p,h,n], direct[p,d], hidden[d], bias[p] -> result[p].
func AcceleratorTrainedTop(h int, n int, m int, p int, d int, keys []float64, memory []float64, projection []float64, direct []float64, hidden []float64, bias []float64) []float64 {
	if h <= 0 || n <= 0 || m <= 0 || p <= 0 || d <= 0 || len(keys) != h*n || len(memory) != m*n || len(projection) != p*h*n || len(direct) != p*d || len(hidden) != d || len(bias) != p {
		panic("Invalid trained_top dimensions")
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
	for i := 0; i < p; i++ {
		result[i] = result[i] + bias[i]
	}
	return result
}
