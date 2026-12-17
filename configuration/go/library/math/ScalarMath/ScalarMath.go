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

package ScalarMath

import "math"

// Apply logistic to each element.
// data -> scalar.
func AcceleratorScalarLogisticFunction(data float64) float64 {
	var result float64
	var value float64
	var decay float64
	var answer float64
	value = data
	decay = math.Exp((-math.Abs(value)))
	if value < 0.0 {
		answer = (decay / (1.0 + decay))
	} else {
		answer = (1.0 / (1.0 + decay))
	}
	result = answer
	return result
}

// Apply one plus softplus to each element.
// data -> scalar.
func AcceleratorScalarOneplusFunction(data float64) float64 {
	var result float64
	var value float64
	var answer float64
	value = data
	answer = (1.0 + math.Log((1.0 + math.Exp((-math.Abs(value))))))
	if value > 0.0 {
		answer = answer + value
	}
	result = answer
	return result
}

// Apply cosh to each element.
// data -> scalar.
func AcceleratorScalarCoshFunction(data float64) float64 {
	var result float64
	var value float64
	var answer float64
	value = data
	answer = math.Cosh(value)
	result = answer
	return result
}

// Apply sinh to each element.
// data -> scalar.
func AcceleratorScalarSinhFunction(data float64) float64 {
	var result float64
	var value float64
	var answer float64
	value = data
	answer = math.Sinh(value)
	result = answer
	return result
}

// Apply tanh to each element.
// data -> scalar.
func AcceleratorScalarTanhFunction(data float64) float64 {
	var result float64
	var value float64
	var answer float64
	value = data
	answer = math.Tanh(value)
	result = answer
	return result
}

// Apply exponentiator to each element.
// data -> scalar.
func AcceleratorScalarExponentiatorFunction(data float64) float64 {
	var result float64
	var value float64
	var answer float64
	value = data
	answer = math.Exp(value)
	result = answer
	return result
}

// Apply logarithm to each element.
// data -> scalar.
func AcceleratorScalarLogarithmFunction(data float64) float64 {
	var result float64
	var value float64
	var answer float64
	value = data
	if !(value > 0.0) {
		panic("scalar_logarithm_function")
	}
	answer = math.Log(value)
	result = answer
	return result
}

// Population mean along the last axis.
// data[q] -> scalar.
func AcceleratorScalarMeanFunction(q int, data []float64) float64 {
	if q <= 0 || len(data) != q {
		panic("Invalid scalar_mean_function dimensions")
	}
	var result float64
	var total float64
	total = 0.0
	for z := 0; z < q; z++ {
		total = total + data[z]
	}
	result = (total / float64(q))
	return result
}

// Population standard deviation along the last axis.
// data[q], mean -> scalar.
func AcceleratorScalarDeviationFunction(q int, data []float64, mean float64) float64 {
	if q <= 0 || len(data) != q {
		panic("Invalid scalar_deviation_function dimensions")
	}
	var result float64
	var total float64
	var diff float64
	total = 0.0
	for z := 0; z < q; z++ {
		diff = (data[z] - mean)
		total = total + (diff * diff)
	}
	result = math.Sqrt((total / float64(q)))
	return result
}
