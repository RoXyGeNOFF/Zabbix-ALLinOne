#!/bin/bash
set -e

set -a
. ./.env
set +a

# Дамп БД перед обновлением образов: откатить миграцию схемы Zabbix иначе нечем
mkdir -p ./zbx_data/backup
DUMP="./zbx_data/backup/zabbix-$(date +%Y%m%d-%H%M%S).sql.gz"
docker compose exec -T postgres pg_dump -U "${POSTGRES_USER}" "${POSTGRES_DB}" | gzip > "$DUMP"
echo "Дамп БД: $DUMP"

docker compose pull
docker compose up -d
