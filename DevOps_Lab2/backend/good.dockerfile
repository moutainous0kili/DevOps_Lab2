#устанавливаем фиксированную версию питона
FROM python:3.11-slim AS builder

WORKDIR /app

# копируем только файл с зависимостями для их установки, а не всю папку
COPY requirements.txt .

# устанавливаем пакеты без кэша (--no-cache-dir) и все файлы не в системные папки, а в папки пользователя root
RUN pip install --no-cache-dir --user -r requirements.txt


# начинаем с чистого образа. Добавляем название этапа для читаемости
FROM python:3.11-slim AS runner

WORKDIR /app

# создаем отдельного пользователя appuser
RUN useradd -m appuser

# копируем зависимости из этапа builder в домашнюю папку нового пользователя.
COPY --from=builder /root/.local /home/appuser/.local

# копируем код приложения.
#Программа смотрит на файл dockerignore и копирует все файлы кроме тех, что указаны в dockerignore
# --chown сразу назначает владельца, чтобы у appuser были права на чтение файлов.
COPY --chown=appuser:appuser . .

# прописываем путь до новой папки
ENV PATH=/home/appuser/.local/bin:$PATH


# Выполняем healthcheck. Docker будет проверять доступность приложения каждые 30 секунд.
HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
  CMD python -c "import urllib.request; urllib.request.urlopen('http://localhost:8000/api/health')" || exit 1


# переключаем контекст с root на appuser перед запуском приложения.
USER appuser

EXPOSE 8000

CMD ["python", "app.py"]