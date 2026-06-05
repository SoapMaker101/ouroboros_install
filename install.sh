#!/bin/bash
# Установщик Ouroboros на Ubuntu VPS (Xorek и аналоги).
# Использование (на сервере, после ssh):
#   Если нет curl: apt update && apt install -y curl
#   curl -fsSL "https://raw.githubusercontent.com/SoapMaker101/ouroboros_install/main/install.sh" | bash
#
# Переустановка:
#   OUROBOROS_REINSTALL=1 curl -fsSL "..." | bash

set -euo pipefail

OUROBOROS_UPSTREAM="https://github.com/razzant/ouroboros.git"
OUROBOROS_API="https://api.github.com/repos/razzant/ouroboros/releases/latest"
INSTALL_DIR="${OUROBOROS_INSTALL_DIR:-/root/ouroboros}"

step() {
  echo ""
  echo ">>> $1"
}

die() {
  echo ""
  echo "ОШИБКА: $1" >&2
  exit 1
}

step "[1/7] Проверка системы..."

if [[ "$(uname -s 2>/dev/null || true)" != "Linux" ]]; then
  die "Этот скрипт рассчитан на Linux (Ubuntu на VPS)."
fi

if [[ "$(id -u)" -ne 0 ]]; then
  die "Вы вошли не как root (сейчас: $(whoami)). Установка невозможна.
Выйдите: exit
Подключитесь снова: ssh root@ВАШ_IP
Проверьте, что в начале строки root@..., а не ubuntu@... или другое имя.
Затем снова запустите команду curl | bash."
fi

if [[ -x "${INSTALL_DIR}/.venv/bin/ouroboros" ]] && [[ "${OUROBOROS_REINSTALL:-0}" != "1" ]]; then
  echo ""
  echo "Ouroboros уже установлен в ${INSTALL_DIR}"
  echo "Версия: $(cat "${INSTALL_DIR}/VERSION" 2>/dev/null || echo 'неизвестно')"
  echo ""
  echo "Дальше (если ещё не запускали):"
  echo "  screen -S ouroboros"
  echo "  cd ${INSTALL_DIR} && source .venv/bin/activate && ouroboros server"
  echo ""
  echo "Переустановка: OUROBOROS_REINSTALL=1 и снова эта команда curl | bash"
  exit 0
fi

step "[2/7] Устанавливаю системные пакеты (apt)..."

export DEBIAN_FRONTEND=noninteractive
apt-get update -qq
if ! command -v curl >/dev/null 2>&1 || ! curl --version >/dev/null 2>&1; then
  echo "    curl отсутствует или сломан — переустанавливаю..."
  apt-get install -y --reinstall curl ca-certificates 2>/dev/null || apt-get install -y curl ca-certificates
fi
apt-get install -y python3 python3-venv python3-pip git curl ca-certificates
command -v curl >/dev/null 2>&1 || die "curl не установился. Выполните: apt install --reinstall -y curl"

step "[3/7] Определяю последний стабильный релиз Ouroboros..."

API_JSON="$(curl -fsSL --retry 3 --retry-delay 2 "${OUROBOROS_API}")" || \
  die "Не удалось связаться с api.github.com. Проверьте интернет на сервере."

TAG="$(echo "${API_JSON}" | grep -m1 '"tag_name"' | sed -E 's/.*"tag_name":[[:space:]]*"([^"]+)".*/\1/')"

if [[ -z "${TAG}" ]]; then
  die "Не удалось прочитать tag_name из ответа GitHub API."
fi

echo "    Будет установлена версия: ${TAG}"
echo "    Источник: ${OUROBOROS_UPSTREAM}"

if [[ "${OUROBOROS_REINSTALL:-0}" == "1" ]] && [[ -d "${INSTALL_DIR}" ]]; then
  echo "    Удаляю старую папку ${INSTALL_DIR} (переустановка)..."
  rm -rf "${INSTALL_DIR}"
fi

if [[ -d "${INSTALL_DIR}" ]]; then
  die "Папка ${INSTALL_DIR} уже существует. Удалите её вручную или задайте OUROBOROS_REINSTALL=1."
fi

step "[4/7] Скачиваю Ouroboros с GitHub (это может занять 1–3 минуты)..."

git clone --depth 1 --progress --branch "${TAG}" "${OUROBOROS_UPSTREAM}" "${INSTALL_DIR}"

cd "${INSTALL_DIR}"

step "[5/7] Создаю окружение Python..."

python3 -m venv .venv
# shellcheck disable=SC1091
source .venv/bin/activate

step "[6/7] Устанавливаю Python-пакеты (обычно 10–30 минут, не закрывайте окно)..."

python -m pip install --upgrade pip setuptools wheel
python -m pip install -r requirements.txt
python -m pip install -e . --no-deps

step "[7/7] Проверка установки..."

ouroboros --help >/dev/null
INSTALLED_VERSION="$(tr -d '[:space:]' < VERSION)"

echo ""
echo "========================================"
echo "  УСТАНОВКА ЗАВЕРШЕНА"
echo "  Релиз GitHub: ${TAG}"
echo "  VERSION:      ${INSTALLED_VERSION}"
echo "  Папка:        ${INSTALL_DIR}"
echo "========================================"
echo ""
echo "Дальше — запуск на сервере:"
echo ""
echo "  apt install -y screen"
echo "  screen -S ouroboros"
echo "  cd ${INSTALL_DIR}"
echo "  source .venv/bin/activate"
echo "  ouroboros server"
echo ""
echo "Отсоединиться от screen (программа продолжит работать):"
echo "  Ctrl+A, затем D"
echo ""
echo "На вашем Windows-компьютере — новое окно PowerShell (туннель):"
echo "  ssh -N -L 8765:127.0.0.1:8765 root@ВАШ_IP"
echo ""
echo "В браузере на ПК:"
echo "  http://127.0.0.1:8765"
echo ""
