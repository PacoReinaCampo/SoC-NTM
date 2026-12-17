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

package outputs

import "go/library/intelligence/training/state/feedback"

// Evaluate uses u[:,j] for transition j, then u[:,k] for the final output.
// A single input column is held over the entire interval.
func Evaluate(s feedback.Plant, u feedback.Matrix, initial []float64, k int) ([]float64, []float64, error) {
	loop, err := s.ClosedLoop()
	if err != nil {
		return nil, nil, err
	}
	if k < 0 || len(u) == 0 || !feedback.Valid(feedback.Matrix{initial}, 1, len(s.A)) ||
		!feedback.Valid(u, len(s.K), len(u[0])) || (len(u[0]) != 1 && len(u[0]) <= k) {
		return nil, nil, feedback.ErrShape
	}
	x := append([]float64(nil), initial...)
	apply := func(l, r feedback.Matrix, t int) []float64 {
		if len(u[0]) == 1 {
			t = 0
		}
		v := make([]float64, len(l))
		for i := range l {
			for j := range x {
				v[i] += l[i][j] * x[j]
			}
			for j := range u {
				v[i] += r[i][j] * u[j][t]
			}
		}
		return v
	}
	for j := 0; j < k; j++ {
		x = apply(loop.A, loop.B, j)
	}
	return x, apply(loop.C, loop.D, k), nil
}

func VectorState(s feedback.Plant, u feedback.Matrix, initial []float64, k int) ([]float64, error) {
	x, _, err := Evaluate(s, u, initial, k)
	return x, err
}
