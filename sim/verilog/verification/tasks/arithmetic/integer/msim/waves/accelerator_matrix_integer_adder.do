onerror {resume}

quietly WaveActivateNextPane {} 0

add wave -noupdate -divider {=========================================}
add wave -noupdate -divider {ACCELERATOR MATRIX INTEGER ADDER TEST}
add wave -noupdate -divider {=========================================}

add wave -noupdate /accelerator_integer_testbench/matrix_integer_adder/clk
add wave -noupdate /accelerator_integer_testbench/matrix_integer_adder/rst
add wave -noupdate /accelerator_integer_testbench/matrix_integer_adder/start
add wave -noupdate /accelerator_integer_testbench/matrix_integer_adder/operation
add wave -noupdate /accelerator_integer_testbench/matrix_integer_adder/size_i_in
add wave -noupdate /accelerator_integer_testbench/matrix_integer_adder/size_j_in
add wave -noupdate /accelerator_integer_testbench/matrix_integer_adder/data_a_in_i_enable
add wave -noupdate /accelerator_integer_testbench/matrix_integer_adder/data_a_in_j_enable
add wave -noupdate /accelerator_integer_testbench/matrix_integer_adder/data_a_in
add wave -noupdate /accelerator_integer_testbench/matrix_integer_adder/data_b_in_i_enable
add wave -noupdate /accelerator_integer_testbench/matrix_integer_adder/data_b_in_j_enable
add wave -noupdate /accelerator_integer_testbench/matrix_integer_adder/data_b_in
add wave -noupdate /accelerator_integer_testbench/matrix_integer_adder/ready
add wave -noupdate /accelerator_integer_testbench/matrix_integer_adder/data_out_i_enable
add wave -noupdate /accelerator_integer_testbench/accelerator_matrix_integer_adder_test/matrix_integer_adder/index_i_loop
add wave -noupdate /accelerator_integer_testbench/matrix_integer_adder/data_out_j_enable
add wave -noupdate /accelerator_integer_testbench/accelerator_matrix_integer_adder_test/matrix_integer_adder/index_j_loop
add wave -noupdate /accelerator_integer_testbench/matrix_integer_adder/data_out
add wave -noupdate /accelerator_integer_testbench/matrix_integer_adder/overflow_out

add wave -noupdate /accelerator_integer_testbench/accelerator_matrix_integer_adder_test/matrix_integer_adder/adder_ctrl_fsm_int

add wave -noupdate /accelerator_integer_testbench/accelerator_matrix_integer_adder_test/matrix_integer_adder/start_scalar_integer_adder
add wave -noupdate /accelerator_integer_testbench/accelerator_matrix_integer_adder_test/matrix_integer_adder/operation_scalar_integer_adder
add wave -noupdate /accelerator_integer_testbench/accelerator_matrix_integer_adder_test/matrix_integer_adder/data_a_in_i_adder_int
add wave -noupdate /accelerator_integer_testbench/accelerator_matrix_integer_adder_test/matrix_integer_adder/data_a_in_j_adder_int
add wave -noupdate /accelerator_integer_testbench/accelerator_matrix_integer_adder_test/matrix_integer_adder/data_a_in_scalar_integer_adder
add wave -noupdate /accelerator_integer_testbench/accelerator_matrix_integer_adder_test/matrix_integer_adder/data_b_in_i_adder_int
add wave -noupdate /accelerator_integer_testbench/accelerator_matrix_integer_adder_test/matrix_integer_adder/data_b_in_j_adder_int
add wave -noupdate /accelerator_integer_testbench/accelerator_matrix_integer_adder_test/matrix_integer_adder/data_b_in_scalar_integer_adder
add wave -noupdate /accelerator_integer_testbench/accelerator_matrix_integer_adder_test/matrix_integer_adder/ready_scalar_integer_adder
add wave -noupdate /accelerator_integer_testbench/accelerator_matrix_integer_adder_test/matrix_integer_adder/data_out_scalar_integer_adder
add wave -noupdate /accelerator_integer_testbench/accelerator_matrix_integer_adder_test/matrix_integer_adder/overflow_out_scalar_integer_adder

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