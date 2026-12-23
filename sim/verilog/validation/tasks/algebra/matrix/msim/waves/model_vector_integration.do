onerror {resume}

quietly WaveActivateNextPane {} 0

add wave -noupdate -divider {=========================================}
add wave -noupdate -divider {ACCELERATOR VECTOR INTEGRATION TEST}
add wave -noupdate -divider {=========================================}

add wave -noupdate /model_calculus_testbench/vector_integration/clk
add wave -noupdate /model_calculus_testbench/vector_integration/rst
add wave -noupdate /model_calculus_testbench/vector_integration/start
add wave -noupdate /model_calculus_testbench/vector_integration/size_in
add wave -noupdate /model_calculus_testbench/vector_integration/length_in
add wave -noupdate /model_calculus_testbench/vector_integration/data_in_enable
add wave -noupdate /model_calculus_testbench/vector_integration/data_in
add wave -noupdate /model_calculus_testbench/vector_integration/data_enable
add wave -noupdate /model_calculus_testbench/vector_integration/ready
add wave -noupdate /model_calculus_testbench/vector_integration/data_out_enable
add wave -noupdate /model_calculus_testbench/vector_integration/data_out

add wave -noupdate /model_calculus_testbench/model_vector_integration_test/vector_integration/integration_ctrl_fsm_int

add wave -noupdate /model_calculus_testbench/model_vector_integration_test/vector_integration/index_loop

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
