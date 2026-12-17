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
// Permission is hereby granted, free of charge, to any person obtaining x copy  //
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

package MatrixMath

import "math"

// Apply logistic to each element.
// data[m,n] -> result[m,n].
func AcceleratorMatrixLogisticFunction(m int, n int, data []float64) []float64 {
	if m <= 0 || n <= 0 || len(data) != m*n {
		panic("Invalid matrix_logistic_function dimensions")
	}
	result := make([]float64, m*n)
	var value float64
	var decay float64
	var answer float64
	for i := 0; i < m; i++ {
		for j := 0; j < n; j++ {
			value = data[i*n+j]
			decay = math.Exp((-math.Abs(value)))
			if value < 0.0 {
				answer = (decay / (1.0 + decay))
			} else {
				answer = (1.0 / (1.0 + decay))
			}
			result[i*n+j] = answer
		}
	}
	return result
}

// Apply one plus softplus to each element.
// data[m,n] -> result[m,n].
func AcceleratorMatrixOneplusFunction(m int, n int, data []float64) []float64 {
	if m <= 0 || n <= 0 || len(data) != m*n {
		panic("Invalid matrix_oneplus_function dimensions")
	}
	result := make([]float64, m*n)
	var value float64
	var answer float64
	for i := 0; i < m; i++ {
		for j := 0; j < n; j++ {
			value = data[i*n+j]
			answer = (1.0 + math.Log((1.0 + math.Exp((-math.Abs(value))))))
			if value > 0.0 {
				answer = answer + value
			}
			result[i*n+j] = answer
		}
	}
	return result
}

// Apply cosh to each element.
// data[m,n] -> result[m,n].
func AcceleratorMatrixCoshFunction(m int, n int, data []float64) []float64 {
	if m <= 0 || n <= 0 || len(data) != m*n {
		panic("Invalid matrix_cosh_function dimensions")
	}
	result := make([]float64, m*n)
	var value float64
	var answer float64
	for i := 0; i < m; i++ {
		for j := 0; j < n; j++ {
			value = data[i*n+j]
			answer = math.Cosh(value)
			result[i*n+j] = answer
		}
	}
	return result
}

// Apply sinh to each element.
// data[m,n] -> result[m,n].
func AcceleratorMatrixSinhFunction(m int, n int, data []float64) []float64 {
	if m <= 0 || n <= 0 || len(data) != m*n {
		panic("Invalid matrix_sinh_function dimensions")
	}
	result := make([]float64, m*n)
	var value float64
	var answer float64
	for i := 0; i < m; i++ {
		for j := 0; j < n; j++ {
			value = data[i*n+j]
			answer = math.Sinh(value)
			result[i*n+j] = answer
		}
	}
	return result
}

// Apply tanh to each element.
// data[m,n] -> result[m,n].
func AcceleratorMatrixTanhFunction(m int, n int, data []float64) []float64 {
	if m <= 0 || n <= 0 || len(data) != m*n {
		panic("Invalid matrix_tanh_function dimensions")
	}
	result := make([]float64, m*n)
	var value float64
	var answer float64
	for i := 0; i < m; i++ {
		for j := 0; j < n; j++ {
			value = data[i*n+j]
			answer = math.Tanh(value)
			result[i*n+j] = answer
		}
	}
	return result
}

// Apply exponentiator to each element.
// data[m,n] -> result[m,n].
func AcceleratorMatrixExponentiatorFunction(m int, n int, data []float64) []float64 {
	if m <= 0 || n <= 0 || len(data) != m*n {
		panic("Invalid matrix_exponentiator_function dimensions")
	}
	result := make([]float64, m*n)
	var value float64
	var answer float64
	for i := 0; i < m; i++ {
		for j := 0; j < n; j++ {
			value = data[i*n+j]
			answer = math.Exp(value)
			result[i*n+j] = answer
		}
	}
	return result
}

// Apply logarithm to each element.
// data[m,n] -> result[m,n].
func AcceleratorMatrixLogarithmFunction(m int, n int, data []float64) []float64 {
	if m <= 0 || n <= 0 || len(data) != m*n {
		panic("Invalid matrix_logarithm_function dimensions")
	}
	result := make([]float64, m*n)
	var value float64
	var answer float64
	for i := 0; i < m; i++ {
		for j := 0; j < n; j++ {
			value = data[i*n+j]
			if !(value > 0.0) {
				panic("matrix_logarithm_function")
			}
			answer = math.Log(value)
			result[i*n+j] = answer
		}
	}
	return result
}

// Population mean along the last axis.
// data[m,n,q] -> result[m,n].
func AcceleratorMatrixMeanFunction(m int, n int, q int, data []float64) []float64 {
	if m <= 0 || n <= 0 || q <= 0 || len(data) != m*n*q {
		panic("Invalid matrix_mean_function dimensions")
	}
	result := make([]float64, m*n)
	var total float64
	for i := 0; i < m; i++ {
		for j := 0; j < n; j++ {
			total = 0.0
			for z := 0; z < q; z++ {
				total = total + data[(i*n+j)*q+z]
			}
			result[i*n+j] = (total / float64(q))
		}
	}
	return result
}

// Population standard deviation along the last axis.
// data[m,n,q], mean[m,n] -> result[m,n].
func AcceleratorMatrixDeviationFunction(m int, n int, q int, data []float64, mean []float64) []float64 {
	if m <= 0 || n <= 0 || q <= 0 || len(data) != m*n*q || len(mean) != m*n {
		panic("Invalid matrix_deviation_function dimensions")
	}
	result := make([]float64, m*n)
	var total float64
	var diff float64
	for i := 0; i < m; i++ {
		for j := 0; j < n; j++ {
			total = 0.0
			for z := 0; z < q; z++ {
				diff = (data[(i*n+j)*q+z] - mean[i*n+j])
				total = total + (diff * diff)
			}
			result[i*n+j] = math.Sqrt((total / float64(q)))
		}
	}
	return result
}
