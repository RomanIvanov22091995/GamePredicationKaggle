#!/usr/bin/env bash
# Запуск из Git Bash / WSL / Linux. Папка linux-hw/work монтируется в /mnt/host
set -e
cd "$(dirname "$0")"
docker compose build
docker compose run --rm hw bash
