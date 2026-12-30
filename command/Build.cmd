@echo off
rem Packs the files that a user needs into build\wsl-testbench.zip.
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0..\tools\build.ps1"
set "result=%errorlevel%"
if not defined WSL_TESTBENCH_NO_PAUSE pause
exit /b %result%
