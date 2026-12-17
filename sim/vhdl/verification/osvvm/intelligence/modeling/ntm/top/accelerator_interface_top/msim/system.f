###################################################################################
##                                            __ _      _     _                  ##
##                                           / _(_)    | |   | |                 ##
##                __ _ _   _  ___  ___ _ __ | |_ _  ___| | __| |                 ##
##               / _` | | | |/ _ \/ _ \ '_ \|  _| |/ _ \ |/ _` |                 ##
##              | (_| | |_| |  __/  __/ | | | | | |  __/ | (_| |                 ##
##               \__, |\__,_|\___|\___|_| |_|_| |_|\___|_|\__,_|                 ##
##                  | |                                                          ##
##                  |_|                                                          ##
##                                                                               ##
##                                                                               ##
##              Peripheral for MPSoC                                             ##
##              Multi-Processor System on Chip                                   ##
##                                                                               ##
###################################################################################
###################################################################################
##                                                                               ##
## Copyright (c) 2015-2016 by the author(s)                                      ##
##                                                                               ##
## Permission is hereby granted, free of charge, to any person obtaining a copy  ##
## of this software and associated documentation files (the "Software"), to deal ##
## in the Software without restriction, including without limitation the rights  ##
## to use, copy, modify, merge, publish, distribute, sublicense, and/or sell     ##
## copies of the Software, and to permit persons to whom the Software is         ##
## furnished to do so, subject to the following conditions:                      ##
##                                                                               ##
## The above copyright notice and this permission notice shall be included in    ##
## all copies or substantial portions of the Software.                           ##
##                                                                               ##
## THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR    ##
## IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,      ##
## FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE   ##
## AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER        ##
## LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, ##
## OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN     ##
## THE SOFTWARE.                                                                 ##
##                                                                               ##
## ============================================================================= ##
## Author(s):                                                                    ##
##   Paco Reina Campo <pacoreinacampo@queenfield.tech>                           ##
##                                                                               ##
###################################################################################

../../../../../../../../../../rtl/vhdl/code/pkg/accelerator_arithmetic_vhdl_pkg.vhd
../../../../../../../../../../rtl/vhdl/code/pkg/accelerator_math_vhdl_pkg.vhd
../../../../../../../../../../rtl/vhdl/code/pkg/accelerator_lstm_controller_vhdl_pkg.vhd
../../../../../../../../../../rtl/vhdl/code/pkg/accelerator_core_vhdl_pkg.vhd
../../../../../../../../../../rtl/vhdl/code/algebra/matrix/accelerator_matrix_vector_product.vhd
../../../../../../../../../../rtl/vhdl/code/arithmetic/float/scalar/accelerator_scalar_float_adder.vhd
../../../../../../../../../../rtl/vhdl/code/arithmetic/float/scalar/accelerator_scalar_float_multiplier.vhd
../../../../../../../../../../rtl/vhdl/code/intelligence/modeling/ntm/top/accelerator_interface_vector.vhd
../../../../../../../../../../verification/procedures/vhdl/library/ntm_accelerator_vectors.vhd
../../../../../../../../../../verification/procedures/vhdl/application/intelligence/ntm_accelerator_intelligence_design.vhd
../../../../../../../../../../verification/osvvm/library/ntm_accelerator_coverage_pkg.vhd
../../../../../../../../../../verification/osvvm/application/intelligence/ntm_accelerator_intelligence_osvvm_design.vhd
../../../../../../../../../../rtl/vhdl/code/algebra/matrix/accelerator_transpose_vector_product.vhd
../../../../../../../../../../rtl/vhdl/code/algebra/tensor/accelerator_tensor_matrix_product.vhd
../../../../../../../../../../rtl/vhdl/code/algebra/vector/accelerator_vector_convolution.vhd
../../../../../../../../../../rtl/vhdl/code/algebra/vector/accelerator_vector_cosine_similarity.vhd
../../../../../../../../../../rtl/vhdl/code/algebra/vector/accelerator_vector_softmax.vhd
../../../../../../../../../../rtl/vhdl/code/algebra/vector/accelerator_vector_summation.vhd
../../../../../../../../../../rtl/vhdl/code/arithmetic/float/matrix/accelerator_matrix_float_adder.vhd
../../../../../../../../../../rtl/vhdl/code/arithmetic/float/matrix/accelerator_matrix_float_divider.vhd
../../../../../../../../../../rtl/vhdl/code/arithmetic/float/matrix/accelerator_matrix_float_multiplier.vhd
../../../../../../../../../../rtl/vhdl/code/arithmetic/float/scalar/accelerator_scalar_float_divider.vhd
../../../../../../../../../../rtl/vhdl/code/arithmetic/float/vector/accelerator_vector_float_adder.vhd
../../../../../../../../../../rtl/vhdl/code/arithmetic/float/vector/accelerator_vector_float_multiplier.vhd
../../../../../../../../../../rtl/vhdl/code/arithmetic/integer/scalar/accelerator_scalar_integer_adder.vhd
../../../../../../../../../../rtl/vhdl/code/intelligence/modeling/lstm/standard/accelerator_activation_gate_vector.vhd
../../../../../../../../../../rtl/vhdl/code/intelligence/modeling/lstm/standard/accelerator_controller.vhd
../../../../../../../../../../rtl/vhdl/code/intelligence/modeling/lstm/standard/accelerator_forget_gate_vector.vhd
../../../../../../../../../../rtl/vhdl/code/intelligence/modeling/lstm/standard/accelerator_hidden_gate_vector.vhd
../../../../../../../../../../rtl/vhdl/code/intelligence/modeling/lstm/standard/accelerator_input_gate_vector.vhd
../../../../../../../../../../rtl/vhdl/code/intelligence/modeling/lstm/standard/accelerator_output_gate_vector.vhd
../../../../../../../../../../rtl/vhdl/code/intelligence/modeling/lstm/standard/accelerator_state_gate_vector.vhd
../../../../../../../../../../rtl/vhdl/code/intelligence/modeling/ntm/memory/accelerator_addressing.vhd
../../../../../../../../../../rtl/vhdl/code/intelligence/modeling/ntm/memory/accelerator_content_based_addressing.vhd
../../../../../../../../../../rtl/vhdl/code/intelligence/modeling/ntm/read_heads/accelerator_reading.vhd
../../../../../../../../../../rtl/vhdl/code/intelligence/modeling/ntm/top/accelerator_interface_matrix.vhd
../../../../../../../../../../rtl/vhdl/code/intelligence/modeling/ntm/top/accelerator_output_vector.vhd
../../../../../../../../../../rtl/vhdl/code/intelligence/modeling/ntm/write_heads/accelerator_erasing.vhd
../../../../../../../../../../rtl/vhdl/code/intelligence/modeling/ntm/write_heads/accelerator_writing.vhd
../../../../../../../../../../rtl/vhdl/code/math/scalar/accelerator_scalar_exponentiator_function.vhd
../../../../../../../../../../rtl/vhdl/code/math/scalar/accelerator_scalar_logistic_function.vhd
../../../../../../../../../../rtl/vhdl/code/math/scalar/accelerator_scalar_tanh_function.vhd
../../../../../../../../../../rtl/vhdl/code/math/vector/accelerator_vector_exponentiator_function.vhd
../../../../../../../../../../rtl/vhdl/code/math/vector/accelerator_vector_logistic_function.vhd
../../../../../../../../../../rtl/vhdl/code/math/vector/accelerator_vector_tanh_function.vhd
../../../../../../../../../../rtl/vhdl/code/intelligence/modeling/ntm/top/accelerator_top.vhd
../../../../../../../../../../verification/osvvm/library/intelligence/ntm_accelerator_intelligence_osvvm_testbench.vhd
