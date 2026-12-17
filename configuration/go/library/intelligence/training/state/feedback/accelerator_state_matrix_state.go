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

func (s Plant) correct(base, z Matrix) Matrix {
	out := make(Matrix, len(base))
	for i, row := range base {
		out[i] = append([]float64(nil), row...)
		for q := range z {
			bk := 0.0
			for j := range s.K {
				bk += s.B[i][j] * s.K[j][q]
			}
			for j := range row {
				out[i][j] -= bk * z[q][j]
			}
		}
	}
	return out
}

func (s Plant) MatrixState() (Matrix, error) {
	y, err := s.MatrixOutput()
	if err != nil {
		return nil, err
	}
	return s.correct(s.A, y), nil
}

// ClosedLoop returns a new plant with the feedback absorbed into A, B, C and D.
func (s Plant) ClosedLoop() (Plant, error) {
	c, err := s.MatrixOutput()
	if err != nil {
		return Plant{}, err
	}
	d, err := s.MatrixFeedforward()
	if err != nil {
		return Plant{}, err
	}
	gain := make(Matrix, len(s.K))
	for i := range gain {
		gain[i] = make([]float64, len(c))
	}
	return Plant{gain, s.correct(s.A, c), s.correct(s.B, d), c, d}, nil
}
