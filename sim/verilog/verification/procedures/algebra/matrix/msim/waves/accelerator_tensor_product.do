onerror {resume}

quietly WaveActivateNextPane {} 0

add wave -noupdate -divider {=========================================}
add wave -noupdate -divider {ACCELERATOR TENSOR PRODUCT TEST}
add wave -noupdate -divider {=========================================}

add wave -noupdate /accelerator_algebra_testbench/tensor_product/clk
add wave -noupdate /accelerator_algebra_testbench/tensor_product/rst
add wave -noupdate /accelerator_algebra_testbench/tensor_product/start
add wave -noupdate /accelerator_algebra_testbench/tensor_product/size_a_i_in
add wave -noupdate /accelerator_algebra_testbench/tensor_product/size_a_j_in
add wave -noupdate /accelerator_algebra_testbench/tensor_product/size_a_k_in
add wave -noupdate /accelerator_algebra_testbench/tensor_product/size_b_i_in
add wave -noupdate /accelerator_algebra_testbench/tensor_product/size_b_j_in
add wave -noupdate /accelerator_algebra_testbench/tensor_product/size_b_k_in
add wave -noupdate /accelerator_algebra_testbench/tensor_product/data_a_in_i_enable
add wave -noupdate /accelerator_algebra_testbench/tensor_product/data_a_in_j_enable
add wave -noupdate /accelerator_algebra_testbench/tensor_product/data_a_in_k_enable
add wave -noupdate /accelerator_algebra_testbench/tensor_product/data_a_in
add wave -noupdate /accelerator_algebra_testbench/tensor_product/data_b_in_i_enable
add wave -noupdate /accelerator_algebra_testbench/tensor_product/data_b_in_j_enable
add wave -noupdate /accelerator_algebra_testbench/tensor_product/data_b_in_k_enable
add wave -noupdate /accelerator_algebra_testbench/tensor_product/data_b_in
add wave -noupdate /accelerator_algebra_testbench/tensor_product/data_i_enable
add wave -noupdate /accelerator_algebra_testbench/tensor_product/data_j_enable
add wave -noupdate /accelerator_algebra_testbench/tensor_product/data_k_enable
add wave -noupdate /accelerator_algebra_testbench/tensor_product/ready
add wave -noupdate /accelerator_algebra_testbench/tensor_product/data_out_i_enable
add wave -noupdate /accelerator_algebra_testbench/tensor_product/data_out_j_enable
add wave -noupdate /accelerator_algebra_testbench/tensor_product/data_out_k_enable
add wave -noupdate /accelerator_algebra_testbench/tensor_product/data_out

add wave -noupdate /accelerator_algebra_testbench/accelerator_tensor_product_test/tensor_product/product_ctrl_fsm_int

add wave -noupdate /accelerator_algebra_testbench/accelerator_tensor_product_test/tensor_product/index_i_loop
add wave -noupdate /accelerator_algebra_testbench/accelerator_tensor_product_test/tensor_product/index_j_loop
add wave -noupdate /accelerator_algebra_testbench/accelerator_tensor_product_test/tensor_product/index_k_loop
add wave -noupdate /accelerator_algebra_testbench/accelerator_tensor_product_test/tensor_product/index_m_loop

add wave -noupdate /accelerator_algebra_testbench/accelerator_tensor_product_test/tensor_product/data_a_in_i_product_int
add wave -noupdate /accelerator_algebra_testbench/accelerator_tensor_product_test/tensor_product/data_a_in_j_product_int
add wave -noupdate /accelerator_algebra_testbench/accelerator_tensor_product_test/tensor_product/data_a_in_k_product_int
add wave -noupdate /accelerator_algebra_testbench/accelerator_tensor_product_test/tensor_product/data_b_in_i_product_int
add wave -noupdate /accelerator_algebra_testbench/accelerator_tensor_product_test/tensor_product/data_b_in_j_product_int
add wave -noupdate /accelerator_algebra_testbench/accelerator_tensor_product_test/tensor_product/data_b_in_k_product_int

add wave -noupdate /accelerator_algebra_testbench/accelerator_tensor_product_test/tensor_product/start_scalar_float_adder
add wave -noupdate /accelerator_algebra_testbench/accelerator_tensor_product_test/tensor_product/operation_scalar_float_adder
add wave -noupdate /accelerator_algebra_testbench/accelerator_tensor_product_test/tensor_product/data_a_in_scalar_float_adder
add wave -noupdate /accelerator_algebra_testbench/accelerator_tensor_product_test/tensor_product/data_b_in_scalar_float_adder
add wave -noupdate /accelerator_algebra_testbench/accelerator_tensor_product_test/tensor_product/ready_scalar_float_adder
add wave -noupdate /accelerator_algebra_testbench/accelerator_tensor_product_test/tensor_product/data_out_scalar_float_adder
add wave -noupdate /accelerator_algebra_testbench/accelerator_tensor_product_test/tensor_product/overflow_out_scalar_float_adder

add wave -noupdate /accelerator_algebra_testbench/accelerator_tensor_product_test/tensor_product/start_scalar_float_multiplier
add wave -noupdate /accelerator_algebra_testbench/accelerator_tensor_product_test/tensor_product/data_a_in_scalar_float_multiplier
add wave -noupdate /accelerator_algebra_testbench/accelerator_tensor_product_test/tensor_product/data_b_in_scalar_float_multiplier
add wave -noupdate /accelerator_algebra_testbench/accelerator_tensor_product_test/tensor_product/ready_scalar_float_multiplier
add wave -noupdate /accelerator_algebra_testbench/accelerator_tensor_product_test/tensor_product/data_out_scalar_float_multiplier
add wave -noupdate /accelerator_algebra_testbench/accelerator_tensor_product_test/tensor_product/overflow_out_scalar_float_multiplier

TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {1042309203 ps} 0} {{Cursor 2} {7446987402 ps} 0}
configure wave -namecolwidth 305
configure wave -valuecolwidth 100
configure wave -justifyvalue left
configure wave -signalnamewidth 1
configure wave -snapdistance 10
configure wave -datasetprefix 0
configure wave -rowmargin 4
configure wave -childrowmargin 2
configure wave -gridoffset 0
configure wave -gridperiod 1
configure wave -griddelta 40
configure wave -timeline 0
configure wave -timelineunits ps
update
WaveRestoreZoom {1134027470 ps} {1150214364 ps}