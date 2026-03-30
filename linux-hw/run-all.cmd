@echo off
chcp 65001 >nul
setlocal EnableExtensions
cd /d "%~dp0"

where docker >nul 2>&1
if errorlevel 1 (
  echo [ERROR] docker.exe not in PATH. Install Docker Desktop and start it.
  pause
  exit /b 1
)

echo === docker compose build ===
docker compose build
if errorlevel 1 (
  echo [ERROR] build failed
  pause
  exit /b 1
)

echo === verify-e2e.sh ===
docker compose run --rm -T hw bash /workspace/verify-e2e.sh
if errorlevel 1 (
  echo [ERROR] verify failed
  pause
  exit /b 1
)

echo.
echo OK. Report: "%~dp0work\report.txt"
pause
exit /b 0
