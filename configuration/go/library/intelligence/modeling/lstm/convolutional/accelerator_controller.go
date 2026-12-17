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

package convolutional

import "math"

// Convolutional LSTM step with candidate, input, forget and output rows.
// weights[4,m,n], recurrent[4,m,m], bias[4,m], previous[m], hidden[m], data[n] -> result[m].
func AcceleratorController(m int, n int, weights []float64, recurrent []float64, bias []float64, previous []float64, hidden []float64, data []float64) []float64 {
	if m <= 0 || n <= 0 || len(weights) != 4*m*n || len(recurrent) != 4*m*m || len(bias) != 4*m || len(previous) != m || len(hidden) != m || len(data) != n {
		panic("Invalid controller dimensions")
	}
	gates := make([]float64, 4)
	result := make([]float64, m)
	var cell float64
	var value float64
	for i := 0; i < m; i++ {
		for z := 0; z < 4; z++ {
			value = bias[z*m+i]
			for j := 0; j < n; j++ {
				value = value + (weights[(z*m+i)*n+j] * data[(((i+n)-j)%n)])
			}
			for j := 0; j < m; j++ {
				value = value + (recurrent[(z*m+i)*m+j] * hidden[(((i+m)-j)%m)])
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
