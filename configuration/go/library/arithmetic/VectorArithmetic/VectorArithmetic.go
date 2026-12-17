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

package VectorArithmetic

// Element-wise addition.
// left[n], right[n] -> result[n].
func AcceleratorVectorAdder(n int, left []float64, right []float64) []float64 {
	if n <= 0 || len(left) != n || len(right) != n {
		panic("Invalid vector_adder dimensions")
	}
	result := make([]float64, n)
	for i := 0; i < n; i++ {
		result[i] = (left[i] + right[i])
	}
	return result
}

// Element-wise subtraction.
// left[n], right[n] -> result[n].
func AcceleratorVectorSubtractor(n int, left []float64, right []float64) []float64 {
	if n <= 0 || len(left) != n || len(right) != n {
		panic("Invalid vector_subtractor dimensions")
	}
	result := make([]float64, n)
	for i := 0; i < n; i++ {
		result[i] = (left[i] - right[i])
	}
	return result
}

// Element-wise multiplication.
// left[n], right[n] -> result[n].
func AcceleratorVectorMultiplier(n int, left []float64, right []float64) []float64 {
	if n <= 0 || len(left) != n || len(right) != n {
		panic("Invalid vector_multiplier dimensions")
	}
	result := make([]float64, n)
	for i := 0; i < n; i++ {
		result[i] = (left[i] * right[i])
	}
	return result
}

// Element-wise division.
// left[n], right[n] -> result[n].
func AcceleratorVectorDivider(n int, left []float64, right []float64) []float64 {
	if n <= 0 || len(left) != n || len(right) != n {
		panic("Invalid vector_divider dimensions")
	}
	result := make([]float64, n)
	for i := 0; i < n; i++ {
		if !(right[i] != 0.0) {
			panic("vector_divider")
		}
		result[i] = (left[i] / right[i])
	}
	return result
}
