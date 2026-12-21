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

SV2V ?= sv2v
YOSYS ?= yosys

SOURCES = ../../../../rtl/verilog/code/arithmetic/float/scalar/accelerator_scalar_float_adder.sv \
          ../../../../rtl/verilog/code/arithmetic/float/scalar/accelerator_scalar_float_multiplier.sv \
          ../../../../rtl/verilog/code/algebra/matrix/accelerator_matrix_vector_product.sv \
          ../../../../rtl/verilog/code/algebra/tensor/accelerator_tensor_matrix_product.sv \
          ../../../../rtl/verilog/code/intelligence/modeling/ntm/top/accelerator_interface_vector.sv \
          ../../../../rtl/verilog/code/intelligence/modeling/ntm/top/accelerator_interface_matrix.sv \
          ../../../../rtl/verilog/code/intelligence/modeling/lstm/standard/accelerator_controller.sv \
          ../../../../rtl/verilog/code/intelligence/modeling/ntm/write_heads/accelerator_erasing.sv \
          ../../../../rtl/verilog/code/intelligence/modeling/ntm/write_heads/accelerator_writing.sv \
          ../../../../rtl/verilog/code/intelligence/modeling/ntm/read_heads/accelerator_reading.sv \
          ../../../../rtl/verilog/code/intelligence/modeling/ntm/memory/accelerator_addressing.sv \
          ../../../../rtl/verilog/code/intelligence/modeling/ntm/top/accelerator_output_vector.sv \
          ../../../../rtl/verilog/code/intelligence/modeling/ntm/top/accelerator_top.sv \
          ../../../../rtl/verilog/code/arithmetic/integer/scalar/accelerator_scalar_integer_adder.sv \
          ../../../../rtl/verilog/code/architecture/pu/common/accelerator_pu.sv \
          ../../../../rtl/verilog/code/architecture/pu/interface/ahb4/accelerator_pu_ahb4.sv

.PHONY: all synthesize clean

all: synthesize

synthesize:
	$(SV2V) $(SOURCES) > system.v
	$(YOSYS) -s system.ys

clean:
	rm -f system.v system.edif abc.history
