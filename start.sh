#!/bin/bash

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
RED='\033[0;31m'
NC='\033[0m'
BOLD='\033[1m'

echo -e "${GREEN}${BOLD}"
echo "╔════════════════════════════════════════════════════════════╗"
echo "║              🚚 GRUZEXPERT - ТЕРМИНАЛ                     ║"
echo "║         ТЕЛЕГРАМ БОТ С AI ПОМОЩНИКОМ v3.0                 ║"
echo "╚════════════════════════════════════════════════════════════╝"
echo -e "${NC}"

# Проверка Python
if ! command -v python3 &> /dev/null; then
    echo -e "${RED}❌ Python3 не найден${NC}"
    exit 1
fi

# Проверка наличия виртуального окружения
if [ ! -d "venv" ]; then
    echo -e "${YELLOW}🔧 Создание виртуального окружения...${NC}"
    python3 -m venv venv
    source venv/bin/activate
    echo -e "${YELLOW}📦 Установка зависимостей...${NC}"
    pip install --upgrade pip
    pip install aiogram==3.4.1 aiosqlite==0.19.0 aiohttp==3.9.1 python-dotenv==1.0.0
else
    source venv/bin/activate
    echo -e "${GREEN}✅ Виртуальное окружение активировано${NC}"
fi

# Проверка наличия .env файла
if [ ! -f ".env" ]; then
    echo -e "${RED}❌ Файл .env не найден!${NC}"
    echo -e "${YELLOW}Создаю шаблон .env файла...${NC}"
    cat > .env << 'EOF'
# Токен бота (получить у @BotFather)
BOT_TOKEN=8573711643:AAFceOUgqdnNFr_Wct2TPegImJSpGA-OwNQ

# OpenRouter API ключ (получить на openrouter.ai)
OPENROUTER_API_KEY=sk-or-v1-ваш_ключ_сюда

# Настройки email для отправки расчетов (опционально)
SMTP_USER=your-email@gmail.com
SMTP_PASSWORD=your-app-password
TARGET_EMAIL=orders@gruzexpert.info
EOF
    echo -e "${YELLOW}⚠️  Пожалуйста, отредактируйте .env файл и добавьте свои ключи!${NC}"
    echo -e "${YELLOW}   nano .env${NC}"
    exit 1
fi

# Загрузка переменных из .env
export $(grep -v '^#' .env | xargs)

# Проверка токена бота
if [ -z "$BOT_TOKEN" ]; then
    echo -e "${RED}❌ BOT_TOKEN не установлен в .env файле${NC}"
    exit 1
fi

# Проверка OpenRouter ключа
if [ -z "$OPENROUTER_API_KEY" ]; then
    echo -e "${YELLOW}⚠️  OPENROUTER_API_KEY не установлен. AI помощник будет недоступен.${NC}"
fi

# Создание необходимых директорий
mkdir -p data logs

# Остановка старых процессов
if [ -f "bot.pid" ]; then
    OLD_PID=$(cat bot.pid)
    echo -e "${YELLOW}⏹️  Останавливаю старый процесс (PID: $OLD_PID)...${NC}"
    kill -9 $OLD_PID 2>/dev/null
    rm bot.pid
fi

pkill -f "python.*bot.py" 2>/dev/null
sleep 2

# Запуск бота
echo -e "${YELLOW}🤖 Запуск Telegram бота...${NC}"
LOG_FILE="logs/bot_$(date +%Y%m%d_%H%M%S).log"
echo -e "${BLUE}📝 Лог-файл: $LOG_FILE${NC}"

python3 bot.py > "$LOG_FILE" 2>&1 &
BOT_PID=$!
echo $BOT_PID > bot.pid

sleep 3

# Проверка запуска
if kill -0 $BOT_PID 2>/dev/null; then
    echo -e "${GREEN}✅ БОТ ЗАПУЩЕН [PID: $BOT_PID]${NC}"
    
    # Проверка AI статуса
    if [ ! -z "$OPENROUTER_API_KEY" ] && [ "$OPENROUTER_API_KEY" != "sk-or-v1-ваш_ключ_сюда" ]; then
        echo -e "${GREEN}✅ AI ПОМОЩНИК АКТИВИРОВАН${NC}"
    else
        echo -e "${YELLOW}⚠️  AI ПОМОЩНИК НЕ АКТИВИРОВАН (нужен правильный ключ OpenRouter)${NC}"
    fi
    
    # Показываем последние строки лога
    echo -e "${BLUE}📋 Последние строки лога:${NC}"
    tail -n 5 "$LOG_FILE"
else
    echo -e "${RED}❌ ОШИБКА ЗАПУСКА${NC}"
    if [ -f "$LOG_FILE" ]; then
        echo -e "${YELLOW}Последние строки лога:${NC}"
        tail -n 20 "$LOG_FILE"
    fi
    exit 1
fi

echo ""
echo -e "${GREEN}${BOLD}════════════════════════════════════════════════════════════${NC}"
echo -e "${GREEN}${BOLD}           ✅ СИСТЕМА ЗАПУЩЕНА                              ${NC}"
echo -e "${GREEN}${BOLD}════════════════════════════════════════════════════════════${NC}"
echo ""
echo -e "📊 Лог-файл: ${GREEN}$LOG_FILE${NC}"
echo -e "🛑 Остановка: ${GREEN}./scripts/stop.sh${NC}"
echo -e "🔄 Перезапуск: ${GREEN}./scripts/restart.sh${NC}"
echo -e "📊 Статистика: ${GREEN}./scripts/stats.sh${NC}"
echo -e "📝 Просмотр лога: ${GREEN}tail -f $LOG_FILE${NC}"
