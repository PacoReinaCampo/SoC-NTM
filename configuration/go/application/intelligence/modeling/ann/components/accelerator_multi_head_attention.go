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
	model "go/library/intelligence/modeling/ann/components"
	"math"
)

func checkAcceleratorMultiHeadAttention() {
	// Two-position PU-NTM frame.
	{
		actual := model.AcceleratorMultiHeadAttentionFrame(
			2, 1, 1, 2, []float64{1.0, 0.5, -0.5, 1.0}, []float64{1.0, -1.0}, []float64{1.0, 0.0,
				0.0, 1.0}, []float64{0.5})
		expected := []float64{0.8655292893150024, -0.09658786794500734}
		for i, v := range expected {
			if !(math.Abs(actual[i]-v) < 1e-10) {
				panic("multi_head_attention frame")
			}
		}
	}
	{
		actual := model.AcceleratorMultiHeadAttention(2, 2, 2, 2, 2, []float64{0.75, 0.25, 0.625, 0.125, 0.5, 0.875, 0.375, 0.75}, []float64{0.875, 0.375, 0.75, 0.25, 0.625, 0.125, 0.5, 0.875}, []float64{0.125, 0.5, 0.875, 0.375, 0.75, 0.25, 0.625, 0.125})
		expected := []float64{0.4793050287515224, 0.4409491618747463, 0.48343796598644795, 0.4402603390022587, 0.6895708435879743, 0.18957084358797424, 0.6912932689196607, 0.19129326891966064}
		if len(actual) != len(expected) {
			panic("Output size")
		}
		for i, value := range expected {
			if !(math.Abs(actual[i]-value) < 1e-10) {
				panic("multi_head_attention")
			}
		}
	}
}
