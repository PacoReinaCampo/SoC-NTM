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

#[path = "components/accelerator_masked_multi_head_attention.rs"]
pub mod unit_ntm_modeling_ann_components_masked_multi_head_attention;
#[path = "components/accelerator_masked_scaled_dot_product_attention.rs"]
pub mod unit_ntm_modeling_ann_components_masked_scaled_dot_product_attention;
#[path = "components/accelerator_multi_head_attention.rs"]
pub mod unit_ntm_modeling_ann_components_multi_head_attention;
#[path = "components/accelerator_scaled_dot_product_attention.rs"]
pub mod unit_ntm_modeling_ann_components_scaled_dot_product_attention;
#[path = "controller/fnn/accelerator_fnn.rs"]
pub mod unit_ntm_modeling_ann_controller_fnn_fnn;
#[path = "controller/lstm/accelerator_lstm.rs"]
pub mod unit_ntm_modeling_ann_controller_lstm_lstm;
#[path = "functions/accelerator_layer_norm.rs"]
pub mod unit_ntm_modeling_ann_functions_layer_norm;
#[path = "functions/accelerator_positional_encoding.rs"]
pub mod unit_ntm_modeling_ann_functions_positional_encoding;
#[path = "inputs/accelerator_inputs_vector.rs"]
pub mod unit_ntm_modeling_ann_inputs_inputs_vector;
#[path = "inputs/accelerator_keys_vector.rs"]
pub mod unit_ntm_modeling_ann_inputs_keys_vector;
#[path = "inputs/accelerator_queries_vector.rs"]
pub mod unit_ntm_modeling_ann_inputs_queries_vector;
#[path = "inputs/accelerator_values_vector.rs"]
pub mod unit_ntm_modeling_ann_inputs_values_vector;
#[path = "top/accelerator_controller.rs"]
pub mod unit_ntm_modeling_ann_top_controller;
#[path = "top/accelerator_decoder.rs"]
pub mod unit_ntm_modeling_ann_top_decoder;
#[path = "top/accelerator_encoder.rs"]
pub mod unit_ntm_modeling_ann_top_encoder;

#[test]
fn check_model() {
  {
    let actual =
      unit_ntm_modeling_ann_components_scaled_dot_product_attention::accelerator_scaled_dot_product_attention(
        2,
        2,
        2,
        2,
        &[0.625, 0.125, 0.5, 0.875],
        &[0.75, 0.25, 0.625, 0.125],
        &[0.875, 0.375, 0.75, 0.25],
      );
    let expected = &[
      0.8104291564120258,
      0.31042915641202573,
      0.8121547365291932,
      0.3121547365291933,
    ];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "scaled_dot_product_attention");
    }
  }
  {
    let actual = unit_ntm_modeling_ann_components_masked_scaled_dot_product_attention::accelerator_masked_scaled_dot_product_attention(2, 2, 2, 2, &[0.625, 0.125, 0.5, 0.875], &[0.75, 0.25, 0.625, 0.125], &[0.875, 0.375, 0.75, 0.25], &[-1.0, -4.0, -7.0, -3.0]);
    let expected = &[
      0.8686859806906851,
      0.3686859806906852,
      0.7522240123137308,
      0.2522240123137308,
    ];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "masked_scaled_dot_product_attention");
    }
  }
  {
    let actual = unit_ntm_modeling_ann_components_multi_head_attention::accelerator_multi_head_attention(
      2,
      2,
      2,
      2,
      2,
      &[0.75, 0.25, 0.625, 0.125, 0.5, 0.875, 0.375, 0.75],
      &[0.875, 0.375, 0.75, 0.25, 0.625, 0.125, 0.5, 0.875],
      &[0.125, 0.5, 0.875, 0.375, 0.75, 0.25, 0.625, 0.125],
    );
    let expected = &[
      0.4793050287515224,
      0.4409491618747463,
      0.48343796598644795,
      0.4402603390022587,
      0.6895708435879743,
      0.18957084358797424,
      0.6912932689196607,
      0.19129326891966064,
    ];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "multi_head_attention");
    }
  }
  {
    let actual =
      unit_ntm_modeling_ann_components_masked_multi_head_attention::accelerator_masked_multi_head_attention(
        2,
        2,
        2,
        2,
        2,
        &[0.75, 0.25, 0.625, 0.125, 0.5, 0.875, 0.375, 0.75],
        &[0.875, 0.375, 0.75, 0.25, 0.625, 0.125, 0.5, 0.875],
        &[0.125, 0.5, 0.875, 0.375, 0.75, 0.25, 0.625, 0.125],
        &[-2.0, -5.0, -1.0, -4.0],
      );
    let expected = &[
      0.15700760535837743,
      0.49466539910693713,
      0.15769158004650088,
      0.49455140332558317,
      0.7444350848367475,
      0.24443508483674753,
      0.7447215390913907,
      0.24472153909139074,
    ];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "masked_multi_head_attention");
    }
  }
  {
    let actual = unit_ntm_modeling_ann_functions_layer_norm::accelerator_layer_norm(
      2,
      2,
      &[0.375, 0.75, 0.25, 0.625],
      &[0.5, 0.875],
      &[0.625, 0.125],
    );
    let expected = &[
      0.12507109594433585,
      0.9998755820974122,
      0.12507109594433585,
      0.9998755820974122,
    ];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "layer_norm");
    }
  }
  {
    let actual = unit_ntm_modeling_ann_functions_positional_encoding::accelerator_positional_encoding(
      2,
      2,
      &[0.375, 0.75, 0.25, 0.625],
      &[0.5, 0.875, 0.375, 0.75],
    );
    let expected = &[0.875, 1.625, 0.625, 1.375];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "positional_encoding");
    }
  }
  {
    let actual = unit_ntm_modeling_ann_inputs_keys_vector::accelerator_keys_vector(
      2,
      2,
      2,
      &[0.5, 0.875, 0.375, 0.75],
      &[0.625, 0.125, 0.5, 0.875],
    );
    let expected = &[0.359375, 0.640625, 0.578125, 1.09375];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "keys_vector");
    }
  }
  {
    let actual = unit_ntm_modeling_ann_inputs_queries_vector::accelerator_queries_vector(
      2,
      2,
      2,
      &[0.5, 0.875, 0.375, 0.75],
      &[0.625, 0.125, 0.5, 0.875],
    );
    let expected = &[0.359375, 0.640625, 0.578125, 1.09375];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "queries_vector");
    }
  }
  {
    let actual = unit_ntm_modeling_ann_inputs_values_vector::accelerator_values_vector(
      2,
      2,
      2,
      &[0.5, 0.875, 0.375, 0.75],
      &[0.625, 0.125, 0.5, 0.875],
    );
    let expected = &[0.359375, 0.640625, 0.578125, 1.09375];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "values_vector");
    }
  }
  {
    let actual = unit_ntm_modeling_ann_inputs_inputs_vector::accelerator_inputs_vector(
      2,
      2,
      2,
      &[0.5, 0.875, 0.375, 0.75],
      &[0.625, 0.125, 0.5, 0.875],
      &[0.75, 0.25],
    );
    let expected = &[1.109375, 0.890625, 1.328125, 1.34375];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "inputs_vector");
    }
  }
  {
    let actual = unit_ntm_modeling_ann_controller_fnn_fnn::accelerator_fnn(
      2,
      2,
      2,
      2,
      &[0.625, 0.125, 0.5, 0.875],
      &[0.75, 0.25],
      &[0.875, 0.375, 0.75, 0.25],
      &[0.125, 0.5],
      &[0.25, 0.625, 0.125, 0.5],
    );
    let expected = &[1.8125, 1.1640625, 1.595703125, 1.080078125];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "fnn");
    }
  }
  {
    let actual = unit_ntm_modeling_ann_top_encoder::accelerator_encoder(
      2,
      2,
      2,
      &[0.5, 0.875, 0.375, 0.75],
      &[0.625, 0.125, 0.5, 0.875],
      &[0.75, 0.25],
      &[0.875, 0.375, 0.75, 0.25],
      &[0.125, 0.5],
    );
    let expected = &[
      4.362911282202197,
      3.4721621839750583,
      4.019231997924101,
      3.262026850159308,
    ];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "encoder");
    }
  }
  {
    let actual = unit_ntm_modeling_ann_top_decoder::accelerator_decoder(
      2,
      2,
      2,
      2,
      &[0.625, 0.125, 0.5, 0.875],
      &[0.75, 0.25, 0.625, 0.125],
      &[0.875, 0.375, 0.75, 0.25],
      &[0.125, 0.5],
      &[0.25, 0.625, 0.125, 0.5],
      &[0.375, 0.75],
    );
    let expected = &[
      2.2013160959508995,
      2.5448602452282527,
      2.2097321960526215,
      3.652385891703585,
    ];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "decoder");
    }
  }
  {
    let actual = unit_ntm_modeling_ann_top_controller::accelerator_controller(
      2,
      2,
      2,
      2,
      2,
      &[0.75, 0.25, 0.625, 0.125],
      &[0.875, 0.375, 0.75, 0.25],
      &[0.125, 0.5, 0.875, 0.375],
      &[0.25, 0.625],
      &[0.375, 0.75, 0.25, 0.625],
      &[0.5, 0.875],
      &[0.625, 0.125, 0.5, 0.875],
    );
    let expected = &[
      3.3430778363759375,
      3.1158387566631927,
      3.0735327856632733,
      2.8381926251914047,
    ];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "controller");
    }
  }
  {
    let actual = unit_ntm_modeling_ann_controller_lstm_lstm::accelerator_lstm(
      2,
      2,
      &[
        0.375, 0.75, 0.25, 0.625, 0.125, 0.5, 0.875, 0.375, 0.75, 0.25, 0.625, 0.125, 0.5, 0.875, 0.375, 0.75,
      ],
      &[
        0.5, 0.875, 0.375, 0.75, 0.25, 0.625, 0.125, 0.5, 0.875, 0.375, 0.75, 0.25, 0.625, 0.125, 0.5, 0.875,
      ],
      &[0.625, 0.125, 0.5, 0.875, 0.375, 0.75, 0.25, 0.625],
      &[0.75, 0.25],
      &[0.875, 0.375],
      &[0.125, 0.5],
    );
    let expected = &[0.6922681498165542, 0.5957021855465491];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "lstm");
    }
  }

  // Two-position PU-NTM frame.
  {
    let actual = unit_ntm_modeling_ann_functions_positional_encoding::accelerator_positional_encoding_frame(
        2, &[1.0, 1.0], &[0.25, -0.5]);
    let expected = &[1.25, 0.5];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "positional_encoding frame");
    }
  }

  // Two-position PU-NTM frame.
  {
    let actual = unit_ntm_modeling_ann_functions_layer_norm::accelerator_layer_norm_frame(
        2, &[1.0, 1.0], &[1.0, -1.0], &[0.25, -0.5]);
    let expected = &[1.9999644463406283, 1.9999644463406283];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "layer_norm frame");
    }
  }

  // Two-position PU-NTM frame.
  {
    let actual = unit_ntm_modeling_ann_top_controller::accelerator_controller_frame(
        2, 2, 1, 1, 2, 2, &[1.0, 0.5, -0.5, 1.0], &[1.0, -1.0], &[1.0, 0.0, 0.0, 1.0], &[0.0,
        1.0, 1.0, 0.0], &[0.5, 0.0, 0.0, 0.25], &[1.0, 1.0], &[0.5, -0.25], &[0.5], &[1.0,
        -1.0], &[1.0, -1.0], &[0.25, -0.5]);
    let expected = &[0.8914906474564809, 0.5575090141074612];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "controller frame");
    }
  }

  // Two-position PU-NTM frame.
  {
    let actual = unit_ntm_modeling_ann_top_decoder::accelerator_decoder_frame(
        2, 2, 1, 1, 2, 2, &[1.0, 0.5, -0.5, 1.0], &[1.0, -1.0], &[1.0, 0.0, 0.0, 1.0], &[0.0,
        1.0, 1.0, 0.0], &[0.5, 0.0, 0.0, 0.25], &[0.5, -0.25], &[0.5], &[1.0, -1.0],
        &[1.0, -1.0], &[0.25, -0.5], &[1.0, 1.0]);
    let expected = &[0.7513935786809519, 0.3167081425530559];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "decoder frame");
    }
  }

  // Two-position PU-NTM frame.
  {
    let actual = unit_ntm_modeling_ann_top_encoder::accelerator_encoder_frame(
        2, 2, 1, 1, 2, 2, &[1.0, 0.5, -0.5, 1.0], &[1.0, -1.0], &[1.0, 0.0, 0.0, 1.0], &[0.0,
        1.0, 1.0, 0.0], &[0.5, 0.0, 0.0, 0.25], &[1.0, 1.0], &[0.5, -0.25], &[0.5], &[1.0,
        -1.0], &[1.0, -1.0], &[0.25, -0.5]);
    let expected = &[0.9708026193210854, 0.22703260871745434];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "encoder frame");
    }
  }

  // Two-position PU-NTM frame.
  {
    let actual = unit_ntm_modeling_ann_components_scaled_dot_product_attention::accelerator_scaled_dot_product_attention_frame(
        2, 1, 1, 2, &[1.0, -1.0], &[1.0, 0.0, 0.0, 1.0], &[0.5]);
    let expected = &[0.7310585786300049, 0.2689414213699951];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "scaled_dot_product_attention frame");
    }
  }

  // Two-position PU-NTM frame.
  {
    let actual = unit_ntm_modeling_ann_components_masked_multi_head_attention::accelerator_masked_multi_head_attention_frame(
        2, 1, 1, 2, &[1.0, 0.5, -0.5, 1.0], &[1.0, -1.0], &[1.0, 0.0, 0.0, 1.0], &[0.5], &[1.0,
        1.0]);
    let expected = &[0.8655292893150024, -0.09658786794500734];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "masked_multi_head_attention frame");
    }
  }

  // Two-position PU-NTM frame.
  {
    let actual = unit_ntm_modeling_ann_components_multi_head_attention::accelerator_multi_head_attention_frame(
        2, 1, 1, 2, &[1.0, 0.5, -0.5, 1.0], &[1.0, -1.0], &[1.0, 0.0, 0.0, 1.0], &[0.5]);
    let expected = &[0.8655292893150024, -0.09658786794500734];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "multi_head_attention frame");
    }
  }

  // Two-position PU-NTM frame.
  {
    let actual = unit_ntm_modeling_ann_components_masked_scaled_dot_product_attention::accelerator_masked_scaled_dot_product_attention_frame(
        2, 1, 1, 2, &[1.0, -1.0], &[1.0, 0.0, 0.0, 1.0], &[0.5], &[1.0, 1.0]);
    let expected = &[0.7310585786300049, 0.2689414213699951];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "masked_scaled_dot_product_attention frame");
    }
  }

  // Two-position PU-NTM frame with standard products.
  {
    let actual = unit_ntm_modeling_ann_controller_lstm_lstm::accelerator_lstm_frame(
        2, 2, 1, 1, 2, 2, 0, &[1.0, 0.5, -0.5, 1.0], &[1.0, -1.0], &[1.0, 0.0, 0.0, 1.0], &[0.0,
        1.0, 1.0, 0.0], &[0.5, 0.0, 0.0, 0.25], &[1.0, 1.0], &[0.5, -0.25], &[0.5], &[1.0,
        -1.0], &[1.0, -1.0], &[0.25, -0.5], &[0.0, 0.0]);
    let expected = &[0.6962154964367854, -0.05432809051647356, 0.9405901681715804, -0.20482421480982513];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "lstm frame");
    }
  }

  // Two-position PU-NTM frame with causal convolution.
  {
    let actual = unit_ntm_modeling_ann_controller_lstm_lstm::accelerator_lstm_frame(
        2, 2, 1, 1, 2, 2, 1, &[1.0, 0.5, -0.5, 1.0], &[1.0, -1.0], &[1.0, 0.0, 0.0, 1.0], &[0.0,
        1.0, 1.0, 0.0], &[0.5, 0.0, 0.0, 0.25], &[1.0, 1.0], &[0.5, -0.25], &[0.5], &[1.0,
        -1.0], &[1.0, -1.0], &[0.25, -0.5], &[0.0, 0.0]);
    let expected = &[0.7400965990008489, -0.02729747882334623, 0.9813551531326903, -0.058295521623360984];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "lstm frame");
    }
  }

  // Two-position PU-NTM frame with standard products.
  {
    let actual = unit_ntm_modeling_ann_controller_fnn_fnn::accelerator_fnn_frame(
        2, 2, 1, 1, 2, 2, 0, &[1.0, 0.5, -0.5, 1.0], &[1.0, -1.0], &[1.0, 0.0, 0.0, 1.0], &[0.0,
        1.0, 1.0, 0.0], &[0.5, 0.0, 0.0, 0.25], &[1.0, 1.0], &[0.5, -0.25], &[0.5], &[1.0,
        -1.0], &[1.0, -1.0], &[0.25, -0.5]);
    let expected = &[0.9465966702001758, 0.2689414213699951];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "fnn frame");
    }
  }

  // Two-position PU-NTM frame with causal convolution.
  {
    let actual = unit_ntm_modeling_ann_controller_fnn_fnn::accelerator_fnn_frame(
        2, 2, 1, 1, 2, 2, 1, &[1.0, 0.5, -0.5, 1.0], &[1.0, -1.0], &[1.0, 0.0, 0.0, 1.0], &[0.0,
        1.0, 1.0, 0.0], &[0.5, 0.0, 0.0, 0.25], &[1.0, 1.0], &[0.5, -0.25], &[0.5], &[1.0,
        -1.0], &[1.0, -1.0], &[0.25, -0.5]);
    let expected = &[0.9820137900379085, 0.46879062662624377];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "fnn frame");
    }
  }

  // Two-position PU-NTM frame.
  {
    let actual = unit_ntm_modeling_ann_inputs_values_vector::accelerator_values_vector_frame(
        2, 2, &[0.5, 0.0, 0.0, 0.25], &[1.0, -1.0]);
    let expected = &[0.5, -0.25];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "values_vector frame");
    }
  }

  // Two-position PU-NTM frame.
  {
    let actual = unit_ntm_modeling_ann_inputs_queries_vector::accelerator_queries_vector_frame(
        2, &[0.0, 1.0, 1.0, 0.0], &[0.25, -0.5]);
    let expected = &[-0.5, 0.25];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "queries_vector frame");
    }
  }

  // Two-position PU-NTM frame.
  {
    let actual = unit_ntm_modeling_ann_inputs_inputs_vector::accelerator_inputs_vector_frame(
        2, 2, &[1.0, 0.5, -0.5, 1.0], &[1.0, 1.0], &[0.5, -0.25]);
    let expected = &[1.375, 0.5];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "inputs_vector frame");
    }
  }

  // Two-position PU-NTM frame.
  {
    let actual = unit_ntm_modeling_ann_inputs_keys_vector::accelerator_keys_vector_frame(
        2, 2, &[1.0, 0.5, -0.5, 1.0], &[0.5, -0.25]);
    let expected = &[0.375, -0.5];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "keys_vector frame");
    }
  }

  // Two-position PU-NTM frame with all positions masked.
  {
    let actual = unit_ntm_modeling_ann_top_decoder::accelerator_decoder_frame(
        2, 2, 1, 1, 2, 2, &[1.0, 0.5, -0.5, 1.0], &[1.0, -1.0], &[1.0, 0.0, 0.0, 1.0], &[0.0,
        1.0, 1.0, 0.0], &[0.5, 0.0, 0.0, 0.25], &[0.75, -0.25], &[0.75], &[1.0, -1.0],
        &[1.0, -1.0], &[0.25, -0.5], &[0.0, 0.0]);
    let expected = &[0.6513548646660543, 0.34864513533394575];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "decoder frame");
    }
  }

  // Two-position PU-NTM frame with all positions masked.
  {
    let actual = unit_ntm_modeling_ann_components_masked_multi_head_attention::accelerator_masked_multi_head_attention_frame(
        2, 1, 1, 2, &[1.0, 0.5, -0.5, 1.0], &[1.0, -1.0], &[1.0, 0.0, 0.0, 1.0], &[0.75], &[0.0,
        0.0]);
    let expected = &[0.0, 0.0];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "masked_multi_head_attention frame");
    }
  }

  // Two-position PU-NTM frame with all positions masked.
  {
    let actual = unit_ntm_modeling_ann_components_masked_scaled_dot_product_attention::accelerator_masked_scaled_dot_product_attention_frame(
        2, 1, 1, 2, &[1.0, -1.0], &[1.0, 0.0, 0.0, 1.0], &[0.75], &[0.0, 0.0]);
    let expected = &[0.0, 0.0];
    assert_eq!(actual.len(), expected.len());
    for (x, y) in actual.iter().zip(expected) {
      assert!((x - y).abs() < 1e-10, "masked_scaled_dot_product_attention frame");
    }
  }
}
