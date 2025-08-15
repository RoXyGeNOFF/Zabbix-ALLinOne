
# Zabbix — One Minute Setup (PostgreSQL)

Готовый набор скриптов для установки Zabbix за 1 минуту на Docker.

## Быстрый старт
```bash
git clone https://github.com/YourUser/zabbix-one-minute-setup.git
cd zabbix-one-minute-setup
chmod +x install.sh
./install.sh
```

После запуска:
- Zabbix Web будет доступен на `http://<IP-сервера>:8080`
- Логин: `Admin`
- Пароль: из `.env` (переменная `ZABBIX_ADMIN_PASSWORD`)

## Полезные команды
```bash
./status.sh     # Статус контейнеров
./logs.sh       # Логи в реальном времени
./update.sh     # Обновить образы
./uninstall.sh  # Остановить и удалить данные
```
