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

package TensorMath

import "math"

// Reduce the last axis by product.
// data[b,m,n,q] -> result[b,m,n].
func AcceleratorTensorMultiplication(b int, m int, n int, q int, data []float64) []float64 {
	if b <= 0 || m <= 0 || n <= 0 || q <= 0 || len(data) != b*m*n*q {
		panic("Invalid tensor_multiplication dimensions")
	}
	result := make([]float64, b*m*n)
	var total float64
	for i := 0; i < b; i++ {
		for j := 0; j < m; j++ {
			for k := 0; k < n; k++ {
				total = 1.0
				for z := 0; z < q; z++ {
					total = total * data[((i*m+j)*n+k)*q+z]
				}
				result[(i*m+j)*n+k] = total
			}
		}
	}
	return result
}

// Reduce the last axis by sum.
// data[b,m,n,q] -> result[b,m,n].
func AcceleratorTensorSummation(b int, m int, n int, q int, data []float64) []float64 {
	if b <= 0 || m <= 0 || n <= 0 || q <= 0 || len(data) != b*m*n*q {
		panic("Invalid tensor_summation dimensions")
	}
	result := make([]float64, b*m*n)
	var total float64
	for i := 0; i < b; i++ {
		for j := 0; j < m; j++ {
			for k := 0; k < n; k++ {
				total = 0.0
				for z := 0; z < q; z++ {
					total = total + data[((i*m+j)*n+k)*q+z]
				}
				result[(i*m+j)*n+k] = total
			}
		}
	}
	return result
}

// Causal convolution truncated to the input shape.
// left[b,m,n], right[b,m,n] -> result[b,m,n].
func AcceleratorTensorConvolution(b int, m int, n int, left []float64, right []float64) []float64 {
	if b <= 0 || m <= 0 || n <= 0 || len(left) != b*m*n || len(right) != b*m*n {
		panic("Invalid tensor_convolution dimensions")
	}
	result := make([]float64, b*m*n)
	var total float64
	for i := 0; i < b; i++ {
		for j := 0; j < m; j++ {
			for k := 0; k < n; k++ {
				total = 0.0
				for ui := 0; ui < (i + 1); ui++ {
					for uj := 0; uj < (j + 1); uj++ {
						for uk := 0; uk < (k + 1); uk++ {
							total = total + (left[(ui*m+uj)*n+uk] * right[((i-ui)*m+(j-uj))*n+(k-uk)])
						}
					}
				}
				result[(i*m+j)*n+k] = total
			}
		}
	}
	return result
}

// Accumulate rectangular samples in row-major stream order.
// data[b,m,n], step -> result[b,m,n].
func AcceleratorTensorIntegration(b int, m int, n int, data []float64, step float64) []float64 {
	if b <= 0 || m <= 0 || n <= 0 || len(data) != b*m*n {
		panic("Invalid tensor_integration dimensions")
	}
	result := make([]float64, b*m*n)
	var total float64
	total = 0.0
	for i := 0; i < b; i++ {
		for j := 0; j < m; j++ {
			for k := 0; k < n; k++ {
				total = total + (data[(i*m+j)*n+k] * step)
				result[(i*m+j)*n+k] = total
			}
		}
	}
	return result
}

// Backward difference with zero initial sample.
// data[b,m,n], step0, step1, step2, axis -> result[b,m,n].
func AcceleratorTensorDifferentiation(b int, m int, n int, data []float64, step0 float64, step1 float64, step2 float64, axis int) []float64 {
	if b <= 0 || m <= 0 || n <= 0 || len(data) != b*m*n || axis < 0 {
		panic("Invalid tensor_differentiation dimensions")
	}
	result := make([]float64, b*m*n)
	if !(axis < 3) {
		panic("tensor_differentiation")
	}
	for i := 0; i < b; i++ {
		for j := 0; j < m; j++ {
			for k := 0; k < n; k++ {
				if axis == 0 {
					if !(step0 != 0.0) {
						panic("tensor_differentiation")
					}
					if i > 0 {
						result[(i*m+j)*n+k] = ((data[(i*m+j)*n+k] - data[((i-1)*m+j)*n+k]) / step0)
					}
				}
				if axis == 1 {
					if !(step1 != 0.0) {
						panic("tensor_differentiation")
					}
					if j > 0 {
						result[(i*m+j)*n+k] = ((data[(i*m+j)*n+k] - data[(i*m+(j-1))*n+k]) / step1)
					}
				}
				if axis == 2 {
					if !(step2 != 0.0) {
						panic("tensor_differentiation")
					}
					if k > 0 {
						result[(i*m+j)*n+k] = ((data[(i*m+j)*n+k] - data[(i*m+j)*n+(k-1)]) / step2)
					}
				}
			}
		}
	}
	return result
}

// Stable prefix softmax in row-major stream order.
// data[b,m,n] -> result[b,m,n].
func AcceleratorTensorSoftmax(b int, m int, n int, data []float64) []float64 {
	if b <= 0 || m <= 0 || n <= 0 || len(data) != b*m*n {
		panic("Invalid tensor_softmax dimensions")
	}
	result := make([]float64, b*m*n)
	var peak float64
	var total float64
	peak = data[((0)*m+0)*n+0]
	total = 0.0
	for i := 0; i < b; i++ {
		for j := 0; j < m; j++ {
			for k := 0; k < n; k++ {
				if data[((i)*m+j)*n+k] > peak {
					total = total * math.Exp((peak - data[((i)*m+j)*n+k]))
					peak = data[((i)*m+j)*n+k]
				}
				result[((i)*m+j)*n+k] = math.Exp((data[((i)*m+j)*n+k] - peak))
				total = total + result[((i)*m+j)*n+k]
				result[((i)*m+j)*n+k] = result[((i)*m+j)*n+k] / total
			}
		}
	}
	return result
}

// Swap the final two axes.
// data[b,m,n] -> result[b,n,m].
func AcceleratorTensorTranspose(b int, m int, n int, data []float64) []float64 {
	if b <= 0 || m <= 0 || n <= 0 || len(data) != b*m*n {
		panic("Invalid tensor_transpose dimensions")
	}
	result := make([]float64, b*n*m)
	for z := 0; z < b; z++ {
		for i := 0; i < m; i++ {
			for j := 0; j < n; j++ {
				result[(z*n+j)*m+i] = data[(z*m+i)*n+j]
			}
		}
	}
	return result
}

// Contract the inner matrix dimensions.
// left[b,m,n], right[b,n,p] -> result[b,m,p].
func AcceleratorTensorProduct(b int, m int, n int, p int, left []float64, right []float64) []float64 {
	if b <= 0 || m <= 0 || n <= 0 || p <= 0 || len(left) != b*m*n || len(right) != b*n*p {
		panic("Invalid tensor_product dimensions")
	}
	result := make([]float64, b*m*p)
	var total float64
	for z := 0; z < b; z++ {
		for i := 0; i < m; i++ {
			for j := 0; j < p; j++ {
				total = 0.0
				for k := 0; k < n; k++ {
					total = total + (left[(z*m+i)*n+k] * right[(z*n+k)*p+j])
				}
				result[(z*m+i)*p+j] = total
			}
		}
	}
	return result
}

// Gauss-Jordan inverse with partial pivoting.
// data[b,n,n] -> result[b,n,n].
func AcceleratorTensorInverse(b int, n int, data []float64) []float64 {
	if b <= 0 || n <= 0 || len(data) != b*n*n {
		panic("Invalid tensor_inverse dimensions")
	}
	work := make([]float64, n*n)
	result := make([]float64, b*n*n)
	var pivot int
	var divisor float64
	var swap float64
	var factor float64
	for z := 0; z < b; z++ {
		for i := 0; i < n; i++ {
			for j := 0; j < n; j++ {
				work[i*n+j] = data[(z*n+i)*n+j]
			}
			result[(z*n+i)*n+i] = 1.0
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
				panic("tensor_inverse")
			}
			for k := 0; k < n; k++ {
				swap = work[i*n+k]
				work[i*n+k] = work[(pivot)*n+k]
				work[(pivot)*n+k] = swap
				swap = result[(z*n+i)*n+k]
				result[(z*n+i)*n+k] = result[(z*n+pivot)*n+k]
				result[(z*n+pivot)*n+k] = swap
				work[i*n+k] = work[i*n+k] / divisor
				result[(z*n+i)*n+k] = result[(z*n+i)*n+k] / divisor
			}
			for j := 0; j < n; j++ {
				if j != i {
					factor = work[j*n+i]
					for k := 0; k < n; k++ {
						work[j*n+k] = work[j*n+k] - (factor * work[i*n+k])
						result[(z*n+j)*n+k] = result[(z*n+j)*n+k] - (factor * result[(z*n+i)*n+k])
					}
				}
			}
		}
	}
	return result
}

// Apply one matrix per batch to one vector per batch.
// weights[b,m,n], data[b,n] -> result[b,m].
func AcceleratorTensorMatrixProduct(b int, m int, n int, weights []float64, data []float64) []float64 {
	if b <= 0 || m <= 0 || n <= 0 || len(weights) != b*m*n || len(data) != b*n {
		panic("Invalid tensor_matrix_product dimensions")
	}
	result := make([]float64, b*m)
	var total float64
	for i := 0; i < b; i++ {
		for j := 0; j < m; j++ {
			total = 0.0
			for k := 0; k < n; k++ {
				total = total + (weights[(i*m+j)*n+k] * data[i*n+k])
			}
			result[i*m+j] = total
		}
	}
	return result
}

// Sum causal tensor and matrix convolutions over depth.
// weights[b,m,n], data[b,m] -> result[b,m].
func AcceleratorTensorMatrixConvolution(b int, m int, n int, weights []float64, data []float64) []float64 {
	if b <= 0 || m <= 0 || n <= 0 || len(weights) != b*m*n || len(data) != b*m {
		panic("Invalid tensor_matrix_convolution dimensions")
	}
	result := make([]float64, b*m)
	var total float64
	for i := 0; i < b; i++ {
		for j := 0; j < m; j++ {
			total = 0.0
			for k := 0; k < n; k++ {
				for l := 0; l < (i + 1); l++ {
					for u := 0; u < (j + 1); u++ {
						for v := 0; v < (k + 1); v++ {
							total = total + (weights[(l*m+u)*n+v] * data[(i-l)*m+(j-u)])
						}
					}
				}
			}
			result[i*m+j] = total
		}
	}
	return result
}
