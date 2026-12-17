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
	model "go/library/math/ScalarMath"
	"math"
)

func checkTestScalarMath() {
	{
		actual := []float64{model.AcceleratorScalarLogisticFunction(0.5)}
		expected := []float64{0.6224593312018546}
		if len(actual) != len(expected) {
			panic("Output size")
		}
		for i, value := range expected {
			if !(math.Abs(actual[i]-value) < 1e-10) {
				panic("scalar_logistic_function")
			}
		}
	}
	{
		actual := []float64{model.AcceleratorScalarOneplusFunction(0.5)}
		expected := []float64{1.9740769841801067}
		if len(actual) != len(expected) {
			panic("Output size")
		}
		for i, value := range expected {
			if !(math.Abs(actual[i]-value) < 1e-10) {
				panic("scalar_oneplus_function")
			}
		}
	}
	{
		actual := []float64{model.AcceleratorScalarCoshFunction(0.5)}
		expected := []float64{1.1276259652063807}
		if len(actual) != len(expected) {
			panic("Output size")
		}
		for i, value := range expected {
			if !(math.Abs(actual[i]-value) < 1e-10) {
				panic("scalar_cosh_function")
			}
		}
	}
	{
		actual := []float64{model.AcceleratorScalarSinhFunction(0.5)}
		expected := []float64{0.5210953054937474}
		if len(actual) != len(expected) {
			panic("Output size")
		}
		for i, value := range expected {
			if !(math.Abs(actual[i]-value) < 1e-10) {
				panic("scalar_sinh_function")
			}
		}
	}
	{
		actual := []float64{model.AcceleratorScalarTanhFunction(0.5)}
		expected := []float64{0.46211715726000974}
		if len(actual) != len(expected) {
			panic("Output size")
		}
		for i, value := range expected {
			if !(math.Abs(actual[i]-value) < 1e-10) {
				panic("scalar_tanh_function")
			}
		}
	}
	{
		actual := []float64{model.AcceleratorScalarExponentiatorFunction(0.5)}
		expected := []float64{1.6487212707001282}
		if len(actual) != len(expected) {
			panic("Output size")
		}
		for i, value := range expected {
			if !(math.Abs(actual[i]-value) < 1e-10) {
				panic("scalar_exponentiator_function")
			}
		}
	}
	{
		actual := []float64{model.AcceleratorScalarLogarithmFunction(0.5)}
		expected := []float64{-0.6931471805599453}
		if len(actual) != len(expected) {
			panic("Output size")
		}
		for i, value := range expected {
			if !(math.Abs(actual[i]-value) < 1e-10) {
				panic("scalar_logarithm_function")
			}
		}
	}
	{
		actual := []float64{model.AcceleratorScalarMeanFunction(2, []float64{0.25, 0.625})}
		expected := []float64{0.4375}
		if len(actual) != len(expected) {
			panic("Output size")
		}
		for i, value := range expected {
			if !(math.Abs(actual[i]-value) < 1e-10) {
				panic("scalar_mean_function")
			}
		}
	}
	{
		actual := []float64{model.AcceleratorScalarDeviationFunction(2, []float64{0.25, 0.625}, 0.5)}
		expected := []float64{0.19764235376052372}
		if len(actual) != len(expected) {
			panic("Output size")
		}
		for i, value := range expected {
			if !(math.Abs(actual[i]-value) < 1e-10) {
				panic("scalar_deviation_function")
			}
		}
	}
}

func main() {
	checkTestScalarMath()
}
