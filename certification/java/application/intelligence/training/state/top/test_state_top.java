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

package top;

import static top.accelerator_state_top.*;

import java.util.Arrays;
public class test_state_top {
  private static void check(double[][] actual, double[][] expected) {
    if (!Arrays.deepEquals(actual, expected))
      throw new AssertionError(Arrays.deepToString(actual));
  }
  public static void main(String[] args) {
    double[][] k = {{1}, {-1}}, a = {{1, 2}, {0, 1}}, b = {{1, 2}, {3, 1}}, c = {{2, -1}},
               d = {{2, 1}}, u = {{1, -2, 3}, {2, 1, 0}};
    double[] x = {1, -1};
    check(accelerator_state_top(k, a, b, c, d, u, x, 2), new double[][] {{9, -23}, {23.5}});
    check(accelerator_state_top(k, a, b, c, d, u, x, 0), new double[][] {{1, -1}, {3.5}});
    double[][] one = {{1}}, two = {{2}}, three = {{3}}, four = {{4}};
    check(accelerator_state_top(one, two, three, four, one, two, new double[] {0}, 2),
        new double[][] {{-9}, {-17}});
    check(accelerator_state_top(
              new double[][] {{0}}, two, three, four, one, two, new double[] {0}, 2),
        new double[][] {{18}, {74}});
    check(accelerator_state_top(new double[][] {{1, 1}}, one, two, new double[][] {{1}, {3}},
              new double[][] {{-1}, {1}}, new double[][] {{1, 2, 3}}, new double[] {2}, 2),
        new double[][] {{88}, {437, -85}});
    System.out.println("PASS state top");
  }
}
