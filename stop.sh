#!/bin/bash

GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${YELLOW}🛑 Останавливаем бота...${NC}"

# Остановка по PID файлу
if [ -f "bot.pid" ]; then
    PID=$(cat bot.pid)
    if kill -0 $PID 2>/dev/null; then
        echo -e "${GREEN}   Найден процесс с PID: $PID${NC}"
        kill -9 $PID 2>/dev/null
        echo -e "${GREEN}   Процесс остановлен${NC}"
    else
        echo -e "${RED}   Процесс с PID $PID не найден${NC}"
    fi
    rm bot.pid
fi

# Дополнительная очистка процессов
pkill -f "python.*bot.py" 2>/dev/null

echo -e "${GREEN}✅ Бот остановлен${NC}"
