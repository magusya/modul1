#!/bin/bash
# =============================================
# Модуль 1, Задание 11: Настройка часового пояса
# Запускать на: ВСЕХ устройствах
# =============================================

echo "=== Доступные часовые пояса России ==="
echo "  Europe/Moscow"
echo "  Europe/Samara"
echo "  Asia/Yekaterinburg"
echo "  Asia/Omsk"
echo "  Asia/Krasnoyarsk"
echo "  Asia/Irkutsk"
echo "  Asia/Yakutsk"
echo "  Asia/Vladivostok"
echo "  Asia/Kamchatka"
echo ""

# Измените часовой пояс согласно месту проведения экзамена
TIMEZONE="Europe/Moscow"

echo "=== Установка часового пояса: $TIMEZONE ==="
timedatectl set-timezone $TIMEZONE

echo "=== Проверка ==="
timedatectl

echo "=== Готово ==="
