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
	model "go/library/intelligence/modeling/ntm/memory"
	"math"
)

func checkAcceleratorAddressing() {
	// PU-NTM asymmetric multi-head case.
	{
		actual := model.AcceleratorAddressingFrame(
			3, 2, 2, []float64{0.25, 0.25, 0.375, 0.0}, []float64{0.25, 0.125}, []float64{0.5, 0.5},
			[]float64{0.0, 0.25, 0.5, 0.0, 0.5, 0.0}, []float64{1.0, 1.25}, []float64{0.375,
				0.125, 0.375, 0.5, 0.5, 0.0}, []float64{0.375, 0.0, 0.0, 0.25, 0.375, 0.25})
		expected := []float64{0.0, 0.29691404641046865, 0.7030859535895313, 0.0, 0.4551059056587813, 0.5448940943412186}
		for i, v := range expected {
			if !(math.Abs(actual[i]-v) < 1e-10) {
				panic("addressing frame")
			}
		}
	}
	// PU-NTM reset case.
	{
		actual := model.AcceleratorAddressingFrame(
			2, 1, 1, []float64{0.375}, []float64{0.0}, []float64{0.25}, []float64{0.375, 0.125},
			[]float64{0.0}, []float64{0.25, 0.125}, []float64{0.375, 0.375})
		expected := []float64{0.5, 0.5}
		for i, v := range expected {
			if !(math.Abs(actual[i]-v) < 1e-10) {
				panic("addressing frame")
			}
		}
	}
	{
		actual := model.AcceleratorAddressing(2, 2, []float64{0.375, 0.75}, 0.5, 0.5, []float64{0.75, 0.25}, 1.25, []float64{0.125, 0.5, 0.875, 0.375}, []float64{0.25, 0.625})
		expected := []float64{0.4401839684682953, 0.5598160315317047}
		if len(actual) != len(expected) {
			panic("Output size")
		}
		for i, value := range expected {
			if !(math.Abs(actual[i]-value) < 1e-10) {
				panic("addressing")
			}
		}
	}
}

func main() {
	checkAcceleratorAddressing()
	checkAcceleratorMatrixContentBasedAddressing()
	checkAcceleratorVectorContentBasedAddressing()
}
