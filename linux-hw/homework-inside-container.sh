#!/bin/bash
# Выполнять ВНУТРИ контейнера от root после правки STUDENT_ID.
# Пример: bash homework-inside-container.sh
set -eu

STUDENT_ID="${STUDENT_ID:-12345}"
PROJDIR="/dir-${STUDENT_ID}"

groupadd -g 4444 curators
groupadd proj

useradd -u 5501 -G proj -m user1
useradd -u 5502 -G proj -m user2
useradd -u 5503 -G proj -m user3

useradd -g curators -m curator1
useradd -g curators -m curator2

mkdir "$PROJDIR"
chown root:proj "$PROJDIR"
chmod 2770 "$PROJDIR"
setfacl -m g:curators:r-x "$PROJDIR"
setfacl -d -m g:curators:r-x "$PROJDIR"

for u in user1 user2 user3; do
  echo 'umask 002' >> "/home/${u}/.bashrc"
done

echo "Готово. Каталог проекта: $PROJDIR"
