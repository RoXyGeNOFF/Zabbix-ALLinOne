# Zabbix — One Minute Setup (PostgreSQL)

[![CI](https://github.com/RoXyGeNOFF/Zabbix-ALLinOne/actions/workflows/ci.yml/badge.svg)](https://github.com/RoXyGeNOFF/Zabbix-ALLinOne/actions/workflows/ci.yml)

Набор bash-скриптов и `docker-compose.yml`, который поднимает полный стек Zabbix в Docker на чистом Linux-сервере.

## Что ставится

| Компонент | Образ | Версия |
|---|---|---|
| Zabbix Server | `zabbix/zabbix-server-pgsql` | `alpine-7.4-latest` |
| Zabbix Web (nginx) | `zabbix/zabbix-web-nginx-pgsql` | `alpine-7.4-latest` |
| Zabbix Agent | `zabbix/zabbix-agent` | `alpine-7.4-latest` |
| БД | `postgres` | `15` |

Теги привязаны к мажорной ветке 7.4 — `./update.sh` не переведёт стек на новый мажор сам по себе.

## Требования

- Linux (Debian/Ubuntu; автоустановка compose-плагина идёт через `apt-get`)
- `curl`, `openssl`, `sudo`
- Свободные порты: `10051` (server), `8080` (web, слушает только localhost)
- Docker ставится скриптом, если его нет

## Быстрый старт

```bash
git clone https://github.com/RoXyGeNOFF/Zabbix-ALLinOne.git
cd Zabbix-ALLinOne
chmod +x install.sh
./install.sh
```

Вход: `http://127.0.0.1:8080`, логин `Admin`, пароль — из `.env` (`ZABBIX_ADMIN_PASSWORD`).

## Что делает install.sh

1. Ставит Docker через `get.docker.com`, если его нет.
2. Проверяет compose-плагин (`docker compose version`) и ставит `docker-compose-plugin`, если нужно.
3. Если нет `.env` — копирует из `.env.example`, ставит права `600` и подставляет случайные пароли (`openssl rand -base64 24`) для `ZABBIX_ADMIN_PASSWORD` и `POSTGRES_PASSWORD`.
4. Поднимает стек: `docker compose up -d`.
5. Ждёт готовности веб-интерфейса (до 5 минут).
6. Через API подключает встроенный хост `Zabbix server` к агенту. По умолчанию Zabbix ищет агента на `127.0.0.1` внутри контейнера сервера, и хост всегда красный.
7. Меняет пароль `Admin` с дефолтного `zabbix` на значение из `.env`.

## Переменные .env

| Переменная | Назначение |
|---|---|
| `ZABBIX_ADMIN_PASSWORD` | Пароль веб-пользователя `Admin`. Применяется только при первом запуске `install.sh` — дальше меняйте пароль в веб-интерфейсе. |
| `POSTGRES_USER` | Пользователь БД (по умолчанию `zabbix`) |
| `POSTGRES_PASSWORD` | Пароль БД. Менять после первого запуска нельзя — данные уже созданы с ним. |
| `POSTGRES_DB` | Имя БД (по умолчанию `zabbix`) |
| `TZ` | Таймзона сервера и PHP |

## Команды

```bash
./status.sh     # Статус контейнеров
./logs.sh       # Логи в реальном времени
./update.sh     # Дамп БД в ./zbx_data/backup + обновление образов
./uninstall.sh  # Остановить стек, данные удалить по подтверждению
```

## Ограничения и безопасность

- **Веб слушает только `127.0.0.1:8080`.** Публиковать наружу — только за reverse-proxy с TLS. Zabbix ходит по HTTP, пароль уйдёт открытым текстом.
- **Проверьте, что смена пароля Admin прошла.** Если `install.sh` написал предупреждение, вход `Admin/zabbix` может остаться рабочим — смените пароль вручную.
- **`.env` содержит пароли** — права `600`, в git не коммитится (`.gitignore`).
- Данные БД лежат в bind-mount `./zbx_data/db`, а не в именованном volume. Бэкап = архив этого каталога или дамп из `./update.sh`.
- Порт `10051` открыт на всех интерфейсах — ограничьте файрволом до сети ваших агентов.
- Агент видит процессы, CPU, память и диски сервера. Диски показаны с префиксом `/hostfs`. Сетевой трафик считается только внутри контейнера: если он нужен, поставьте агент на хост.
- Стек однонодовый, без HA. PostgreSQL 15 поддерживается до ноября 2027.

💖 Поддержать разработчика

Если репозиторий был полезен:

Адрес (USDT TRC20): TDb2rmYkYGoX2o322JmPR12oAUJbkgtaWg
