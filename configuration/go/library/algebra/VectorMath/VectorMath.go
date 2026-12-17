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

// Reduce the last axis by product.
// data[n,q] -> result[n].
func AcceleratorVectorMultiplication(n int, q int, data []float64) []float64 {
	if n <= 0 || q <= 0 || len(data) != n*q {
		panic("Invalid vector_multiplication dimensions")
	}
	result := make([]float64, n)
	var total float64
	for i := 0; i < n; i++ {
		total = 1.0
		for z := 0; z < q; z++ {
			total = total * data[i*q+z]
		}
		result[i] = total
	}
	return result
}

// Reduce the last axis by sum.
// data[n,q] -> result[n].
func AcceleratorVectorSummation(n int, q int, data []float64) []float64 {
	if n <= 0 || q <= 0 || len(data) != n*q {
		panic("Invalid vector_summation dimensions")
	}
	result := make([]float64, n)
	var total float64
	for i := 0; i < n; i++ {
		total = 0.0
		for z := 0; z < q; z++ {
			total = total + data[i*q+z]
		}
		result[i] = total
	}
	return result
}

// Causal convolution truncated to the input shape.
// left[n], right[n] -> result[n].
func AcceleratorVectorConvolution(n int, left []float64, right []float64) []float64 {
	if n <= 0 || len(left) != n || len(right) != n {
		panic("Invalid vector_convolution dimensions")
	}
	result := make([]float64, n)
	var total float64
	for i := 0; i < n; i++ {
		total = 0.0
		for ui := 0; ui < (i + 1); ui++ {
			total = total + (left[ui] * right[(i-ui)])
		}
		result[i] = total
	}
	return result
}

// Accumulate rectangular samples in row-major stream order.
// data[n], step -> result[n].
func AcceleratorVectorIntegration(n int, data []float64, step float64) []float64 {
	if n <= 0 || len(data) != n {
		panic("Invalid vector_integration dimensions")
	}
	result := make([]float64, n)
	var total float64
	total = 0.0
	for i := 0; i < n; i++ {
		total = total + (data[i] * step)
		result[i] = total
	}
	return result
}

// Backward difference with zero initial sample.
// data[n], step0 -> result[n].
func AcceleratorVectorDifferentiation(n int, data []float64, step0 float64) []float64 {
	if n <= 0 || len(data) != n {
		panic("Invalid vector_differentiation dimensions")
	}
	result := make([]float64, n)
	for i := 0; i < n; i++ {
		if !(step0 != 0.0) {
			panic("vector_differentiation")
		}
		if i > 0 {
			result[i] = ((data[i] - data[(i-1)]) / step0)
		}
	}
	return result
}

// Stable prefix softmax in row-major stream order.
// data[n] -> result[n].
func AcceleratorVectorSoftmax(n int, data []float64) []float64 {
	if n <= 0 || len(data) != n {
		panic("Invalid vector_softmax dimensions")
	}
	result := make([]float64, n)
	var peak float64
	var total float64
	peak = data[0]
	total = 0.0
	for i := 0; i < n; i++ {
		if data[i] > peak {
			total = total * math.Exp((peak - data[i]))
			peak = data[i]
		}
		result[i] = math.Exp((data[i] - peak))
		total = total + result[i]
		result[i] = result[i] / total
	}
	return result
}

// Inner product.
// left[n], right[n] -> scalar.
func AcceleratorDotProduct(n int, left []float64, right []float64) float64 {
	if n <= 0 || len(left) != n || len(right) != n {
		panic("Invalid dot_product dimensions")
	}
	var result float64
	result = 0.0
	for i := 0; i < n; i++ {
		result = result + (left[i] * right[i])
	}
	return result
}

// Euclidean norm.
// data[n] -> scalar.
func AcceleratorVectorModule(n int, data []float64) float64 {
	if n <= 0 || len(data) != n {
		panic("Invalid vector_module dimensions")
	}
	var result float64
	var total float64
	total = 0.0
	for i := 0; i < n; i++ {
		total = total + (data[i] * data[i])
	}
	result = math.Sqrt(total)
	return result
}

// Normalized inner product with zero for a zero norm.
// left[n], right[n] -> scalar.
func AcceleratorVectorCosineSimilarity(n int, left []float64, right []float64) float64 {
	if n <= 0 || len(left) != n || len(right) != n {
		panic("Invalid vector_cosine_similarity dimensions")
	}
	var result float64
	var dot float64
	var aa float64
	var bb float64
	dot = 0.0
	aa = 0.0
	bb = 0.0
	for i := 0; i < n; i++ {
		dot = dot + (left[i] * right[i])
		aa = aa + (left[i] * left[i])
		bb = bb + (right[i] * right[i])
	}
	result = 0.0
	if aa > 0.0 && bb > 0.0 {
		result = ((dot / math.Sqrt(aa)) / math.Sqrt(bb))
	}
	return result
}
