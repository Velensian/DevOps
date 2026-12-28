# compose-app

Счётчик посещений: Flask + gunicorn, PostgreSQL, Nginx с HTTPS.

## Первый запуск

1. Создать самоподписанный сертификат (из папки `compose-app`):
   ```
   mkdir -p nginx/certs
   openssl req -x509 -newkey rsa:2048 -nodes -days 365 \
     -keyout nginx/certs/key.pem -out nginx/certs/cert.pem \
     -subj "/CN=localhost" -addext "subjectAltName=DNS:localhost,IP:127.0.0.1"
   ```

2. Создать `.env` и вписать в него свой пароль:
   ```
   cp .env.example .env
   ```

3. Запустить:
   ```
   docker compose up -d --build
   ```

4. Открыть https://127.0.0.1:8443. Браузер предупредит о сертификате, он подписан не центром сертификации.

Проверка из терминала:
```
curl --cacert nginx/certs/cert.pem https://127.0.0.1:8443
```
