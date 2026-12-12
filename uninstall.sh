#!/bin/bash
docker compose down
# Данные лежат в bind-mount ./zbx_data, его `down -v` не трогает — чистим явно
read -rp "Удалить каталог с данными ./zbx_data? [y/N] " answer
if [ "$answer" = "y" ] || [ "$answer" = "Y" ]; then
    rm -rf "$(pwd)/zbx_data"
    echo "Zabbix и все данные удалены."
else
    echo "Zabbix остановлен, данные в ./zbx_data сохранены."
fi
