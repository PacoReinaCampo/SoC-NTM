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

use crate::{accelerator_state::shape, Error, Matrix, Plant};
/// A single column is a held input. Otherwise u must include the final sample.
pub fn accelerator_state_top(
    s: &Plant,
    u: &Matrix,
    initial: &[f64],
    steps: usize,
) -> Result<(Vec<f64>, Vec<f64>), Error> {
    s.check()?;
    let count = u.first().ok_or(Error::Dimension)?.len();
    shape(u, s.k.len(), count)?;
    if initial.len() != s.a.len() || (count != 1 && count <= steps) {
        return Err(Error::Dimension);
    }
    if initial.iter().any(|x| !x.is_finite()) {
        return Err(Error::NonFinite);
    }
    let c = s.solve(&s.c)?;
    let d = s.solve(&s.d)?;
    let a = s.correct(&s.a, &c);
    let b = s.correct(&s.b, &d);
    let apply = |l: &Matrix, r: &Matrix, x: &[f64], step: usize| -> Vec<f64> {
        let t = if count == 1 { 0 } else { step };
        l.iter()
            .zip(r)
            .map(|(left, right)| {
                left.iter().zip(x).map(|(v, w)| v * w).sum::<f64>()
                    + right.iter().zip(u).map(|(v, row)| v * row[t]).sum::<f64>()
            })
            .collect()
    };
    let mut x = initial.to_vec();
    for t in 0..steps {
        x = apply(&a, &b, &x, t);
    }
    let y = apply(&c, &d, &x, steps);
    Ok((x, y))
}

#[cfg(test)]
mod tests {
    use super::*;
    #[test]
    fn invalid_inputs() {
        let mut s = Plant {
            k: vec![vec![-1.]],
            a: vec![vec![2.]],
            b: vec![vec![3.]],
            c: vec![vec![4.]],
            d: vec![vec![1.]],
        };
        assert_eq!(
            accelerator_state_top(&s, &vec![vec![2.]], &[0.], 2),
            Err(Error::Singular)
        );
        s.k[0][0] = 1.;
        assert_eq!(
            accelerator_state_top(&s, &vec![vec![2., 3.]], &[0.], 2),
            Err(Error::Dimension)
        );
    }
}
