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

+incdir+../../../../../../../../../../verification/uvm/src
../../../../../../../../../../rtl/verilog/code/arithmetic/float/scalar/accelerator_scalar_float_adder.sv
../../../../../../../../../../rtl/verilog/code/arithmetic/float/scalar/accelerator_scalar_float_multiplier.sv
../../../../../../../../../../rtl/verilog/code/algebra/matrix/accelerator_matrix_vector_product.sv
../../../../../../../../../../rtl/verilog/code/algebra/tensor/accelerator_tensor_matrix_product.sv
../../../../../../../../../../rtl/verilog/code/intelligence/modeling/ntm/top/accelerator_interface_vector.sv
../../../../../../../../../../rtl/verilog/code/intelligence/modeling/ntm/top/accelerator_interface_matrix.sv
../../../../../../../../../../rtl/verilog/code/intelligence/modeling/lstm/standard/accelerator_controller.sv
../../../../../../../../../../rtl/verilog/code/intelligence/modeling/ntm/write_heads/accelerator_erasing.sv
../../../../../../../../../../rtl/verilog/code/intelligence/modeling/ntm/write_heads/accelerator_writing.sv
../../../../../../../../../../rtl/verilog/code/intelligence/modeling/ntm/read_heads/accelerator_reading.sv
../../../../../../../../../../rtl/verilog/code/intelligence/modeling/ntm/memory/accelerator_addressing.sv
../../../../../../../../../../rtl/verilog/code/intelligence/modeling/ntm/top/accelerator_output_vector.sv
../../../../../../../../../../rtl/verilog/code/intelligence/modeling/ntm/top/accelerator_top.sv
../../../../../../../../../../verification/tasks/verilog/library/ntm_accelerator_vectors.sv
../../../../../../../../../../verification/tasks/verilog/library/intelligence/modeling/ntm/top/accelerator_top_stimulus.sv
../../../../../../../../../../verification/uvm/library/ntm_accelerator_uvm_pkg.sv
../../../../../../../../../../verification/uvm/application/intelligence/ntm_accelerator_intelligence_uvm_design.sv
../../../../../../../../../../verification/uvm/library/intelligence/ntm_accelerator_intelligence_uvm_testbench.sv
