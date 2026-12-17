@echo off
setlocal
cd /d "%~dp0"
call "..\..\..\..\..\..\..\..\..\settings64_vivado.bat"
set "top=ntm_accelerator_mpsoc_ahb4_osvvm_testbench"
if not defined OSVVM set "OSVVM=..\..\..\..\..\..\..\..\..\..\..\..\Peripheral\MPSoC-NoC\verification\osvvm\src"
for %%F in (OsvvmScriptSettingsPkg TextUtilPkg ResolutionPkg NamePkg OsvvmGlobalPkg VendorCovApiPkg TranscriptPkg AlertLogPkg NameStorePkg MessageListPkg SortListPkg_int RandomBasePkg RandomPkg RandomProcedurePkg CoveragePkg OsvvmScriptSettingsPkg_default) do (
  call xvhdl --2008 -work osvvm "%OSVVM%\%%F.vhd" || exit /b 1
)
call xvhdl -prj system.prj || exit /b 1
call xelab --timescale 1ns/1ps -s system work.accelerator_scalar_float_adder work.accelerator_scalar_float_multiplier work.accelerator_matrix_vector_product work.accelerator_transpose_vector_product work.accelerator_tensor_matrix_product work.accelerator_vector_convolution work.accelerator_vector_cosine_similarity work.accelerator_vector_softmax work.accelerator_vector_summation work.accelerator_matrix_float_adder work.accelerator_scalar_float_divider work.accelerator_matrix_float_divider work.accelerator_matrix_float_multiplier work.accelerator_vector_float_adder work.accelerator_vector_float_multiplier work.accelerator_scalar_integer_adder work.accelerator_scalar_tanh_function work.accelerator_vector_tanh_function work.accelerator_activation_gate_vector work.accelerator_scalar_exponentiator_function work.accelerator_scalar_logistic_function work.accelerator_vector_logistic_function work.accelerator_input_gate_vector work.accelerator_output_gate_vector work.accelerator_forget_gate_vector work.accelerator_state_gate_vector work.accelerator_hidden_gate_vector work.accelerator_controller work.accelerator_vector_exponentiator_function work.accelerator_content_based_addressing work.accelerator_addressing work.accelerator_reading work.accelerator_interface_matrix work.accelerator_interface_vector work.accelerator_output_vector work.accelerator_erasing work.accelerator_writing work.accelerator_top work.%top% || exit /b 1
call xsim system -runall -log system.log || exit /b 1
findstr /c:"PASS " system.log >nul || exit /b 1
findstr /c:"Fatal:" /c:"Failure:" /c:"ERROR:" /c:"FATAL_ERROR" /r /c:"UVM_ERROR *: *[1-9]" /c:"UVM_FATAL *: *[1-9]" system.log >nul && exit /b 1
exit /b 0
