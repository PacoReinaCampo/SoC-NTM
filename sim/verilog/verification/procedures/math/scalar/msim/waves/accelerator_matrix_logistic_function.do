onerror {resume}

quietly WaveActivateNextPane {} 0

add wave -noupdate -divider {=========================================}
add wave -noupdate -divider {ACCELERATOR MATRIX LOGISTIC TEST}
add wave -noupdate -divider {=========================================}

add wave -noupdate /accelerator_function_testbench/matrix_logistic_function/clk
add wave -noupdate /accelerator_function_testbench/matrix_logistic_function/rst
add wave -noupdate /accelerator_function_testbench/matrix_logistic_function/start
add wave -noupdate /accelerator_function_testbench/matrix_logistic_function/size_i_in
add wave -noupdate /accelerator_function_testbench/matrix_logistic_function/size_j_in
add wave -noupdate /accelerator_function_testbench/matrix_logistic_function/data_in_i_enable
add wave -noupdate /accelerator_function_testbench/matrix_logistic_function/data_in_j_enable
add wave -noupdate /accelerator_function_testbench/matrix_logistic_function/data_in
add wave -noupdate /accelerator_function_testbench/matrix_logistic_function/ready
add wave -noupdate /accelerator_function_testbench/matrix_logistic_function/data_out_i_enable
add wave -noupdate /accelerator_function_testbench/matrix_logistic_function/data_out_j_enable
add wave -noupdate /accelerator_function_testbench/matrix_logistic_function/data_out

add wave -noupdate /accelerator_function_testbench/accelerator_matrix_logistic_function_test/matrix_logistic_function/logistic_ctrl_fsm_int

add wave -noupdate /accelerator_function_testbench/accelerator_matrix_logistic_function_test/matrix_logistic_function/index_i_loop
add wave -noupdate /accelerator_function_testbench/accelerator_matrix_logistic_function_test/matrix_logistic_function/index_j_loop

add wave -noupdate /accelerator_function_testbench/accelerator_matrix_logistic_function_test/matrix_logistic_function/start_scalar_logistic_function
add wave -noupdate /accelerator_function_testbench/accelerator_matrix_logistic_function_test/matrix_logistic_function/data_in_scalar_logistic_function
add wave -noupdate /accelerator_function_testbench/accelerator_matrix_logistic_function_test/matrix_logistic_function/ready_scalar_logistic_function
add wave -noupdate /accelerator_function_testbench/accelerator_matrix_logistic_function_test/matrix_logistic_function/data_out_scalar_logistic_function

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
