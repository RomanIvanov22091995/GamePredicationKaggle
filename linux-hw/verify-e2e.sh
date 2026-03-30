#!/bin/bash
# Полный прогон ДЗ + проверки требований. Запуск в контейнере: bash /workspace/verify-e2e.sh
set -eu

STUDENT_ID="${STUDENT_ID:-99999}"
PROJDIR="/dir-${STUDENT_ID}"

die() { echo "FAIL: $*" >&2; exit 1; }
ok() { echo "OK: $*"; }

# --- настройка по ДЗ ---
export STUDENT_ID
bash /workspace/homework-inside-container.sh

useradd -m otheruser

# --- проверки пользователей и групп ---
grep -q '^user1:x:5501:' /etc/passwd || die "user1 UID не 5501"
grep -q '^user2:x:5502:' /etc/passwd || die "user2 UID не 5502"
grep -q '^user3:x:5503:' /etc/passwd || die "user3 UID не 5503"
grep -q '^curators:x:4444:' /etc/group || die "группа curators GID не 4444"
id -g curator1 | grep -qx 4444 || die "curator1 основная группа не 4444"
id -g curator2 | grep -qx 4444 || die "curator2 основная группа не 4444"
ok "UID/GID пользователей и группы curators"

# --- каталог проекта ---
test -d "$PROJDIR" || die "нет $PROJDIR"
stat -c '%a' "$PROJDIR" | grep -q '^2770$' || die "режим каталога не 2770"
test "$(stat -c '%G' "$PROJDIR")" = "proj" || die "группа каталога не proj"
ok "каталог $PROJDIR, chmod 2770, группа proj"

# --- участники: чтение/запись ---
su - user1 -c "echo u1 > '$PROJDIR/a.txt'"
su - user2 -c "echo u2 >> '$PROJDIR/a.txt'"
su - user3 -c "mkdir -p '$PROJDIR/sub' && echo nested > '$PROJDIR/sub/n.txt'"
grep -q u1 "$PROJDIR/a.txt" && grep -q u2 "$PROJDIR/a.txt" || die "участники не видят/не пишут общий файл"
ok "user1–user3 читают и пишут файлы и подкаталоги"

# --- кураторы: только чтение ---
su - curator1 -c "cat '$PROJDIR/a.txt'" >/dev/null || die "curator1 не читает файл"
if su - curator1 -c "echo x >> '$PROJDIR/a.txt'" 2>/dev/null; then
  die "curator1 не должен иметь право записи"
fi
if su - curator2 -c "touch '$PROJDIR/forbid'" 2>/dev/null; then
  die "curator2 не должен создавать файлы"
fi
ok "curator1/curator2 только читают (нет записи)"

# --- остальные: нет доступа к содержимому ---
if su - otheruser -c "ls '$PROJDIR'" 2>/dev/null; then
  die "otheruser не должен видеть список файлов в $PROJDIR"
fi
if su - otheruser -c "cat '$PROJDIR/a.txt'" 2>/dev/null; then
  die "otheruser не должен читать файлы проекта"
fi
ok "прочие пользователи не видят имена и содержимое"

# --- ACL на новых файлах ---
su - user1 -c "echo new > '$PROJDIR/newfile.txt'"
getfacl -c "$PROJDIR/newfile.txt" | grep -E -q 'group:curators:r--|group:curators:r-x' || \
  die "на новом файле нет ACL для curators"
ok "default ACL для новых файлов (curators)"

# --- отчёт: заглушка под history + passwd + group ---
# Для сдачи замените первый блок на реальный вывод history из интерактивной сессии (source report-one-file.sh).
mkdir -p /workspace/work
HIST_SNAP=/workspace/work/history_for_report.txt
{
  echo "    1  export STUDENT_ID=${STUDENT_ID}"
  echo "    2  bash /workspace/homework-inside-container.sh"
  echo "    3  useradd -m otheruser"
} > "$HIST_SNAP"

REPORT=/workspace/work/report.txt
{
  cat "$HIST_SNAP"
  cat /etc/passwd
  cat /etc/group
} > "$REPORT"

echo "---"
echo "Все проверки пройдены."
echo "Отчёт: $REPORT"
