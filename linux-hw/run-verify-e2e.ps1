# Полный прогон verify-e2e.sh (STUDENT_ID по умолчанию 99999 внутри скрипта).
Set-Location $PSScriptRoot
docker compose build
docker compose run --rm -T hw bash /workspace/verify-e2e.sh
