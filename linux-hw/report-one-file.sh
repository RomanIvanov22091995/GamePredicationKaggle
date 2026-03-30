#!/bin/bash
# history доступна только в текущей интерактивной оболочке.
# Запуск (внутри контейнера, из той же сессии, где выполняли ДЗ):
#   source /workspace/report-one-file.sh
# или одной строкой:
#   { history; cat /etc/passwd; cat /etc/group; } > /workspace/work/report.txt

if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
  echo "Выполните: source ${BASH_SOURCE[0]}" >&2
  echo "или: { history; cat /etc/passwd; cat /etc/group; } > /workspace/work/report.txt" >&2
  exit 1
fi

OUT="/workspace/work/report.txt"
mkdir -p "$(dirname "$OUT")"
{ history; cat /etc/passwd; cat /etc/group; } > "$OUT"
echo "Записано: $OUT (на хосте: linux-hw/work/report.txt)"
