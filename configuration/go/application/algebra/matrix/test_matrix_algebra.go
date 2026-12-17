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

package main

import (
	model "go/library/algebra/MatrixMath"
	"math"
)

func checkTestMatrixAlgebra() {
	{
		actual := model.AcceleratorMatrixMultiplication(2, 2, 2, []float64{0.5, 0.875, 0.375, 0.75, 0.25, 0.625, 0.125, 0.5})
		expected := []float64{0.4375, 0.28125, 0.15625, 0.0625}
		if len(actual) != len(expected) {
			panic("Output size")
		}
		for i, value := range expected {
			if !(math.Abs(actual[i]-value) < 1e-10) {
				panic("matrix_multiplication")
			}
		}
	}
	{
		actual := model.AcceleratorMatrixSummation(2, 2, 2, []float64{0.5, 0.875, 0.375, 0.75, 0.25, 0.625, 0.125, 0.5})
		expected := []float64{1.375, 1.125, 0.875, 0.625}
		if len(actual) != len(expected) {
			panic("Output size")
		}
		for i, value := range expected {
			if !(math.Abs(actual[i]-value) < 1e-10) {
				panic("matrix_summation")
			}
		}
	}
	{
		actual := model.AcceleratorMatrixConvolution(2, 2, []float64{0.375, 0.75, 0.25, 0.625}, []float64{0.5, 0.875, 0.375, 0.75})
		expected := []float64{0.1875, 0.703125, 0.265625, 1.09375}
		if len(actual) != len(expected) {
			panic("Output size")
		}
		for i, value := range expected {
			if !(math.Abs(actual[i]-value) < 1e-10) {
				panic("matrix_convolution")
			}
		}
	}
	{
		actual := model.AcceleratorMatrixIntegration(2, 2, []float64{0.375, 0.75, 0.25, 0.625}, 0.5)
		expected := []float64{0.1875, 0.5625, 0.6875, 1.0}
		if len(actual) != len(expected) {
			panic("Output size")
		}
		for i, value := range expected {
			if !(math.Abs(actual[i]-value) < 1e-10) {
				panic("matrix_integration")
			}
		}
	}
	{
		actual := model.AcceleratorMatrixDifferentiation(2, 2, []float64{0.375, 0.75, 0.25, 0.625}, 0.5, 0.5, 0)
		expected := []float64{0.0, 0.0, -0.25, -0.25}
		if len(actual) != len(expected) {
			panic("Output size")
		}
		for i, value := range expected {
			if !(math.Abs(actual[i]-value) < 1e-10) {
				panic("matrix_differentiation")
			}
		}
	}
	{
		actual := model.AcceleratorMatrixSoftmax(2, 2, []float64{0.375, 0.75, 0.25, 0.625})
		expected := []float64{1.0, 0.5926665999540698, 0.2644194731816261, 0.2778365467729137}
		if len(actual) != len(expected) {
			panic("Output size")
		}
		for i, value := range expected {
			if !(math.Abs(actual[i]-value) < 1e-10) {
				panic("matrix_softmax")
			}
		}
	}
	{
		actual := model.AcceleratorMatrixTranspose(2, 2, []float64{0.375, 0.75, 0.25, 0.625})
		expected := []float64{0.375, 0.25, 0.75, 0.625}
		if len(actual) != len(expected) {
			panic("Output size")
		}
		for i, value := range expected {
			if !(math.Abs(actual[i]-value) < 1e-10) {
				panic("matrix_transpose")
			}
		}
	}
	{
		actual := model.AcceleratorMatrixProduct(2, 2, 2, []float64{0.5, 0.875, 0.375, 0.75}, []float64{0.625, 0.125, 0.5, 0.875})
		expected := []float64{0.75, 0.828125, 0.609375, 0.703125}
		if len(actual) != len(expected) {
			panic("Output size")
		}
		for i, value := range expected {
			if !(math.Abs(actual[i]-value) < 1e-10) {
				panic("matrix_product")
			}
		}
	}
	{
		actual := model.AcceleratorMatrixInverse(2, []float64{0.0, 0.625, 0.125, 1.5})
		expected := []float64{-19.200000000000003, 8.0, 1.6, 0.0}
		if len(actual) != len(expected) {
			panic("Output size")
		}
		for i, value := range expected {
			if !(math.Abs(actual[i]-value) < 1e-10) {
				panic("matrix_inverse")
			}
		}
	}
	{
		actual := model.AcceleratorTransposeVectorProduct(2, 2, []float64{0.375, 0.75}, []float64{0.5, 0.875})
		expected := []float64{0.1875, 0.328125, 0.375, 0.65625}
		if len(actual) != len(expected) {
			panic("Output size")
		}
		for i, value := range expected {
			if !(math.Abs(actual[i]-value) < 1e-10) {
				panic("transpose_vector_product")
			}
		}
	}
	{
		actual := model.AcceleratorMatrixVectorProduct(2, 2, []float64{0.375, 0.75, 0.25, 0.625}, []float64{0.5, 0.875})
		expected := []float64{0.84375, 0.671875}
		if len(actual) != len(expected) {
			panic("Output size")
		}
		for i, value := range expected {
			if !(math.Abs(actual[i]-value) < 1e-10) {
				panic("matrix_vector_product")
			}
		}
	}
	{
		actual := model.AcceleratorMatrixVectorConvolution(2, 2, []float64{0.375, 0.75, 0.25, 0.625}, []float64{0.5, 0.875})
		expected := []float64{0.890625, 1.546875}
		if len(actual) != len(expected) {
			panic("Output size")
		}
		for i, value := range expected {
			if !(math.Abs(actual[i]-value) < 1e-10) {
				panic("matrix_vector_convolution")
			}
		}
	}
}

func main() {
	checkTestMatrixAlgebra()
}
