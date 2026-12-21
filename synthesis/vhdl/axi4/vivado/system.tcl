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

set sources [list \
  ../../../../rtl/vhdl/code/arithmetic/float/scalar/accelerator_scalar_float_adder.vhd \
  ../../../../rtl/vhdl/code/arithmetic/float/scalar/accelerator_scalar_float_multiplier.vhd \
  ../../../../rtl/vhdl/code/algebra/matrix/accelerator_matrix_vector_product.vhd \
  ../../../../rtl/vhdl/code/algebra/tensor/accelerator_tensor_matrix_product.vhd \
  ../../../../rtl/vhdl/code/intelligence/modeling/ntm/top/accelerator_interface_vector.vhd \
  ../../../../rtl/vhdl/code/intelligence/modeling/ntm/top/accelerator_interface_matrix.vhd \
  ../../../../rtl/vhdl/code/intelligence/modeling/lstm/standard/accelerator_controller.vhd \
  ../../../../rtl/vhdl/code/intelligence/modeling/ntm/write_heads/accelerator_erasing.vhd \
  ../../../../rtl/vhdl/code/intelligence/modeling/ntm/write_heads/accelerator_writing.vhd \
  ../../../../rtl/vhdl/code/intelligence/modeling/ntm/read_heads/accelerator_reading.vhd \
  ../../../../rtl/vhdl/code/intelligence/modeling/ntm/memory/accelerator_addressing.vhd \
  ../../../../rtl/vhdl/code/intelligence/modeling/ntm/top/accelerator_output_vector.vhd \
  ../../../../rtl/vhdl/code/intelligence/modeling/ntm/top/accelerator_top.vhd \
  ../../../../rtl/vhdl/code/arithmetic/integer/scalar/accelerator_scalar_integer_adder.vhd \
  ../../../../rtl/vhdl/code/architecture/pu/common/accelerator_pu.vhd \
  ../../../../rtl/vhdl/code/architecture/pu/interface/axi4/accelerator_pu_axi4.vhd]

read_vhdl -vhdl2008 $sources
read_xdc system.xdc

synth_design -part xc7z020clg484-1 -mode out_of_context -top accelerator_pu_axi4 -generic ENABLE_ACCELERATOR_TOP=true

opt_design
place_design
phys_opt_design -directive Explore
route_design -directive Explore

report_utilization -file utilization.rpt
report_timing_summary -file timing.rpt
report_clock_utilization -file clocks.rpt
report_route_status -file route.rpt

write_edif -force system.edif
write_checkpoint -force system.dcp

# A completed route can still violate setup or hold.
foreach delay_type {max min} {
  set worst_path [get_timing_paths -delay_type $delay_type -max_paths 1]
  if {[llength $worst_path]} {
    puts "Worst $delay_type slack (ns) = [get_property SLACK $worst_path]"
  }
  if {![llength $worst_path] || [get_property SLACK $worst_path] < 0.0} {
    error "Timing check failed ($delay_type). See timing.rpt."
  }
}

close_project
