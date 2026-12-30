@echo off
rem Shows how much space old results and copies of packages take and deletes them after a question.
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0..\app\windows\testbench.ps1" -Clean
set "result=%errorlevel%"
if not defined WSL_TESTBENCH_NO_PAUSE pause
exit /b %result%
