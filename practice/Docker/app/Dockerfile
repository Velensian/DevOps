FROM python:3.12-slim
WORKDIR /app
LABEL org.opencontainers.image.source=https://github.com/Velensian/DevOps
COPY requirements.txt .
RUN pip install -r requirements.txt
COPY . .
EXPOSE 8000
CMD ["gunicorn", "--bind", "0.0.0.0:8000", "--workers", "3", "app:app"]
