@echo off
setlocal
cd /d "%~dp0"
call "..\..\..\..\..\..\..\..\settings64_vivado.bat"
set "top=ntm_accelerator_math_osvvm_testbench"
if not defined OSVVM set "OSVVM=..\..\..\..\..\..\..\..\..\..\..\Peripheral\MPSoC-NoC\verification\osvvm\src"
for %%F in (OsvvmScriptSettingsPkg TextUtilPkg ResolutionPkg NamePkg OsvvmGlobalPkg VendorCovApiPkg TranscriptPkg AlertLogPkg NameStorePkg MessageListPkg SortListPkg_int RandomBasePkg RandomPkg RandomProcedurePkg CoveragePkg OsvvmScriptSettingsPkg_default) do (
  call xvhdl --2008 -work osvvm "%OSVVM%\%%F.vhd" || exit /b 1
)
call xvhdl -prj system.prj || exit /b 1
call xelab --timescale 1ns/1ps -s system work.accelerator_scalar_float_adder work.accelerator_scalar_float_divider work.accelerator_scalar_float_multiplier work.%top% || exit /b 1
call xsim system -runall -log system.log || exit /b 1
findstr /c:"PASS " system.log >nul || exit /b 1
findstr /c:"Fatal:" /c:"Failure:" /c:"ERROR:" /c:"FATAL_ERROR" /r /c:"UVM_ERROR *: *[1-9]" /c:"UVM_FATAL *: *[1-9]" system.log >nul && exit /b 1
exit /b 0
