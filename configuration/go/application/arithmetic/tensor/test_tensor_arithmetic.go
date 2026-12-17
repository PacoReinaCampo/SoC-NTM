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
	model "go/library/arithmetic/TensorArithmetic"
	"math"
)

func checkTestTensorArithmetic() {
	{
		actual := model.AcceleratorTensorAdder(2, 2, 2, []float64{0.5, 0.875, 0.375, 0.75, 0.25, 0.625, 0.125, 0.5}, []float64{0.625, 0.125, 0.5, 0.875, 0.375, 0.75, 0.25, 0.625})
		expected := []float64{1.125, 1.0, 0.875, 1.625, 0.625, 1.375, 0.375, 1.125}
		if len(actual) != len(expected) {
			panic("Output size")
		}
		for i, value := range expected {
			if !(math.Abs(actual[i]-value) < 1e-10) {
				panic("tensor_adder")
			}
		}
	}
	{
		actual := model.AcceleratorTensorSubtractor(2, 2, 2, []float64{0.5, 0.875, 0.375, 0.75, 0.25, 0.625, 0.125, 0.5}, []float64{0.625, 0.125, 0.5, 0.875, 0.375, 0.75, 0.25, 0.625})
		expected := []float64{-0.125, 0.75, -0.125, -0.125, -0.125, -0.125, -0.125, -0.125}
		if len(actual) != len(expected) {
			panic("Output size")
		}
		for i, value := range expected {
			if !(math.Abs(actual[i]-value) < 1e-10) {
				panic("tensor_subtractor")
			}
		}
	}
	{
		actual := model.AcceleratorTensorMultiplier(2, 2, 2, []float64{0.5, 0.875, 0.375, 0.75, 0.25, 0.625, 0.125, 0.5}, []float64{0.625, 0.125, 0.5, 0.875, 0.375, 0.75, 0.25, 0.625})
		expected := []float64{0.3125, 0.109375, 0.1875, 0.65625, 0.09375, 0.46875, 0.03125, 0.3125}
		if len(actual) != len(expected) {
			panic("Output size")
		}
		for i, value := range expected {
			if !(math.Abs(actual[i]-value) < 1e-10) {
				panic("tensor_multiplier")
			}
		}
	}
	{
		actual := model.AcceleratorTensorDivider(2, 2, 2, []float64{0.5, 0.875, 0.375, 0.75, 0.25, 0.625, 0.125, 0.5}, []float64{0.625, 0.125, 0.5, 0.875, 0.375, 0.75, 0.25, 0.625})
		expected := []float64{0.8, 7.0, 0.75, 0.8571428571428571, 0.6666666666666666, 0.8333333333333334, 0.5, 0.8}
		if len(actual) != len(expected) {
			panic("Output size")
		}
		for i, value := range expected {
			if !(math.Abs(actual[i]-value) < 1e-10) {
				panic("tensor_divider")
			}
		}
	}
}

func main() {
	checkTestTensorArithmetic()
}
