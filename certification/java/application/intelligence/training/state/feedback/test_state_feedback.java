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

package feedback;

import static feedback.accelerator_state_feedback.*;

import java.util.Arrays;
public class test_state_feedback {
  private static void check(double[][] actual, double[][] expected) {
    if (!Arrays.deepEquals(actual, expected))
      throw new AssertionError(Arrays.deepToString(actual));
  }
  public static void main(String[] args) {
    double[][] k = {{1}, {-1}}, a = {{1, 2}, {0, 1}}, b = {{1, 2}, {3, 1}}, c = {{2, -1}},
               d = {{2, 1}}, u = {{1, -2, 3}, {2, 1, 0}};
    double[] x = {1, -1};
    check(accelerator_state_matrix_state(k, a, b, c, d), new double[][] {{2, 1.5}, {-2, 2}});
    check(accelerator_state_matrix_input(k, b, d), new double[][] {{2, 2.5}, {1, 0}});
    check(accelerator_state_matrix_output(k, c, d), new double[][] {{1, -0.5}});
    check(accelerator_state_matrix_feedforward(k, d), new double[][] {{1, 0.5}});
    try {
      k[0][0] = 0;
      accelerator_state_matrix_feedforward(k, d);
      throw new AssertionError("Singular loop accepted");
    } catch (ArithmeticException expected) {
    }
    System.out.println("PASS state feedback");
  }
}
