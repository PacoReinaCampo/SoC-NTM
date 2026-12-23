onerror {resume}

quietly WaveActivateNextPane {} 0

add wave -noupdate -divider {=========================================}
add wave -noupdate -divider {ACCELERATOR TENSOR TRANSPOSE TEST}
add wave -noupdate -divider {=========================================}

add wave -noupdate /accelerator_algebra_testbench/tensor_transpose/clk
add wave -noupdate /accelerator_algebra_testbench/tensor_transpose/rst
add wave -noupdate /accelerator_algebra_testbench/tensor_transpose/start
add wave -noupdate /accelerator_algebra_testbench/tensor_transpose/size_i_in
add wave -noupdate /accelerator_algebra_testbench/tensor_transpose/size_j_in
add wave -noupdate /accelerator_algebra_testbench/tensor_transpose/size_k_in
add wave -noupdate /accelerator_algebra_testbench/tensor_transpose/data_in_i_enable
add wave -noupdate /accelerator_algebra_testbench/tensor_transpose/data_in_j_enable
add wave -noupdate /accelerator_algebra_testbench/tensor_transpose/data_in_k_enable
add wave -noupdate /accelerator_algebra_testbench/tensor_transpose/data_in
add wave -noupdate /accelerator_algebra_testbench/tensor_transpose/data_i_enable
add wave -noupdate /accelerator_algebra_testbench/tensor_transpose/data_j_enable
add wave -noupdate /accelerator_algebra_testbench/tensor_transpose/data_k_enable
add wave -noupdate /accelerator_algebra_testbench/tensor_transpose/ready
add wave -noupdate /accelerator_algebra_testbench/tensor_transpose/data_out_i_enable
add wave -noupdate /accelerator_algebra_testbench/tensor_transpose/data_out_j_enable
add wave -noupdate /accelerator_algebra_testbench/tensor_transpose/data_out_k_enable
add wave -noupdate /accelerator_algebra_testbench/tensor_transpose/data_out

add wave -noupdate /accelerator_algebra_testbench/accelerator_tensor_transpose_test/tensor_transpose/transpose_ctrl_fsm_int

add wave -noupdate /accelerator_algebra_testbench/accelerator_tensor_transpose_test/tensor_transpose/index_i_loop
add wave -noupdate /accelerator_algebra_testbench/accelerator_tensor_transpose_test/tensor_transpose/index_j_loop
add wave -noupdate /accelerator_algebra_testbench/accelerator_tensor_transpose_test/tensor_transpose/index_k_loop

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