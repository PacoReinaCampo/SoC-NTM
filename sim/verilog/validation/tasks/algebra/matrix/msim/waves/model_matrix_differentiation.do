onerror {resume}

quietly WaveActivateNextPane {} 0

add wave -noupdate -divider {=========================================}
add wave -noupdate -divider {ACCELERATOR MATRIX DIFFERENTIATION TEST}
add wave -noupdate -divider {=========================================}

add wave -noupdate /model_calculus_testbench/matrix_differentiation/clk
add wave -noupdate /model_calculus_testbench/matrix_differentiation/rst
add wave -noupdate /model_calculus_testbench/matrix_differentiation/start
add wave -noupdate /model_calculus_testbench/matrix_differentiation/control
add wave -noupdate /model_calculus_testbench/matrix_differentiation/size_i_in
add wave -noupdate /model_calculus_testbench/matrix_differentiation/size_j_in
add wave -noupdate /model_calculus_testbench/matrix_differentiation/length_i_in
add wave -noupdate /model_calculus_testbench/matrix_differentiation/length_j_in
add wave -noupdate /model_calculus_testbench/matrix_differentiation/data_in_i_enable
add wave -noupdate /model_calculus_testbench/matrix_differentiation/data_in_j_enable
add wave -noupdate /model_calculus_testbench/matrix_differentiation/data_in
add wave -noupdate /model_calculus_testbench/matrix_differentiation/data_i_enable
add wave -noupdate /model_calculus_testbench/matrix_differentiation/data_j_enable
add wave -noupdate /model_calculus_testbench/matrix_differentiation/ready
add wave -noupdate /model_calculus_testbench/matrix_differentiation/data_out_i_enable
add wave -noupdate /model_calculus_testbench/matrix_differentiation/data_out_j_enable
add wave -noupdate /model_calculus_testbench/matrix_differentiation/data_out

add wave -noupdate /model_calculus_testbench/model_matrix_differentiation_test/matrix_differentiation/differentiation_ctrl_fsm_int

add wave -noupdate /model_calculus_testbench/model_matrix_differentiation_test/matrix_differentiation/index_i_loop
add wave -noupdate /model_calculus_testbench/model_matrix_differentiation_test/matrix_differentiation/index_j_loop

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
