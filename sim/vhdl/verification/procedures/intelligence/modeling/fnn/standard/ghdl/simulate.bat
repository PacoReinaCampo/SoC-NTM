@echo off
setlocal
cd /d "%~dp0"
call "..\..\..\..\..\..\..\..\..\settings64_ghdl.bat"
set "top=ntm_accelerator_intelligence_procedures_testbench"
if not defined GHDL set "GHDL=ghdl"
for /f "tokens=5" %%F in (system.g) do (
  if "%%~xF"==".vhd" "%GHDL%" -a --std=08 -frelaxed "%%F" || exit /b 1
)
"%GHDL%" -e --std=08 -frelaxed %top% || exit /b 1
"%GHDL%" -r --std=08 -frelaxed %top% --assert-level=error --ieee-asserts=disable-at-0 --wave=system.ghw > system.log || exit /b 1
type system.log
findstr /c:"PASS " system.log >nul || exit /b 1
findstr /c:"Fatal:" /c:"Failure:" /c:"ERROR:" /c:"FATAL_ERROR" /r /c:"UVM_ERROR *: *[1-9]" /c:"UVM_FATAL *: *[1-9]" system.log >nul && exit /b 1
exit /b 0
