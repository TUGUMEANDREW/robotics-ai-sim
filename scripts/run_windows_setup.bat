@echo off
REM ==========================================================================
REM  run_windows_setup.bat
REM  Double-click this file to start the Windows setup.
REM  1. It removes the "downloaded from the internet" block from the kit files.
REM  2. It starts setup_robotics_stack.ps1. The script asks for administrator
REM     permission and opens in a new window.
REM ==========================================================================
cd /d "%~dp0"
echo Starting the Robotics setup script. Click "Yes" when Windows asks for permission.
powershell -NoProfile -ExecutionPolicy Bypass -Command "Get-ChildItem -LiteralPath '%~dp0' -File | Unblock-File" >nul 2>&1
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0setup_robotics_stack.ps1" %*
