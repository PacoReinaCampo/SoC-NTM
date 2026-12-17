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

package VectorMath

import "math"

// Apply logistic to each element.
// data[n] -> result[n].
func AcceleratorVectorLogisticFunction(n int, data []float64) []float64 {
	if n <= 0 || len(data) != n {
		panic("Invalid vector_logistic_function dimensions")
	}
	result := make([]float64, n)
	var value float64
	var decay float64
	var answer float64
	for i := 0; i < n; i++ {
		value = data[i]
		decay = math.Exp((-math.Abs(value)))
		if value < 0.0 {
			answer = (decay / (1.0 + decay))
		} else {
			answer = (1.0 / (1.0 + decay))
		}
		result[i] = answer
	}
	return result
}

// Apply one plus softplus to each element.
// data[n] -> result[n].
func AcceleratorVectorOneplusFunction(n int, data []float64) []float64 {
	if n <= 0 || len(data) != n {
		panic("Invalid vector_oneplus_function dimensions")
	}
	result := make([]float64, n)
	var value float64
	var answer float64
	for i := 0; i < n; i++ {
		value = data[i]
		answer = (1.0 + math.Log((1.0 + math.Exp((-math.Abs(value))))))
		if value > 0.0 {
			answer = answer + value
		}
		result[i] = answer
	}
	return result
}

// Apply cosh to each element.
// data[n] -> result[n].
func AcceleratorVectorCoshFunction(n int, data []float64) []float64 {
	if n <= 0 || len(data) != n {
		panic("Invalid vector_cosh_function dimensions")
	}
	result := make([]float64, n)
	var value float64
	var answer float64
	for i := 0; i < n; i++ {
		value = data[i]
		answer = math.Cosh(value)
		result[i] = answer
	}
	return result
}

// Apply sinh to each element.
// data[n] -> result[n].
func AcceleratorVectorSinhFunction(n int, data []float64) []float64 {
	if n <= 0 || len(data) != n {
		panic("Invalid vector_sinh_function dimensions")
	}
	result := make([]float64, n)
	var value float64
	var answer float64
	for i := 0; i < n; i++ {
		value = data[i]
		answer = math.Sinh(value)
		result[i] = answer
	}
	return result
}

// Apply tanh to each element.
// data[n] -> result[n].
func AcceleratorVectorTanhFunction(n int, data []float64) []float64 {
	if n <= 0 || len(data) != n {
		panic("Invalid vector_tanh_function dimensions")
	}
	result := make([]float64, n)
	var value float64
	var answer float64
	for i := 0; i < n; i++ {
		value = data[i]
		answer = math.Tanh(value)
		result[i] = answer
	}
	return result
}

// Apply exponentiator to each element.
// data[n] -> result[n].
func AcceleratorVectorExponentiatorFunction(n int, data []float64) []float64 {
	if n <= 0 || len(data) != n {
		panic("Invalid vector_exponentiator_function dimensions")
	}
	result := make([]float64, n)
	var value float64
	var answer float64
	for i := 0; i < n; i++ {
		value = data[i]
		answer = math.Exp(value)
		result[i] = answer
	}
	return result
}

// Apply logarithm to each element.
// data[n] -> result[n].
func AcceleratorVectorLogarithmFunction(n int, data []float64) []float64 {
	if n <= 0 || len(data) != n {
		panic("Invalid vector_logarithm_function dimensions")
	}
	result := make([]float64, n)
	var value float64
	var answer float64
	for i := 0; i < n; i++ {
		value = data[i]
		if !(value > 0.0) {
			panic("vector_logarithm_function")
		}
		answer = math.Log(value)
		result[i] = answer
	}
	return result
}

// Population mean along the last axis.
// data[n,q] -> result[n].
func AcceleratorVectorMeanFunction(n int, q int, data []float64) []float64 {
	if n <= 0 || q <= 0 || len(data) != n*q {
		panic("Invalid vector_mean_function dimensions")
	}
	result := make([]float64, n)
	var total float64
	for i := 0; i < n; i++ {
		total = 0.0
		for z := 0; z < q; z++ {
			total = total + data[i*q+z]
		}
		result[i] = (total / float64(q))
	}
	return result
}

// Population standard deviation along the last axis.
// data[n,q], mean[n] -> result[n].
func AcceleratorVectorDeviationFunction(n int, q int, data []float64, mean []float64) []float64 {
	if n <= 0 || q <= 0 || len(data) != n*q || len(mean) != n {
		panic("Invalid vector_deviation_function dimensions")
	}
	result := make([]float64, n)
	var total float64
	var diff float64
	for i := 0; i < n; i++ {
		total = 0.0
		for z := 0; z < q; z++ {
			diff = (data[i*q+z] - mean[i])
			total = total + (diff * diff)
		}
		result[i] = math.Sqrt((total / float64(q)))
	}
	return result
}
