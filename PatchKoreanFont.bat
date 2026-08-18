@echo off
setlocal
cd /d "%~dp0"
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0PatchKoreanFont.ps1"
set ERR=%ERRORLEVEL%
echo.
if %ERR% neq 0 (
  echo Patch failed.
) else (
  echo Patch finished.
)
pause
exit /b %ERR%
