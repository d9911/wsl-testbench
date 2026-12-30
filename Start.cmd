@echo off
rem Drop a Linux file on this script, or start it and choose.
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0src\testbench.ps1" %*
set "result=%errorlevel%"
if not defined WSL_TESTBENCH_NO_PAUSE pause
exit /b %result%
