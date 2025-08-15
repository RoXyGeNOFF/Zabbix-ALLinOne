
# Zabbix — One Minute Setup (PostgreSQL)

Готовый набор скриптов для установки Zabbix за 1 минуту на Docker.

## Быстрый старт
```bash
git clone https://github.com/RoXyGeNOFF/Zabbix-ALLinOne.git
cd Zabbix-ALLinOne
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
💖 Поддержать разработчика
Если репозиторий был полезен:

Адрес (USDT TRC20): TDb2rmYkYGoX2o322JmPR12oAUJbkgtaWg
