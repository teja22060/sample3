@echo off
setlocal
if /I "%~1"=="dev-qa" (
  powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0dev.ps1" -Target dev-qa
  exit /b %ERRORLEVEL%
)
if /I "%~1"=="test-qa" (
  if /I "%~2"=="regression" (
    powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\run-qa-suite.ps1" -Regression
  ) else (
    powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\run-qa-suite.ps1"
  )
  exit /b %ERRORLEVEL%
)
set "TARGET=%~1"
if "%TARGET%"=="" set "TARGET=dev"
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0dev.ps1" -Target %TARGET%
exit /b %ERRORLEVEL%