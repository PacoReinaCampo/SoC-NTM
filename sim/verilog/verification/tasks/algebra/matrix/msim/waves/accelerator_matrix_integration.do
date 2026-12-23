onerror {resume}

quietly WaveActivateNextPane {} 0

add wave -noupdate -divider {=========================================}
add wave -noupdate -divider {ACCELERATOR MATRIX INTEGRATION TEST}
add wave -noupdate -divider {=========================================}

add wave -noupdate /accelerator_calculus_testbench/matrix_integration/clk
add wave -noupdate /accelerator_calculus_testbench/matrix_integration/rst
add wave -noupdate /accelerator_calculus_testbench/matrix_integration/start
add wave -noupdate /accelerator_calculus_testbench/matrix_integration/size_i_in
add wave -noupdate /accelerator_calculus_testbench/matrix_integration/size_j_in
add wave -noupdate /accelerator_calculus_testbench/matrix_integration/length_in
add wave -noupdate /accelerator_calculus_testbench/matrix_integration/data_in_i_enable
add wave -noupdate /accelerator_calculus_testbench/matrix_integration/data_in_j_enable
add wave -noupdate /accelerator_calculus_testbench/matrix_integration/data_in
add wave -noupdate /accelerator_calculus_testbench/matrix_integration/data_i_enable
add wave -noupdate /accelerator_calculus_testbench/matrix_integration/data_j_enable
add wave -noupdate /accelerator_calculus_testbench/matrix_integration/ready
add wave -noupdate /accelerator_calculus_testbench/matrix_integration/data_out_i_enable
add wave -noupdate /accelerator_calculus_testbench/matrix_integration/data_out_j_enable
add wave -noupdate /accelerator_calculus_testbench/matrix_integration/data_out

add wave -noupdate /accelerator_calculus_testbench/accelerator_matrix_integration_test/matrix_integration/integration_ctrl_fsm_int

add wave -noupdate /accelerator_calculus_testbench/accelerator_matrix_integration_test/matrix_integration/index_i_loop
add wave -noupdate /accelerator_calculus_testbench/accelerator_matrix_integration_test/matrix_integration/index_j_loop

add wave -noupdate /accelerator_calculus_testbench/accelerator_matrix_integration_test/matrix_integration/start_scalar_float_adder
add wave -noupdate /accelerator_calculus_testbench/accelerator_matrix_integration_test/matrix_integration/operation_scalar_float_adder
add wave -noupdate /accelerator_calculus_testbench/accelerator_matrix_integration_test/matrix_integration/data_a_in_scalar_float_adder
add wave -noupdate /accelerator_calculus_testbench/accelerator_matrix_integration_test/matrix_integration/data_b_in_scalar_float_adder
add wave -noupdate /accelerator_calculus_testbench/accelerator_matrix_integration_test/matrix_integration/ready_scalar_float_adder
add wave -noupdate /accelerator_calculus_testbench/accelerator_matrix_integration_test/matrix_integration/data_out_scalar_float_adder
add wave -noupdate /accelerator_calculus_testbench/accelerator_matrix_integration_test/matrix_integration/overflow_out_scalar_float_adder

add wave -noupdate /accelerator_calculus_testbench/accelerator_matrix_integration_test/matrix_integration/start_scalar_float_multiplier
add wave -noupdate /accelerator_calculus_testbench/accelerator_matrix_integration_test/matrix_integration/data_a_in_scalar_float_multiplier
add wave -noupdate /accelerator_calculus_testbench/accelerator_matrix_integration_test/matrix_integration/data_b_in_scalar_float_multiplier
add wave -noupdate /accelerator_calculus_testbench/accelerator_matrix_integration_test/matrix_integration/ready_scalar_float_multiplier
add wave -noupdate /accelerator_calculus_testbench/accelerator_matrix_integration_test/matrix_integration/data_out_scalar_float_multiplier
add wave -noupdate /accelerator_calculus_testbench/accelerator_matrix_integration_test/matrix_integration/overflow_out_scalar_float_multiplier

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
