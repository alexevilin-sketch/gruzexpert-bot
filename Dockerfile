FROM python:3.11-slim

WORKDIR /app

# Создаем директории для данных и логов
RUN mkdir -p /app/data /app/logs

# Копируем requirements и устанавливаем зависимости
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Копируем код бота
COPY bot.py .

# Запускаем бота
CMD ["python", "bot.py"]
