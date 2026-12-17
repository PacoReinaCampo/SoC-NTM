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
	model "go/library/math/MatrixMath"
	"math"
)

func checkTestMatrixMath() {
	{
		actual := model.AcceleratorMatrixLogisticFunction(2, 2, []float64{0.375, 0.75, 0.25, 0.625})
		expected := []float64{0.5926665999540697, 0.679178699175393, 0.5621765008857981, 0.6513548646660542}
		if len(actual) != len(expected) {
			panic("Output size")
		}
		for i, value := range expected {
			if !(math.Abs(actual[i]-value) < 1e-10) {
				panic("matrix_logistic_function")
			}
		}
	}
	{
		actual := model.AcceleratorMatrixOneplusFunction(2, 2, []float64{0.375, 0.75, 0.25, 0.625})
		expected := []float64{1.8981232641398402, 2.1368710061149, 1.8259394198788437, 2.0537006782765186}
		if len(actual) != len(expected) {
			panic("Output size")
		}
		for i, value := range expected {
			if !(math.Abs(actual[i]-value) < 1e-10) {
				panic("matrix_oneplus_function")
			}
		}
	}
	{
		actual := model.AcceleratorMatrixCoshFunction(2, 2, []float64{0.375, 0.75, 0.25, 0.625})
		expected := []float64{1.0711403467045868, 1.2946832846768448, 1.0314130998795732, 1.2017536929756063}
		if len(actual) != len(expected) {
			panic("Output size")
		}
		for i, value := range expected {
			if !(math.Abs(actual[i]-value) < 1e-10) {
				panic("matrix_cosh_function")
			}
		}
	}
	{
		actual := model.AcceleratorMatrixSinhFunction(2, 2, []float64{0.375, 0.75, 0.25, 0.625})
		expected := []float64{0.38385106791361456, 0.82231673193583, 0.2526123168081683, 0.666492264456616}
		if len(actual) != len(expected) {
			panic("Output size")
		}
		for i, value := range expected {
			if !(math.Abs(actual[i]-value) < 1e-10) {
				panic("matrix_sinh_function")
			}
		}
	}
	{
		actual := model.AcceleratorMatrixTanhFunction(2, 2, []float64{0.375, 0.75, 0.25, 0.625})
		expected := []float64{0.35835739835078595, 0.6351489523872873, 0.24491866240370913, 0.5545997223493823}
		if len(actual) != len(expected) {
			panic("Output size")
		}
		for i, value := range expected {
			if !(math.Abs(actual[i]-value) < 1e-10) {
				panic("matrix_tanh_function")
			}
		}
	}
	{
		actual := model.AcceleratorMatrixExponentiatorFunction(2, 2, []float64{0.375, 0.75, 0.25, 0.625})
		expected := []float64{1.4549914146182013, 2.117000016612675, 1.2840254166877414, 1.8682459574322223}
		if len(actual) != len(expected) {
			panic("Output size")
		}
		for i, value := range expected {
			if !(math.Abs(actual[i]-value) < 1e-10) {
				panic("matrix_exponentiator_function")
			}
		}
	}
	{
		actual := model.AcceleratorMatrixLogarithmFunction(2, 2, []float64{0.375, 0.75, 0.25, 0.625})
		expected := []float64{-0.9808292530117262, -0.2876820724517809, -1.3862943611198906, -0.4700036292457356}
		if len(actual) != len(expected) {
			panic("Output size")
		}
		for i, value := range expected {
			if !(math.Abs(actual[i]-value) < 1e-10) {
				panic("matrix_logarithm_function")
			}
		}
	}
	{
		actual := model.AcceleratorMatrixMeanFunction(2, 2, 2, []float64{0.5, 0.875, 0.375, 0.75, 0.25, 0.625, 0.125, 0.5})
		expected := []float64{0.6875, 0.5625, 0.4375, 0.3125}
		if len(actual) != len(expected) {
			panic("Output size")
		}
		for i, value := range expected {
			if !(math.Abs(actual[i]-value) < 1e-10) {
				panic("matrix_mean_function")
			}
		}
	}
	{
		actual := model.AcceleratorMatrixDeviationFunction(2, 2, 2, []float64{0.5, 0.875, 0.375, 0.75, 0.25, 0.625, 0.125, 0.5}, []float64{0.625, 0.125, 0.5, 0.875})
		expected := []float64{0.19764235376052372, 0.4759858191164943, 0.19764235376052372, 0.5929270612815711}
		if len(actual) != len(expected) {
			panic("Output size")
		}
		for i, value := range expected {
			if !(math.Abs(actual[i]-value) < 1e-10) {
				panic("matrix_deviation_function")
			}
		}
	}
}

func main() {
	checkTestMatrixMath()
}
