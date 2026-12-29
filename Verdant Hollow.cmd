@echo off
if not exist "%~dp0outputs\Godot\Godot_v4.8-stable_win64.exe" (
  powershell.exe -NoProfile -File "%~dp0Setup-Windows.ps1"
  if errorlevel 1 exit /b 1
)
call "%~dp0outputs\Verdant Hollow.cmd"
