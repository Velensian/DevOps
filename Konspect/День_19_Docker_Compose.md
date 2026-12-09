<span style="--tn-background:#e64d4d;background-color:#e64d4d;">Задача</span>

Flask-приложение в одном контейнере должно ходить в PostgreSQL в другом.

Для этого хорошо бы использовать не ip, а что-то с помощью чего можно найти ip БД через имя, как в DNS

<span style="--tn-background:#e64d4d;background-color:#e64d4d;">Docker Compose</span> - инструмент, который описывает несколько контейнеров(сервисы, сети, тома) в одном файле и поднимает их одной командой. Вместо трех длинных docker run, один файл compose.yaml

Главное свойство: Compose создает для проекта общую сеть, со встроенным DNS. Каждый контейнер доступен остальным по имени своего сервиса. Сервис базы называется db, значит приложение просто подключается к хосту db, и Docker сам подставляет текущий ip, даже если контейнер пересоздали.

<span style="--tn-background:#e64d4d;background-color:#e64d4d;">YAML:</span> формат конфигурационных файлов. Правила: 

*   Ключ: значение;
*   вложенность задаётся **отступами из пробелов** (табуляция запрещена!), обычно по 2 пробела;
*   элемент списка начинается с -.

<span style="--tn-background:#e64d4d;background-color:#e64d4d;">Пример compose.yaml</span>

```
services:
 web:
   build: .
   ports:
     - "127.0.0.1:8000:8000"
   environment:
     DB_HOST: db
     DB_NAME: shop
     DB_USER: shop_app
     DB_PASSWORD: app_pass
   depends_on:
     - db
 db:
   image: postgres:16
   environment:
     POSTGRES_DB: shop
     POSTGRES_USER: shop_app
     POSTGRES_PASSWORD: app_pass
   volumes:
     - dbdata:/var/lib/postgresql/data
volumes:
 dbdata:
```

| Ключ | Что значит |
| --- | --- |
| `services` | список контейнеров проекта. Имена `web` и `db` это и **DNS-имена** |
| `build: .` | собрать образ из `Dockerfile` в этой папке |
| `image:` | взять готовый образ |
| `ports`, `volumes`, `environment` | то же, что `-p`, `-v`, `-e` в `docker run` |
| `DB_HOST: db` | приложение ищет базу по имени сервиса `db` |
| `POSTGRES_DB`, `POSTGRES_USER` | при первом запуске образ сам создаст базу `shop` и роль `shop_app` |
| `depends_on` | запускать `db` раньше `web` |
| `volumes:` внизу | объявление именованного тома `dbdata` |

<span style="--tn-background:#e64d4d;background-color:#e64d4d;">Команды сборки compose:</span>

| Команда | Что делает |
| --- | --- |
| `docker compose up -d --build` | собрать образы и поднять всё в фоне |
| `docker compose ps` | статус сервисов проекта |
| `docker compose logs имя` | логи сервиса |
| `docker compose down` | остановить и **удалить** контейнеры и сеть (тома остаются) |

Для проверки логов compose, используется команда docker copmose logs логи\_того\_что\_надо\_глянуть

### Конспект: день 19, Docker Compose - от ии

*   **Compose**: несколько контейнеров в одном файле `compose.yaml`, подъём одной командой.
*   **YAML**: `ключ: значение`, вложенность **отступами из пробелов** (табуляция запрещена), список через `-` .
*   Ключи сервиса: `build` или `image`, `ports`, `environment`, `volumes`, `depends_on`. Тома объявляются внизу в `volumes:`.
*   **Сеть Compose со встроенным DNS**: сервисы находят друг друга **по имени** (`DB_HOST: db`). База без `ports` доступна только внутри проекта.
*   **Переменные окружения**: настройки снаружи кода. Имена задаёт программа, которая их читает (`DB_*` наш код, `POSTGRES_*` образ). Значения на двух концах должны совпадать.
*   `POSTGRES_*` применяются только при **первом** запуске на пустом томе.
*   Команды: `docker compose up -d --build`, `ps`, `logs сервис`, `down` (тома живут), `down -v` (**удаляет тома**).
*   Изменил `environment`, значит, `up -d` пересоздаст контейнер. Изменил код, значит, нужен `--build`.
*   Диагностика: `500` значит ошибку в коде, смотри `logs`. `password authentication failed` значит, что неверен пароль **или имя роли**.
*   PID 1 не реагирует на `SIGTERM` без обработчика, отсюда `docker stop` ждёт 10 секунд.