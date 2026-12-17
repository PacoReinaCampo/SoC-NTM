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

// Reduce the last axis by product.
// data[m,n,q] -> result[m,n].
func AcceleratorMatrixMultiplication(m int, n int, q int, data []float64) []float64 {
	if m <= 0 || n <= 0 || q <= 0 || len(data) != m*n*q {
		panic("Invalid matrix_multiplication dimensions")
	}
	result := make([]float64, m*n)
	var total float64
	for i := 0; i < m; i++ {
		for j := 0; j < n; j++ {
			total = 1.0
			for z := 0; z < q; z++ {
				total = total * data[(i*n+j)*q+z]
			}
			result[i*n+j] = total
		}
	}
	return result
}

// Reduce the last axis by sum.
// data[m,n,q] -> result[m,n].
func AcceleratorMatrixSummation(m int, n int, q int, data []float64) []float64 {
	if m <= 0 || n <= 0 || q <= 0 || len(data) != m*n*q {
		panic("Invalid matrix_summation dimensions")
	}
	result := make([]float64, m*n)
	var total float64
	for i := 0; i < m; i++ {
		for j := 0; j < n; j++ {
			total = 0.0
			for z := 0; z < q; z++ {
				total = total + data[(i*n+j)*q+z]
			}
			result[i*n+j] = total
		}
	}
	return result
}

// Causal convolution truncated to the input shape.
// left[m,n], right[m,n] -> result[m,n].
func AcceleratorMatrixConvolution(m int, n int, left []float64, right []float64) []float64 {
	if m <= 0 || n <= 0 || len(left) != m*n || len(right) != m*n {
		panic("Invalid matrix_convolution dimensions")
	}
	result := make([]float64, m*n)
	var total float64
	for i := 0; i < m; i++ {
		for j := 0; j < n; j++ {
			total = 0.0
			for ui := 0; ui < (i + 1); ui++ {
				for uj := 0; uj < (j + 1); uj++ {
					total = total + (left[ui*n+uj] * right[(i-ui)*n+(j-uj)])
				}
			}
			result[i*n+j] = total
		}
	}
	return result
}

// Accumulate rectangular samples in row-major stream order.
// data[m,n], step -> result[m,n].
func AcceleratorMatrixIntegration(m int, n int, data []float64, step float64) []float64 {
	if m <= 0 || n <= 0 || len(data) != m*n {
		panic("Invalid matrix_integration dimensions")
	}
	result := make([]float64, m*n)
	var total float64
	total = 0.0
	for i := 0; i < m; i++ {
		for j := 0; j < n; j++ {
			total = total + (data[i*n+j] * step)
			result[i*n+j] = total
		}
	}
	return result
}

// Backward difference with zero initial sample.
// data[m,n], step0, step1, axis -> result[m,n].
func AcceleratorMatrixDifferentiation(m int, n int, data []float64, step0 float64, step1 float64, axis int) []float64 {
	if m <= 0 || n <= 0 || len(data) != m*n || axis < 0 {
		panic("Invalid matrix_differentiation dimensions")
	}
	result := make([]float64, m*n)
	if !(axis < 2) {
		panic("matrix_differentiation")
	}
	for i := 0; i < m; i++ {
		for j := 0; j < n; j++ {
			if axis == 0 {
				if !(step0 != 0.0) {
					panic("matrix_differentiation")
				}
				if i > 0 {
					result[i*n+j] = ((data[i*n+j] - data[(i-1)*n+j]) / step0)
				}
			}
			if axis == 1 {
				if !(step1 != 0.0) {
					panic("matrix_differentiation")
				}
				if j > 0 {
					result[i*n+j] = ((data[i*n+j] - data[i*n+(j-1)]) / step1)
				}
			}
		}
	}
	return result
}

// Stable prefix softmax in row-major stream order.
// data[m,n] -> result[m,n].
func AcceleratorMatrixSoftmax(m int, n int, data []float64) []float64 {
	if m <= 0 || n <= 0 || len(data) != m*n {
		panic("Invalid matrix_softmax dimensions")
	}
	result := make([]float64, m*n)
	var peak float64
	var total float64
	peak = data[(0)*n+0]
	total = 0.0
	for i := 0; i < m; i++ {
		for j := 0; j < n; j++ {
			if data[(i)*n+j] > peak {
				total = total * math.Exp((peak - data[(i)*n+j]))
				peak = data[(i)*n+j]
			}
			result[(i)*n+j] = math.Exp((data[(i)*n+j] - peak))
			total = total + result[(i)*n+j]
			result[(i)*n+j] = result[(i)*n+j] / total
		}
	}
	return result
}

// Swap the final two axes.
// data[m,n] -> result[n,m].
func AcceleratorMatrixTranspose(m int, n int, data []float64) []float64 {
	if m <= 0 || n <= 0 || len(data) != m*n {
		panic("Invalid matrix_transpose dimensions")
	}
	result := make([]float64, n*m)
	for i := 0; i < m; i++ {
		for j := 0; j < n; j++ {
			result[j*m+i] = data[i*n+j]
		}
	}
	return result
}

// Contract the inner matrix dimensions.
// left[m,n], right[n,p] -> result[m,p].
func AcceleratorMatrixProduct(m int, n int, p int, left []float64, right []float64) []float64 {
	if m <= 0 || n <= 0 || p <= 0 || len(left) != m*n || len(right) != n*p {
		panic("Invalid matrix_product dimensions")
	}
	result := make([]float64, m*p)
	var total float64
	for i := 0; i < m; i++ {
		for j := 0; j < p; j++ {
			total = 0.0
			for k := 0; k < n; k++ {
				total = total + (left[i*n+k] * right[k*p+j])
			}
			result[i*p+j] = total
		}
	}
	return result
}

// Gauss-Jordan inverse with partial pivoting.
// data[n,n] -> result[n,n].
func AcceleratorMatrixInverse(n int, data []float64) []float64 {
	if n <= 0 || len(data) != n*n {
		panic("Invalid matrix_inverse dimensions")
	}
	work := make([]float64, n*n)
	result := make([]float64, n*n)
	var pivot int
	var divisor float64
	var swap float64
	var factor float64
	for i := 0; i < n; i++ {
		for j := 0; j < n; j++ {
			work[i*n+j] = data[i*n+j]
		}
		result[i*n+i] = 1.0
	}
	for i := 0; i < n; i++ {
		pivot = i
		for j := (i + 1); j < n; j++ {
			if math.Abs(work[j*n+i]) > math.Abs(work[(pivot)*n+i]) {
				pivot = j
			}
		}
		divisor = work[(pivot)*n+i]
		if !(divisor != 0.0) {
			panic("matrix_inverse")
		}
		for k := 0; k < n; k++ {
			swap = work[i*n+k]
			work[i*n+k] = work[(pivot)*n+k]
			work[(pivot)*n+k] = swap
			swap = result[i*n+k]
			result[i*n+k] = result[(pivot)*n+k]
			result[(pivot)*n+k] = swap
			work[i*n+k] = work[i*n+k] / divisor
			result[i*n+k] = result[i*n+k] / divisor
		}
		for j := 0; j < n; j++ {
			if j != i {
				factor = work[j*n+i]
				for k := 0; k < n; k++ {
					work[j*n+k] = work[j*n+k] - (factor * work[i*n+k])
					result[j*n+k] = result[j*n+k] - (factor * result[i*n+k])
				}
			}
		}
	}
	return result
}

// Outer product of two vectors.
// left[m], right[n] -> result[m,n].
func AcceleratorTransposeVectorProduct(m int, n int, left []float64, right []float64) []float64 {
	if m <= 0 || n <= 0 || len(left) != m || len(right) != n {
		panic("Invalid transpose_vector_product dimensions")
	}
	result := make([]float64, m*n)
	for i := 0; i < m; i++ {
		for j := 0; j < n; j++ {
			result[i*n+j] = (left[i] * right[j])
		}
	}
	return result
}

// Matrix by column vector.
// weights[m,n], data[n] -> result[m].
func AcceleratorMatrixVectorProduct(m int, n int, weights []float64, data []float64) []float64 {
	if m <= 0 || n <= 0 || len(weights) != m*n || len(data) != n {
		panic("Invalid matrix_vector_product dimensions")
	}
	result := make([]float64, m)
	var total float64
	for i := 0; i < m; i++ {
		total = 0.0
		for j := 0; j < n; j++ {
			total = total + (weights[i*n+j] * data[j])
		}
		result[i] = total
	}
	return result
}

// Sum causal matrix and vector convolutions over columns.
// weights[m,n], data[n] -> result[m].
func AcceleratorMatrixVectorConvolution(m int, n int, weights []float64, data []float64) []float64 {
	if m <= 0 || n <= 0 || len(weights) != m*n || len(data) != n {
		panic("Invalid matrix_vector_convolution dimensions")
	}
	result := make([]float64, m)
	var total float64
	for i := 0; i < m; i++ {
		total = 0.0
		for j := 0; j < n; j++ {
			for k := 0; k < (i + 1); k++ {
				for l := 0; l < (j + 1); l++ {
					total = total + (weights[k*n+l] * data[(j-l)])
				}
			}
		}
		result[i] = total
	}
	return result
}
