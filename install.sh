#!/bin/bash
set -e

if ! command -v docker &> /dev/null; then
    echo "Docker не установлен. Устанавливаем..."
    curl -fsSL https://get.docker.com | sh
fi

# `command -v docker compose` всегда успешен при наличии docker, плагин проверяем вызовом
if ! docker compose version &> /dev/null; then
    echo "Docker Compose не установлен. Устанавливаем..."
    sudo apt-get update && sudo apt-get install -y docker-compose-plugin
fi

if [ ! -f ".env" ]; then
    cp .env.example .env
    chmod 600 .env
    # Дефолтные пароли из шаблона заменяем случайными, иначе стек стартует с changeme/secret
    ADMIN_PASS="$(openssl rand -base64 24)"
    DB_PASS="$(openssl rand -base64 24)"
    sed -i "s|^ZABBIX_ADMIN_PASSWORD=.*|ZABBIX_ADMIN_PASSWORD=${ADMIN_PASS}|" .env
    sed -i "s|^POSTGRES_PASSWORD=.*|POSTGRES_PASSWORD=${DB_PASS}|" .env
    echo "Файл .env создан, пароли сгенерированы случайно."
fi

set -a
. ./.env
set +a

docker compose up -d

# Пароль Admin нельзя задать переменной окружения: меняем через API после старта веба
echo "Ожидаем готовности веб-интерфейса..."
API="http://127.0.0.1:8080/api_jsonrpc.php"
for _ in $(seq 1 60); do
    TOKEN="$(curl -fsS -X POST -H 'Content-Type: application/json-rpc' \
        -d '{"jsonrpc":"2.0","method":"user.login","params":{"username":"Admin","password":"zabbix"},"id":1}' \
        "$API" 2>/dev/null | sed -n 's/.*"result":"\([^"]*\)".*/\1/p')" || true
    [ -n "$TOKEN" ] && break
    sleep 5
done

if [ -n "$TOKEN" ]; then
    curl -fsS -X POST -H 'Content-Type: application/json-rpc' -H "Authorization: Bearer ${TOKEN}" \
        -d "{\"jsonrpc\":\"2.0\",\"method\":\"user.update\",\"params\":{\"userid\":\"1\",\"passwd\":\"${ZABBIX_ADMIN_PASSWORD}\"},\"id\":2}" \
        "$API" > /dev/null
    echo "Пароль Admin изменён на значение ZABBIX_ADMIN_PASSWORD из .env"
else
    echo "ВНИМАНИЕ: сменить пароль Admin не удалось (веб не поднялся или пароль уже сменён)."
    echo "Проверьте, что вход с дефолтным Admin/zabbix НЕ работает, иначе смените пароль вручную."
fi

echo "Zabbix запущен. Откройте http://127.0.0.1:8080 (наружу — только через reverse-proxy с TLS)"
