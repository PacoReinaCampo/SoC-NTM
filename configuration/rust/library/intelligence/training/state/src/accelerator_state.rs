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

pub type Matrix = Vec<Vec<f64>>;
#[derive(Debug, PartialEq)]
pub enum Error {
    Dimension,
    Singular,
    NonFinite,
}

/// K[m,p], A[n,n], B[n,m], C[p,n], D[p,m].
#[derive(Clone, Debug)]
pub struct Plant {
    pub k: Matrix,
    pub a: Matrix,
    pub b: Matrix,
    pub c: Matrix,
    pub d: Matrix,
}

pub(crate) fn shape(a: &Matrix, n: usize, m: usize) -> Result<(), Error> {
    if n == 0 || m == 0 || a.len() != n || a.iter().any(|row| row.len() != m) {
        return Err(Error::Dimension);
    }
    if a.iter().flatten().any(|x| !x.is_finite()) {
        return Err(Error::NonFinite);
    }
    Ok(())
}

impl Plant {
    pub fn check(&self) -> Result<(), Error> {
        let (n, m, p) = (self.a.len(), self.k.len(), self.d.len());
        shape(&self.a, n, n)?;
        shape(&self.b, n, m)?;
        shape(&self.c, p, n)?;
        shape(&self.d, p, m)?;
        shape(&self.k, m, p)
    }
    pub(crate) fn correct(&self, base: &Matrix, z: &Matrix) -> Matrix {
        let mut out = base.clone();
        for (row, b) in out.iter_mut().zip(&self.b) {
            for (q, zrow) in z.iter().enumerate() {
                let bk: f64 = b.iter().zip(&self.k).map(|(v, k)| v * k[q]).sum();
                for (x, y) in row.iter_mut().zip(zrow) {
                    *x -= bk * y;
                }
            }
        }
        out
    }
    pub(crate) fn solve(&self, rhs: &Matrix) -> Result<Matrix, Error> {
        self.check()?;
        let p = self.d.len();
        let mut aug = vec![vec![0.0; p]; p];
        for (i, row) in aug.iter_mut().enumerate() {
            row[i] = 1.0;
            for (d, k) in self.d[i].iter().zip(&self.k) {
                for (x, y) in row.iter_mut().zip(k) {
                    *x += d * y;
                }
            }
            row.extend_from_slice(&rhs[i]);
        }
        // Partial pivoting on the output-space loop, without mutating the plant.
        for i in 0..p {
            let mut best = i;
            for j in i + 1..p {
                if aug[j][i].abs() > aug[best][i].abs() {
                    best = j;
                }
            }
            aug.swap(i, best);
            let div = aug[i][i];
            if div == 0.0 {
                return Err(Error::Singular);
            }
            for x in &mut aug[i][i..] {
                *x /= div;
            }
            let pivot = aug[i].clone();
            for (r, row) in aug.iter_mut().enumerate() {
                if r == i {
                    continue;
                }
                let scale = row[i];
                for j in i..row.len() {
                    row[j] -= scale * pivot[j];
                }
            }
        }
        Ok(aug.into_iter().map(|mut row| row.split_off(p)).collect())
    }
}
