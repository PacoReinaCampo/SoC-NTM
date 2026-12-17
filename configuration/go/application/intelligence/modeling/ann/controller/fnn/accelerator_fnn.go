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
	model "go/library/intelligence/modeling/ann/controller/fnn"
	"math"
)

func checkAcceleratorFnn() {
	// Two-position PU-NTM frame with causal convolution.
	{
		actual := model.AcceleratorFnnFrame(
			2, 2, 1, 1, 2, 2, 1, []float64{1.0, 0.5, -0.5, 1.0}, []float64{1.0, -1.0},
			[]float64{1.0, 0.0, 0.0, 1.0}, []float64{0.0, 1.0, 1.0, 0.0}, []float64{0.5, 0.0,
				0.0, 0.25}, []float64{1.0, 1.0}, []float64{0.5, -0.25}, []float64{0.5},
			[]float64{1.0, -1.0}, []float64{1.0, -1.0}, []float64{0.25, -0.5})
		expected := []float64{0.9820137900379085, 0.46879062662624377}
		for i, v := range expected {
			if !(math.Abs(actual[i]-v) < 1e-10) {
				panic("fnn frame")
			}
		}
	}
	// Two-position PU-NTM frame with standard products.
	{
		actual := model.AcceleratorFnnFrame(
			2, 2, 1, 1, 2, 2, 0, []float64{1.0, 0.5, -0.5, 1.0}, []float64{1.0, -1.0},
			[]float64{1.0, 0.0, 0.0, 1.0}, []float64{0.0, 1.0, 1.0, 0.0}, []float64{0.5, 0.0,
				0.0, 0.25}, []float64{1.0, 1.0}, []float64{0.5, -0.25}, []float64{0.5},
			[]float64{1.0, -1.0}, []float64{1.0, -1.0}, []float64{0.25, -0.5})
		expected := []float64{0.9465966702001758, 0.2689414213699951}
		for i, v := range expected {
			if !(math.Abs(actual[i]-v) < 1e-10) {
				panic("fnn frame")
			}
		}
	}
	{
		actual := model.AcceleratorFnn(2, 2, 2, 2, []float64{0.625, 0.125, 0.5, 0.875}, []float64{0.75, 0.25}, []float64{0.875, 0.375, 0.75, 0.25}, []float64{0.125, 0.5}, []float64{0.25, 0.625, 0.125, 0.5})
		expected := []float64{1.8125, 1.1640625, 1.595703125, 1.080078125}
		if len(actual) != len(expected) {
			panic("Output size")
		}
		for i, value := range expected {
			if !(math.Abs(actual[i]-value) < 1e-10) {
				panic("fnn")
			}
		}
	}
}

func main() {
	checkAcceleratorFnn()
}
