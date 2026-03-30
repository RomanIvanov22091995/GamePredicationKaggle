# Запуск интерактивной оболочки в контейнере (Docker Desktop / PowerShell).
# Рабочая папка на хосте: linux-hw\work  -> в контейнере: /mnt/host
Set-Location $PSScriptRoot
docker compose build
docker compose run --rm hw bash
