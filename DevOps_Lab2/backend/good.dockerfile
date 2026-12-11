FROM python:3.11-slim AS builder

WORKDIR /app

COPY requirements.txt .

RUN python -m pip install --no-cache-dir --user -r requirements.txt


FROM python:3.11-slim AS runner

WORKDIR /app

# Устанавливаем доступные обновления системных пакетов.
RUN apt-get update \
    && apt-get upgrade -y \
    && rm -rf /var/lib/apt/lists/*

# Обновляем инструменты Python и пакеты из отчёта Trivy.
RUN python -m pip install --no-cache-dir --upgrade \
    pip setuptools "wheel>=0.46.2" "jaraco.context>=6.1.0"

RUN useradd -m appuser

COPY --from=builder --chown=appuser:appuser \
    /root/.local /home/appuser/.local

COPY --chown=appuser:appuser . .

ENV PATH=/home/appuser/.local/bin:$PATH

HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
    CMD python -c "import urllib.request; urllib.request.urlopen('http://localhost:8000/api/health')" || exit 1

USER appuser

EXPOSE 8000

CMD ["python", "app.py"]