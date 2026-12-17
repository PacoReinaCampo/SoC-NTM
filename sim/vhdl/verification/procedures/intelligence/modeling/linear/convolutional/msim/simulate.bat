@echo off
setlocal
cd /d "%~dp0"
call "..\..\..\..\..\..\..\..\..\settings64_msim.bat"
set "top=ntm_accelerator_intelligence_procedures_testbench"
if not exist work vlib work || exit /b 1
vcom -2008 -f system.f || exit /b 1
vsim -c -onfinish stop -l system.log work.%top% -do "onerror {quit -code 1}; run -all; quit -code 0" || exit /b 1
findstr /c:"PASS " system.log >nul || exit /b 1
findstr /c:"Fatal:" /c:"Failure:" /c:"ERROR:" /c:"FATAL_ERROR" /r /c:"UVM_ERROR *: *[1-9]" /c:"UVM_FATAL *: *[1-9]" system.log >nul && exit /b 1
exit /b 0
