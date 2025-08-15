
#!/bin/bash
set -e

if ! command -v docker &> /dev/null; then
    echo "Docker не установлен. Устанавливаем..."
    curl -fsSL https://get.docker.com | sh
fi

if ! command -v docker compose &> /dev/null; then
    echo "Docker Compose не установлен. Устанавливаем..."
    sudo apt-get update && sudo apt-get install -y docker-compose-plugin
fi

if [ ! -f ".env" ]; then
    cp .env.example .env
    echo "Файл .env создан. Отредактируйте его перед запуском."
fi

docker compose up -d
echo "Zabbix запущен. Откройте http://<IP-сервера>:8080"
