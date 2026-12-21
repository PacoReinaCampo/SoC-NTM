@echo off
setlocal
cd /d "%~dp0"
call "..\..\..\..\..\..\..\..\..\settings64_ghdl.bat"
set "top=ntm_accelerator_pu_ahb4_osvvm_testbench"
if defined GHDL_OSVVM set "GHDL=%GHDL_OSVVM%"
if not defined GHDL set "GHDL=ghdl"
if not defined OSVVM set "OSVVM=..\..\..\..\..\..\..\..\..\..\..\..\Peripheral\MPSoC-NoC\verification\osvvm\src"
for %%F in (OsvvmScriptSettingsPkg TextUtilPkg ResolutionPkg NamePkg OsvvmGlobalPkg VendorCovApiPkg TranscriptPkg AlertLogPkg NameStorePkg MessageListPkg SortListPkg_int RandomBasePkg RandomPkg RandomProcedurePkg CoveragePkg OsvvmScriptSettingsPkg_default) do (
  "%GHDL%" -a --std=08 -frelaxed --work=osvvm "%OSVVM%\%%F.vhd" || exit /b 1
)
for /f "tokens=5" %%F in (system.g) do (
  if "%%~xF"==".vhd" "%GHDL%" -a --std=08 -frelaxed "%%F" || exit /b 1
)
"%GHDL%" --version 2>&1 | findstr /B /L /C:"GHDL 1.0.0 " >nul
if errorlevel 1 goto elaborate
"%GHDL%" --version 2>&1 | findstr /L /C:"mcode code generator" >nul
if errorlevel 1 goto elaborate
echo GHDL 1.0 mcode: using portable VHDL coverage checks
powershell -NoProfile -Command "$ErrorActionPreference='Stop'; (Get-Content -Raw '../../../../../../../../../verification/osvvm/library/architecture/pu/interface/ahb4/ntm_accelerator_pu_ahb4_osvvm_testbench.vhd').Replace('use osvvm.CoveragePkg.all;', '').Replace('work.ntm_accelerator_coverage_pkg', 'work.ntm_portable_coverage_pkg') | Set-Content -Encoding ASCII system_coverage.vhd" || exit /b 1
"%GHDL%" -a --std=08 -frelaxed system_coverage.vhd || exit /b 1
:elaborate
"%GHDL%" -e --std=08 -frelaxed %top% || exit /b 1
"%GHDL%" -r --std=08 -frelaxed %top% --assert-level=error --ieee-asserts=disable-at-0 --wave=system.ghw > system.log || exit /b 1
type system.log
findstr /c:"PASS " system.log >nul || exit /b 1
findstr /c:"Fatal:" /c:"Failure:" /c:"ERROR:" /c:"FATAL_ERROR" /r /c:"UVM_ERROR *: *[1-9]" /c:"UVM_FATAL *: *[1-9]" system.log >nul && exit /b 1
exit /b 0
