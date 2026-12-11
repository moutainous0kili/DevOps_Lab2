# Старый полный образ для демонстрации проверки безопасности.
FROM python:3.11.0-bullseye

WORKDIR /app

COPY requirements.txt .
RUN python -m pip install --no-cache-dir -r requirements.txt

COPY . .

EXPOSE 8000

CMD ["python", "app.py"]