#!/usr/bin/env bash
set -euo pipefail

# ============================================================
#  Установка RemnaNode (Remnawave Node)
#  Запуск: bash <(curl -fsSL <ваша-приватная-ссылка-на-raw>)
#  либо:   curl -fsSL <ссылка> -o install.sh && bash install.sh
# ============================================================

echo "=== 1. Установка Docker ==="
if command -v docker &>/dev/null; then
    echo "Docker уже установлен, пропускаем."
else
    curl -fsSL https://get.docker.com | sh -
fi

echo "=== 2. Создание директорий ==="
mkdir -p /opt/remnanode
mkdir -p /var/log/remnanode

echo "=== 3. Проверка наличия nano (на всякий случай) ==="
if ! command -v nano &>/dev/null; then
    echo "nano не найден, устанавливаем..."
    if command -v apt-get &>/dev/null; then
        apt-get update -y && apt-get install -y nano
    elif command -v yum &>/dev/null; then
        yum install -y nano
    else
        echo "Не удалось определить пакетный менеджер, nano не установлен (не критично)."
    fi
fi

echo "=== 4. Ввод SECRET_KEY ==="
read -rp "Введите SECRET_KEY, который вы скопировали из панели Remnawave: " SECRET_KEY

if [[ -z "$SECRET_KEY" ]]; then
    echo "SECRET_KEY не может быть пустым. Прерывание установки."
    exit 1
fi

echo "=== 5. Создание docker-compose.yml ==="
cat > /opt/remnanode/docker-compose.yml <<EOF
services:
  remnanode:
    container_name: remnanode
    hostname: remnanode
    image: remnawave/node:latest
    network_mode: host
    restart: always
    volumes:
      - /var/log/remnanode:/var/log/remnanode
    cap_add:
      - NET_ADMIN
    ulimits:
      nofile:
        soft: 1048576
        hard: 1048576
    environment:
      - NODE_PORT=2222
      - SECRET_KEY=${SECRET_KEY}
EOF

echo "docker-compose.yml создан в /opt/remnanode/"

echo "=== 6. Запуск контейнера ==="
cd /opt/remnanode
docker compose up -d

echo ""
echo "============================================================"
echo " Нода запущена. Сейчас откроются логи (Ctrl+C для выхода)."
echo " Дальше продолжите создание ноды в панели Remnawave и"
echo " проверьте, что она подключилась успешно."
echo "============================================================"
echo ""
sleep 2

docker compose logs -f -t
