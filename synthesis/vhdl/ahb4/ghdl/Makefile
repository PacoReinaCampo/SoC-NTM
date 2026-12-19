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
##              PU-NTM                                                           ##
##              Synthesis Test Makefile                                          ##
##                                                                               ##
###################################################################################

###################################################################################
##                                                                               ##
## Copyright (c) 2018-2019 by the author(s)                                      ##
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
##   Francisco Javier Reina Campo <pacoreinacampo@queenfield.tech>               ##
##                                                                               ##
###################################################################################

GHDL ?= ghdl

PU = ../../../../rtl/vhdl/code/architecture/pu/common/accelerator_pu.vhd
SOURCES = ../../../../rtl/vhdl/code/pkg/accelerator_arithmetic_vhdl_pkg.vhd \
          ../../../../rtl/vhdl/code/pkg/accelerator_math_vhdl_pkg.vhd \
          ../../../../rtl/vhdl/code/pkg/accelerator_lstm_controller_vhdl_pkg.vhd \
          ../../../../rtl/vhdl/code/pkg/accelerator_core_vhdl_pkg.vhd \
          ../../../../rtl/vhdl/code/algebra/matrix/accelerator_matrix_vector_product.vhd \
          ../../../../rtl/vhdl/code/algebra/matrix/accelerator_transpose_vector_product.vhd \
          ../../../../rtl/vhdl/code/algebra/tensor/accelerator_tensor_matrix_product.vhd \
          ../../../../rtl/vhdl/code/algebra/vector/accelerator_vector_convolution.vhd \
          ../../../../rtl/vhdl/code/algebra/vector/accelerator_vector_cosine_similarity.vhd \
          ../../../../rtl/vhdl/code/algebra/vector/accelerator_vector_softmax.vhd \
          ../../../../rtl/vhdl/code/algebra/vector/accelerator_vector_summation.vhd \
          ../../../../rtl/vhdl/code/arithmetic/float/matrix/accelerator_matrix_float_adder.vhd \
          ../../../../rtl/vhdl/code/arithmetic/float/matrix/accelerator_matrix_float_divider.vhd \
          ../../../../rtl/vhdl/code/arithmetic/float/matrix/accelerator_matrix_float_multiplier.vhd \
          ../../../../rtl/vhdl/code/arithmetic/float/scalar/accelerator_scalar_float_adder.vhd \
          ../../../../rtl/vhdl/code/arithmetic/float/scalar/accelerator_scalar_float_divider.vhd \
          ../../../../rtl/vhdl/code/arithmetic/float/scalar/accelerator_scalar_float_multiplier.vhd \
          ../../../../rtl/vhdl/code/arithmetic/float/vector/accelerator_vector_float_adder.vhd \
          ../../../../rtl/vhdl/code/arithmetic/float/vector/accelerator_vector_float_multiplier.vhd \
          ../../../../rtl/vhdl/code/arithmetic/integer/scalar/accelerator_scalar_integer_adder.vhd \
          ../../../../rtl/vhdl/code/intelligence/modeling/lstm/standard/accelerator_activation_gate_vector.vhd \
          ../../../../rtl/vhdl/code/intelligence/modeling/lstm/standard/accelerator_controller.vhd \
          ../../../../rtl/vhdl/code/intelligence/modeling/lstm/standard/accelerator_forget_gate_vector.vhd \
          ../../../../rtl/vhdl/code/intelligence/modeling/lstm/standard/accelerator_hidden_gate_vector.vhd \
          ../../../../rtl/vhdl/code/intelligence/modeling/lstm/standard/accelerator_input_gate_vector.vhd \
          ../../../../rtl/vhdl/code/intelligence/modeling/lstm/standard/accelerator_output_gate_vector.vhd \
          ../../../../rtl/vhdl/code/intelligence/modeling/lstm/standard/accelerator_state_gate_vector.vhd \
          ../../../../rtl/vhdl/code/intelligence/modeling/ntm/memory/accelerator_addressing.vhd \
          ../../../../rtl/vhdl/code/intelligence/modeling/ntm/memory/accelerator_content_based_addressing.vhd \
          ../../../../rtl/vhdl/code/intelligence/modeling/ntm/read_heads/accelerator_reading.vhd \
          ../../../../rtl/vhdl/code/intelligence/modeling/ntm/top/accelerator_interface_matrix.vhd \
          ../../../../rtl/vhdl/code/intelligence/modeling/ntm/top/accelerator_interface_vector.vhd \
          ../../../../rtl/vhdl/code/intelligence/modeling/ntm/top/accelerator_output_vector.vhd \
          ../../../../rtl/vhdl/code/intelligence/modeling/ntm/write_heads/accelerator_erasing.vhd \
          ../../../../rtl/vhdl/code/intelligence/modeling/ntm/write_heads/accelerator_writing.vhd \
          ../../../../rtl/vhdl/code/math/scalar/accelerator_scalar_exponentiator_function.vhd \
          ../../../../rtl/vhdl/code/math/scalar/accelerator_scalar_logistic_function.vhd \
          ../../../../rtl/vhdl/code/math/scalar/accelerator_scalar_tanh_function.vhd \
          ../../../../rtl/vhdl/code/math/vector/accelerator_vector_exponentiator_function.vhd \
          ../../../../rtl/vhdl/code/math/vector/accelerator_vector_logistic_function.vhd \
          ../../../../rtl/vhdl/code/math/vector/accelerator_vector_tanh_function.vhd \
          ../../../../rtl/vhdl/code/intelligence/modeling/ntm/top/accelerator_top.vhd \
          system_pu.vhd \
          ../../../../rtl/vhdl/code/architecture/pu/interface/ahb4/accelerator_pu_ahb4.vhd

.PHONY: all synthesize clean

all: synthesize

# GHDL 1.0 needs numeric comparisons for the sample address range.
system_pu.vhd: $(PU) Makefile
	sed 's/^use ieee[.]numeric_std[.]all;/& use ieee.numeric_std_unsigned.all;/' $(PU) > $@

# The NTM floating-point model uses real-valued signals. Synthesize the bus, registers and integer ALU.
synthesize: system_pu.vhd
	$(GHDL) --synth --std=08 -gENABLE_ACCELERATOR_TOP=false $(SOURCES) -e accelerator_pu_ahb4 > system.vhd

clean:
	rm -f system_pu.vhd system.vhd
