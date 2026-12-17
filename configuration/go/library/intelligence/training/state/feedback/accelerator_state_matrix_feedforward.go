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

package feedback

import (
	"errors"
	"math"
)

type Matrix [][]float64

// Plant dimensions are K[m,p], A[n,n], B[n,m], C[p,n], D[p,m].
type Plant struct{ K, A, B, C, D Matrix }

var ErrShape = errors.New("invalid or nonfinite state-space data")
var ErrSingular = errors.New("singular feedback loop")

func Valid(a Matrix, n, m int) bool {
	if n == 0 || m == 0 || len(a) != n {
		return false
	}
	for _, row := range a {
		if len(row) != m {
			return false
		}
		for _, x := range row {
			if math.IsNaN(x) || math.IsInf(x, 0) {
				return false
			}
		}
	}
	return true
}

func (s Plant) Check() error {
	n, m, p := len(s.A), len(s.K), len(s.D)
	if !Valid(s.A, n, n) || !Valid(s.B, n, m) || !Valid(s.C, p, n) || !Valid(s.D, p, m) || !Valid(s.K, m, p) {
		return ErrShape
	}
	return nil
}

// Solve (I+D K) Z = rhs using a private augmented matrix.
func (s Plant) solve(rhs Matrix) (Matrix, error) {
	if err := s.Check(); err != nil {
		return nil, err
	}
	p := len(s.D)
	h := make(Matrix, p)
	for i := range h {
		h[i] = make([]float64, p, p+len(rhs[i]))
		h[i][i] = 1
		for j := 0; j < p; j++ {
			for r := range s.K {
				h[i][j] += s.D[i][r] * s.K[r][j]
			}
		}
		h[i] = append(h[i], rhs[i]...)
	}
	for i := range h {
		best := i
		for j := i + 1; j < p; j++ {
			if math.Abs(h[j][i]) > math.Abs(h[best][i]) {
				best = j
			}
		}
		h[i], h[best] = h[best], h[i]
		div := h[i][i]
		if div == 0 {
			return nil, ErrSingular
		}
		for j := i; j < len(h[i]); j++ {
			h[i][j] /= div
		}
		for r := range h {
			if r != i {
				scale := h[r][i]
				for j := i; j < len(h[i]); j++ {
					h[r][j] -= scale * h[i][j]
				}
			}
		}
	}
	for i := range h {
		h[i] = h[i][p:]
	}
	return h, nil
}

func (s Plant) MatrixFeedforward() (Matrix, error) { return s.solve(s.D) }
