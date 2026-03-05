#!/bin/bash
# =============================================
# Модуль 1, Задание 3: Создание net_admin на маршрутизаторах
# Запускать на: HQ-RTR и BR-RTR
# =============================================

echo "=== Создание пользователя net_admin ==="
useradd -m net_admin
echo "net_admin:P@ssw0rd" | chpasswd

echo "=== Настройка sudo без пароля для net_admin ==="
echo "net_admin ALL=(ALL) NOPASSWD: ALL" > /etc/sudoers.d/net_admin
chmod 440 /etc/sudoers.d/net_admin

echo "=== Готово ==="
echo ">>> Проверка: su - net_admin && sudo whoami"
