@echo off
title ReVIctory - main + RDNA2 fix (THIN_SPLIT)
cd /d "%~dp0"
"%~dp0target\release\victory.exe"
echo.
echo ============================================================
echo   ReVIctory (build nuevo) termino. Logs:
echo   %LOCALAPPDATA%\revictory\logs
echo ============================================================
pause
