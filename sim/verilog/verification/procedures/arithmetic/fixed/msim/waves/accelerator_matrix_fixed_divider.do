onerror {resume}

quietly WaveActivateNextPane {} 0

add wave -noupdate -divider {=========================================}
add wave -noupdate -divider {ACCELERATOR MATRIX FIXED DIVIDER TEST}
add wave -noupdate -divider {=========================================}

add wave -noupdate /accelerator_fixed_testbench/matrix_fixed_divider/clk
add wave -noupdate /accelerator_fixed_testbench/matrix_fixed_divider/rst
add wave -noupdate /accelerator_fixed_testbench/matrix_fixed_divider/start
add wave -noupdate /accelerator_fixed_testbench/matrix_fixed_divider/size_i_in
add wave -noupdate /accelerator_fixed_testbench/matrix_fixed_divider/size_j_in
add wave -noupdate /accelerator_fixed_testbench/matrix_fixed_divider/data_a_in_i_enable
add wave -noupdate /accelerator_fixed_testbench/matrix_fixed_divider/data_a_in_j_enable
add wave -noupdate /accelerator_fixed_testbench/matrix_fixed_divider/data_a_in
add wave -noupdate /accelerator_fixed_testbench/matrix_fixed_divider/data_b_in_i_enable
add wave -noupdate /accelerator_fixed_testbench/matrix_fixed_divider/data_b_in_j_enable
add wave -noupdate /accelerator_fixed_testbench/matrix_fixed_divider/data_b_in
add wave -noupdate /accelerator_fixed_testbench/matrix_fixed_divider/ready
add wave -noupdate /accelerator_fixed_testbench/matrix_fixed_divider/data_out_i_enable
add wave -noupdate /accelerator_fixed_testbench/accelerator_matrix_fixed_divider_test/matrix_fixed_divider/index_i_loop
add wave -noupdate /accelerator_fixed_testbench/matrix_fixed_divider/data_out_j_enable
add wave -noupdate /accelerator_fixed_testbench/accelerator_matrix_fixed_divider_test/matrix_fixed_divider/index_j_loop
add wave -noupdate /accelerator_fixed_testbench/matrix_fixed_divider/data_out
add wave -noupdate /accelerator_fixed_testbench/matrix_fixed_divider/overflow_out

add wave -noupdate /accelerator_fixed_testbench/accelerator_matrix_fixed_divider_test/matrix_fixed_divider/divider_ctrl_fsm_int

add wave -noupdate /accelerator_fixed_testbench/accelerator_matrix_fixed_divider_test/matrix_fixed_divider/start_scalar_fixed_divider
add wave -noupdate /accelerator_fixed_testbench/accelerator_matrix_fixed_divider_test/matrix_fixed_divider/data_a_in_i_divider_int
add wave -noupdate /accelerator_fixed_testbench/accelerator_matrix_fixed_divider_test/matrix_fixed_divider/data_a_in_j_divider_int
add wave -noupdate /accelerator_fixed_testbench/accelerator_matrix_fixed_divider_test/matrix_fixed_divider/data_a_in_scalar_fixed_divider
add wave -noupdate /accelerator_fixed_testbench/accelerator_matrix_fixed_divider_test/matrix_fixed_divider/data_b_in_i_divider_int
add wave -noupdate /accelerator_fixed_testbench/accelerator_matrix_fixed_divider_test/matrix_fixed_divider/data_b_in_j_divider_int
add wave -noupdate /accelerator_fixed_testbench/accelerator_matrix_fixed_divider_test/matrix_fixed_divider/data_b_in_scalar_fixed_divider
add wave -noupdate /accelerator_fixed_testbench/accelerator_matrix_fixed_divider_test/matrix_fixed_divider/ready_scalar_fixed_divider
add wave -noupdate /accelerator_fixed_testbench/accelerator_matrix_fixed_divider_test/matrix_fixed_divider/data_out_scalar_fixed_divider
add wave -noupdate /accelerator_fixed_testbench/accelerator_matrix_fixed_divider_test/matrix_fixed_divider/overflow_out_scalar_fixed_divider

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