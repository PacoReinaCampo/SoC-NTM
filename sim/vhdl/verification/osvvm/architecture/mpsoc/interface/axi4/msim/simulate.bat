@echo off
setlocal
cd /d "%~dp0"
call "..\..\..\..\..\..\..\..\..\settings64_msim.bat"
set "top=ntm_accelerator_mpsoc_axi4_osvvm_testbench"
if not defined OSVVM set "OSVVM=..\..\..\..\..\..\..\..\..\..\..\..\Peripheral\MPSoC-NoC\verification\osvvm\src"
if not exist osvvm vlib osvvm || exit /b 1
for %%F in (OsvvmScriptSettingsPkg TextUtilPkg ResolutionPkg NamePkg OsvvmGlobalPkg VendorCovApiPkg TranscriptPkg AlertLogPkg NameStorePkg MessageListPkg SortListPkg_int RandomBasePkg RandomPkg RandomProcedurePkg CoveragePkg OsvvmScriptSettingsPkg_default) do (
  vcom -2008 -work osvvm "%OSVVM%\%%F.vhd" || exit /b 1
)
if not exist work vlib work || exit /b 1
vcom -2008 -f system.f || exit /b 1
vsim -c -onfinish stop -l system.log work.%top% -do "onerror {quit -code 1}; run -all; quit -code 0" || exit /b 1
findstr /c:"PASS " system.log >nul || exit /b 1
findstr /c:"Fatal:" /c:"Failure:" /c:"ERROR:" /c:"FATAL_ERROR" /r /c:"UVM_ERROR *: *[1-9]" /c:"UVM_FATAL *: *[1-9]" system.log >nul && exit /b 1
exit /b 0
