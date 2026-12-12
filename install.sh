#!/bin/bash
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"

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

API="http://127.0.0.1:8080/api_jsonrpc.php"

# api <метод> <params> [токен]: печатает ответ, на ошибку API возвращает 1
api() {
    local auth=() out
    [ -n "${3:-}" ] && auth=(-H "Authorization: Bearer $3")
    out="$(curl -fsS -H 'Content-Type: application/json-rpc' "${auth[@]}" \
        -d "{\"jsonrpc\":\"2.0\",\"method\":\"$1\",\"params\":$2,\"id\":1}" "$API" 2>/dev/null)" || return 1
    [[ "$out" != *'"error"'* ]] || return 1
    printf '%s' "$out"
}
login() { api user.login "{\"username\":\"Admin\",\"password\":\"$1\"}" | sed -n 's/.*"result":"\([^"]*\)".*/\1/p'; }

echo "Ожидаем готовности веб-интерфейса..."
TOKEN=""
DEFAULT_PASSWORD=0
for _ in $(seq 1 60); do
    TOKEN="$(login "$ZABBIX_ADMIN_PASSWORD" || true)"
    [ -n "$TOKEN" ] && break
    TOKEN="$(login zabbix || true)"
    if [ -n "$TOKEN" ]; then DEFAULT_PASSWORD=1; break; fi
    sleep 5
done

if [ -z "$TOKEN" ]; then
    echo "ВНИМАНИЕ: войти в Zabbix не удалось. Веб не поднялся (./logs.sh) или пароль меняли вручную."
    echo "Проверьте, что вход с дефолтным Admin/zabbix НЕ работает."
    exit 1
fi

# Встроенный хост ищет агента на 127.0.0.1, то есть внутри контейнера сервера,
# и поэтому всегда красный (10084 — его постоянный id). Агент живёт в соседнем контейнере, указываем его имя.
IFACE="$(api hostinterface.get '{"output":["interfaceid"],"hostids":"10084","filter":{"ip":"127.0.0.1"}}' "$TOKEN" \
    | sed -n 's/.*"interfaceid":"\([0-9]*\)".*/\1/p' || true)"
if [ -n "$IFACE" ]; then
    api hostinterface.update "{\"interfaceid\":\"$IFACE\",\"useip\":0,\"dns\":\"zabbix-agent\",\"ip\":\"\"}" "$TOKEN" > /dev/null
    echo "Встроенный хост подключён к агенту."
fi

# Пароль меняем последним: после смены Zabbix закрывает сессию
if [ "$DEFAULT_PASSWORD" -eq 1 ]; then
    api user.update "{\"userid\":\"1\",\"current_passwd\":\"zabbix\",\"passwd\":\"${ZABBIX_ADMIN_PASSWORD}\"}" "$TOKEN" > /dev/null
    echo "Пароль Admin изменён на значение ZABBIX_ADMIN_PASSWORD из .env"
fi

echo "Zabbix запущен: http://127.0.0.1:8080, логин Admin, пароль в .env"
echo "С другого компьютера: ssh -L 8080:127.0.0.1:8080 user@server"
