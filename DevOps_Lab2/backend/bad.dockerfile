# 1. тег latest
FROM python:latest

WORKDIR /app

# 2. Неправильный порядок команд Copy и Run
COPY . .

# 3. не очищаем кэш
RUN pip install -r requirements.txt

EXPOSE 8000

CMD ["python", "app.py"]