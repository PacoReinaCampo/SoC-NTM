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

package main

import (
	model "go/library/algebra/VectorMath"
	"math"
)

func checkTestVectorAlgebra() {
	{
		actual := model.AcceleratorVectorMultiplication(2, 2, []float64{0.375, 0.75, 0.25, 0.625})
		expected := []float64{0.28125, 0.15625}
		if len(actual) != len(expected) {
			panic("Output size")
		}
		for i, value := range expected {
			if !(math.Abs(actual[i]-value) < 1e-10) {
				panic("vector_multiplication")
			}
		}
	}
	{
		actual := model.AcceleratorVectorSummation(2, 2, []float64{0.375, 0.75, 0.25, 0.625})
		expected := []float64{1.125, 0.875}
		if len(actual) != len(expected) {
			panic("Output size")
		}
		for i, value := range expected {
			if !(math.Abs(actual[i]-value) < 1e-10) {
				panic("vector_summation")
			}
		}
	}
	{
		actual := model.AcceleratorVectorConvolution(2, []float64{0.25, 0.625}, []float64{0.375, 0.75})
		expected := []float64{0.09375, 0.421875}
		if len(actual) != len(expected) {
			panic("Output size")
		}
		for i, value := range expected {
			if !(math.Abs(actual[i]-value) < 1e-10) {
				panic("vector_convolution")
			}
		}
	}
	{
		actual := model.AcceleratorVectorIntegration(2, []float64{0.25, 0.625}, 0.5)
		expected := []float64{0.125, 0.4375}
		if len(actual) != len(expected) {
			panic("Output size")
		}
		for i, value := range expected {
			if !(math.Abs(actual[i]-value) < 1e-10) {
				panic("vector_integration")
			}
		}
	}
	{
		actual := model.AcceleratorVectorDifferentiation(2, []float64{0.25, 0.625}, 0.5)
		expected := []float64{0.0, 0.75}
		if len(actual) != len(expected) {
			panic("Output size")
		}
		for i, value := range expected {
			if !(math.Abs(actual[i]-value) < 1e-10) {
				panic("vector_differentiation")
			}
		}
	}
	{
		actual := model.AcceleratorVectorSoftmax(2, []float64{0.25, 0.625})
		expected := []float64{1.0, 0.5926665999540698}
		if len(actual) != len(expected) {
			panic("Output size")
		}
		for i, value := range expected {
			if !(math.Abs(actual[i]-value) < 1e-10) {
				panic("vector_softmax")
			}
		}
	}
	{
		actual := []float64{model.AcceleratorDotProduct(2, []float64{0.25, 0.625}, []float64{0.375, 0.75})}
		expected := []float64{0.5625}
		if len(actual) != len(expected) {
			panic("Output size")
		}
		for i, value := range expected {
			if !(math.Abs(actual[i]-value) < 1e-10) {
				panic("dot_product")
			}
		}
	}
	{
		actual := []float64{model.AcceleratorVectorModule(2, []float64{0.25, 0.625})}
		expected := []float64{0.673145600891813}
		if len(actual) != len(expected) {
			panic("Output size")
		}
		for i, value := range expected {
			if !(math.Abs(actual[i]-value) < 1e-10) {
				panic("vector_module")
			}
		}
	}
	{
		actual := []float64{model.AcceleratorVectorCosineSimilarity(2, []float64{0.25, 0.625}, []float64{0.375, 0.75})}
		expected := []float64{0.9965457582448797}
		if len(actual) != len(expected) {
			panic("Output size")
		}
		for i, value := range expected {
			if !(math.Abs(actual[i]-value) < 1e-10) {
				panic("vector_cosine_similarity")
			}
		}
	}
}

func main() {
	checkTestVectorAlgebra()
}
