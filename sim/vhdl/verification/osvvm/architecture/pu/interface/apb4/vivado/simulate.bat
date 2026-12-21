@echo off
setlocal
cd /d "%~dp0"
call "..\..\..\..\..\..\..\..\..\settings64_vivado.bat"
set "top=ntm_accelerator_pu_apb4_osvvm_testbench"
if not defined OSVVM set "OSVVM=..\..\..\..\..\..\..\..\..\..\..\..\Peripheral\MPSoC-NoC\verification\osvvm\src"
for %%F in (OsvvmScriptSettingsPkg TextUtilPkg ResolutionPkg NamePkg OsvvmGlobalPkg VendorCovApiPkg TranscriptPkg AlertLogPkg NameStorePkg MessageListPkg SortListPkg_int RandomBasePkg RandomPkg RandomProcedurePkg CoveragePkg OsvvmScriptSettingsPkg_default) do (
  call xvhdl --2008 -work osvvm "%OSVVM%\%%F.vhd" || exit /b 1
)
call xvhdl -prj system.prj || exit /b 1
call xvhdl --version 2>&1 | findstr /L "v2022.2" >nul
if errorlevel 1 goto elaborate
echo XSim 2022.2: using portable VHDL coverage checks
powershell -NoProfile -Command "$ErrorActionPreference='Stop'; (Get-Content -Raw '../../../../../../../../../verification/osvvm/library/architecture/pu/interface/apb4/ntm_accelerator_pu_apb4_osvvm_testbench.vhd').Replace('use osvvm.CoveragePkg.all;', '').Replace('work.ntm_accelerator_coverage_pkg', 'work.ntm_portable_coverage_pkg') | Set-Content -Encoding ASCII xsim.dir/coverage.vhd" || exit /b 1
call xvhdl --2008 -work work xsim.dir/coverage.vhd || exit /b 1
:elaborate
call xelab --timescale 1ns/1ps -s system work.%top% || exit /b 1
call xsim system -runall -log system.log || exit /b 1
findstr /c:"PASS " system.log >nul || exit /b 1
findstr /c:"Fatal:" /c:"Failure:" /c:"ERROR:" /c:"FATAL_ERROR" /r /c:"UVM_ERROR *: *[1-9]" /c:"UVM_FATAL *: *[1-9]" system.log >nul && exit /b 1
exit /b 0
