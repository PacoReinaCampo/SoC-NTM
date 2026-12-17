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

use state::top::*;
use state::Plant;
fn main() {
    let s = Plant {
        k: vec![vec![1.], vec![-1.]],
        a: vec![vec![1., 2.], vec![0., 1.]],
        b: vec![vec![1., 2.], vec![3., 1.]],
        c: vec![vec![2., -1.]],
        d: vec![vec![2., 1.]],
    };
    let u = vec![vec![1., -2., 3.], vec![2., 1., 0.]];
    let initial = [1., -1.];
    assert_eq!(
        accelerator_state_top(&s, &u, &initial, 2).unwrap(),
        (vec![9., -23.], vec![23.5])
    );
    assert_eq!(
        accelerator_state_top(&s, &u, &initial, 0).unwrap().1,
        vec![3.5]
    );
    let mut scalar = Plant {
        k: vec![vec![1.]],
        a: vec![vec![2.]],
        b: vec![vec![3.]],
        c: vec![vec![4.]],
        d: vec![vec![1.]],
    };
    let held = vec![vec![2.]];
    assert_eq!(
        accelerator_state_top(&scalar, &held, &[0.], 2).unwrap(),
        (vec![-9.], vec![-17.])
    );
    scalar.k[0][0] = 0.;
    assert_eq!(
        accelerator_state_top(&scalar, &held, &[0.], 2).unwrap(),
        (vec![18.], vec![74.])
    );
    let pivot = Plant {
        k: vec![vec![1., 1.]],
        a: vec![vec![1.]],
        b: vec![vec![2.]],
        c: vec![vec![1.], vec![3.]],
        d: vec![vec![-1.], vec![1.]],
    };
    assert_eq!(
        accelerator_state_top(&pivot, &vec![vec![1., 2., 3.]], &[2.], 2).unwrap(),
        (vec![88.], vec![437., -85.])
    );
    println!("PASS top");
}
