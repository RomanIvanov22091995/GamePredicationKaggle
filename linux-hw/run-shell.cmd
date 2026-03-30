@echo off
chcp 65001 >nul
cd /d "%~dp0"
where docker >nul 2>&1
if errorlevel 1 (
  echo docker.exe not found. Install Docker Desktop.
  pause
  exit /b 1
)
docker compose build
docker compose run --rm hw bash
