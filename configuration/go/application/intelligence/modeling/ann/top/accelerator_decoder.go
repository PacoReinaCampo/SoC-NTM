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
	model "go/library/intelligence/modeling/ann/top"
	"math"
)

func checkAcceleratorDecoder() {
	// Two-position PU-NTM frame with all positions masked.
	{
		actual := model.AcceleratorDecoderFrame(
			2, 2, 1, 1, 2, 2, []float64{1.0, 0.5, -0.5, 1.0}, []float64{1.0, -1.0}, []float64{1.0,
				0.0, 0.0, 1.0}, []float64{0.0, 1.0, 1.0, 0.0}, []float64{0.5, 0.0, 0.0, 0.25},
			[]float64{0.75, -0.25}, []float64{0.75}, []float64{1.0, -1.0}, []float64{1.0, -1.0},
			[]float64{0.25, -0.5}, []float64{0.0, 0.0})
		expected := []float64{0.6513548646660543, 0.34864513533394575}
		for i, v := range expected {
			if !(math.Abs(actual[i]-v) < 1e-10) {
				panic("decoder frame")
			}
		}
	}
	// Two-position PU-NTM frame.
	{
		actual := model.AcceleratorDecoderFrame(
			2, 2, 1, 1, 2, 2, []float64{1.0, 0.5, -0.5, 1.0}, []float64{1.0, -1.0}, []float64{1.0,
				0.0, 0.0, 1.0}, []float64{0.0, 1.0, 1.0, 0.0}, []float64{0.5, 0.0, 0.0, 0.25},
			[]float64{0.5, -0.25}, []float64{0.5}, []float64{1.0, -1.0}, []float64{1.0, -1.0},
			[]float64{0.25, -0.5}, []float64{1.0, 1.0})
		expected := []float64{0.7513935786809519, 0.3167081425530559}
		for i, v := range expected {
			if !(math.Abs(actual[i]-v) < 1e-10) {
				panic("decoder frame")
			}
		}
	}
	{
		actual := model.AcceleratorDecoder(2, 2, 2, 2, []float64{0.625, 0.125, 0.5, 0.875}, []float64{0.75, 0.25, 0.625, 0.125}, []float64{0.875, 0.375, 0.75, 0.25}, []float64{0.125, 0.5}, []float64{0.25, 0.625, 0.125, 0.5}, []float64{0.375, 0.75})
		expected := []float64{2.2013160959508995, 2.5448602452282527, 2.2097321960526215, 3.652385891703585}
		if len(actual) != len(expected) {
			panic("Output size")
		}
		for i, value := range expected {
			if !(math.Abs(actual[i]-value) < 1e-10) {
				panic("decoder")
			}
		}
	}
}
