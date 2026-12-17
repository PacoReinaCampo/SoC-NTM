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
	model "go/library/algebra/TensorMath"
	"math"
)

func checkTestTensorAlgebra() {
	{
		actual := model.AcceleratorTensorMultiplication(2, 2, 2, 2, []float64{0.625, 0.125, 0.5, 0.875, 0.375, 0.75, 0.25, 0.625, 0.125, 0.5, 0.875, 0.375, 0.75, 0.25, 0.625, 0.125})
		expected := []float64{0.078125, 0.4375, 0.28125, 0.15625, 0.0625, 0.328125, 0.1875, 0.078125}
		if len(actual) != len(expected) {
			panic("Output size")
		}
		for i, value := range expected {
			if !(math.Abs(actual[i]-value) < 1e-10) {
				panic("tensor_multiplication")
			}
		}
	}
	{
		actual := model.AcceleratorTensorSummation(2, 2, 2, 2, []float64{0.625, 0.125, 0.5, 0.875, 0.375, 0.75, 0.25, 0.625, 0.125, 0.5, 0.875, 0.375, 0.75, 0.25, 0.625, 0.125})
		expected := []float64{0.75, 1.375, 1.125, 0.875, 0.625, 1.25, 1.0, 0.75}
		if len(actual) != len(expected) {
			panic("Output size")
		}
		for i, value := range expected {
			if !(math.Abs(actual[i]-value) < 1e-10) {
				panic("tensor_summation")
			}
		}
	}
	{
		actual := model.AcceleratorTensorConvolution(2, 2, 2, []float64{0.5, 0.875, 0.375, 0.75, 0.25, 0.625, 0.125, 0.5}, []float64{0.625, 0.125, 0.5, 0.875, 0.375, 0.75, 0.25, 0.625})
		expected := []float64{0.3125, 0.609375, 0.484375, 1.390625, 0.34375, 1.125, 0.46875, 1.953125}
		if len(actual) != len(expected) {
			panic("Output size")
		}
		for i, value := range expected {
			if !(math.Abs(actual[i]-value) < 1e-10) {
				panic("tensor_convolution")
			}
		}
	}
	{
		actual := model.AcceleratorTensorIntegration(2, 2, 2, []float64{0.5, 0.875, 0.375, 0.75, 0.25, 0.625, 0.125, 0.5}, 0.5)
		expected := []float64{0.25, 0.6875, 0.875, 1.25, 1.375, 1.6875, 1.75, 2.0}
		if len(actual) != len(expected) {
			panic("Output size")
		}
		for i, value := range expected {
			if !(math.Abs(actual[i]-value) < 1e-10) {
				panic("tensor_integration")
			}
		}
	}
	{
		actual := model.AcceleratorTensorDifferentiation(2, 2, 2, []float64{0.5, 0.875, 0.375, 0.75, 0.25, 0.625, 0.125, 0.5}, 0.5, 0.5, 0.5, 0)
		expected := []float64{0.0, 0.0, 0.0, 0.0, -0.5, -0.5, -0.5, -0.5}
		if len(actual) != len(expected) {
			panic("Output size")
		}
		for i, value := range expected {
			if !(math.Abs(actual[i]-value) < 1e-10) {
				panic("tensor_differentiation")
			}
		}
	}
	{
		actual := model.AcceleratorTensorSoftmax(2, 2, 2, []float64{0.5, 0.875, 0.375, 0.75, 0.25, 0.625, 0.125, 0.5})
		expected := []float64{1.0, 0.5926665999540698, 0.26441947318162606, 0.2778365467729137, 0.1442139676541534, 0.17343764834437203, 0.09518250385938834, 0.12164336908992367}
		if len(actual) != len(expected) {
			panic("Output size")
		}
		for i, value := range expected {
			if !(math.Abs(actual[i]-value) < 1e-10) {
				panic("tensor_softmax")
			}
		}
	}
	{
		actual := model.AcceleratorTensorTranspose(2, 2, 2, []float64{0.5, 0.875, 0.375, 0.75, 0.25, 0.625, 0.125, 0.5})
		expected := []float64{0.5, 0.375, 0.875, 0.75, 0.25, 0.125, 0.625, 0.5}
		if len(actual) != len(expected) {
			panic("Output size")
		}
		for i, value := range expected {
			if !(math.Abs(actual[i]-value) < 1e-10) {
				panic("tensor_transpose")
			}
		}
	}
	{
		actual := model.AcceleratorTensorProduct(2, 2, 2, 2, []float64{0.625, 0.125, 0.5, 0.875, 0.375, 0.75, 0.25, 0.625}, []float64{0.75, 0.25, 0.625, 0.125, 0.5, 0.875, 0.375, 0.75})
		expected := []float64{0.546875, 0.171875, 0.921875, 0.234375, 0.46875, 0.890625, 0.359375, 0.6875}
		if len(actual) != len(expected) {
			panic("Output size")
		}
		for i, value := range expected {
			if !(math.Abs(actual[i]-value) < 1e-10) {
				panic("tensor_product")
			}
		}
	}
	{
		actual := model.AcceleratorTensorInverse(2, 2, []float64{0.0, 0.75, 0.25, 1.625, 0.0, 0.5, 0.875, 1.375})
		expected := []float64{-8.666666666666666, 4.0, 1.3333333333333333, 0.0, -3.142857142857143, 1.1428571428571428, 2.0, 0.0}
		if len(actual) != len(expected) {
			panic("Output size")
		}
		for i, value := range expected {
			if !(math.Abs(actual[i]-value) < 1e-10) {
				panic("tensor_inverse")
			}
		}
	}
	{
		actual := model.AcceleratorTensorMatrixProduct(2, 2, 2, []float64{0.5, 0.875, 0.375, 0.75, 0.25, 0.625, 0.125, 0.5}, []float64{0.625, 0.125, 0.5, 0.875})
		expected := []float64{0.421875, 0.328125, 0.671875, 0.5}
		if len(actual) != len(expected) {
			panic("Output size")
		}
		for i, value := range expected {
			if !(math.Abs(actual[i]-value) < 1e-10) {
				panic("tensor_matrix_product")
			}
		}
	}
	{
		actual := model.AcceleratorTensorMatrixConvolution(2, 2, 2, []float64{0.5, 0.875, 0.375, 0.75, 0.25, 0.625, 0.125, 0.5}, []float64{0.625, 0.125, 0.5, 0.875})
		expected := []float64{1.171875, 1.171875, 1.640625, 3.0}
		if len(actual) != len(expected) {
			panic("Output size")
		}
		for i, value := range expected {
			if !(math.Abs(actual[i]-value) < 1e-10) {
				panic("tensor_matrix_convolution")
			}
		}
	}
}

func main() {
	checkTestTensorAlgebra()
}
