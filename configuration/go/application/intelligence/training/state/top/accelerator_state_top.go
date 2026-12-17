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
//              Discrete-time state-space model                                  //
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
	"go/library/intelligence/training/state/feedback"
	"go/library/intelligence/training/state/top"
)

type M = feedback.Matrix

func main() {
	s := feedback.Plant{K: M{{1}, {-1}}, A: M{{1, 2}, {0, 1}}, B: M{{1, 2}, {3, 1}}, C: M{{2, -1}}, D: M{{2, 1}}}
	u := M{{1, -2, 3}, {2, 1, 0}}
	x, y, err := top.AcceleratorStateTop(s, u, []float64{1, -1}, 2)
	if err != nil || x[0] != 9 || x[1] != -23 || y[0] != 23.5 {
		panic("trajectory mismatch")
	}
	_, y, err = top.AcceleratorStateTop(s, u, []float64{1, -1}, 0)
	if err != nil || y[0] != 3.5 {
		panic("initial output mismatch")
	}
	scalar := feedback.Plant{K: M{{1}}, A: M{{2}}, B: M{{3}}, C: M{{4}}, D: M{{1}}}
	x, y, err = top.AcceleratorStateTop(scalar, M{{2}}, []float64{0}, 2)
	if err != nil || x[0] != -9 || y[0] != -17 {
		panic("held input mismatch")
	}
	scalar.K[0][0] = 0
	x, y, err = top.AcceleratorStateTop(scalar, M{{2}}, []float64{0}, 2)
	if err != nil || x[0] != 18 || y[0] != 74 {
		panic("open loop mismatch")
	}
	pivot := feedback.Plant{K: M{{1, 1}}, A: M{{1}}, B: M{{2}}, C: M{{1}, {3}}, D: M{{-1}, {1}}}
	x, y, err = top.AcceleratorStateTop(pivot, M{{1, 2, 3}}, []float64{2}, 2)
	if err != nil || x[0] != 88 || y[0] != 437 || y[1] != -85 {
		panic("pivot mismatch")
	}
	println("PASS top")
}
