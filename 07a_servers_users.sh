#!/bin/bash
# =============================================
# Модуль 1, Задание 3: Создание учётных записей
# Запускать на: HQ-SRV и BR-SRV
# =============================================

echo "=== Создание пользователя sshuser ==="
useradd -u 2026 -m sshuser
echo "sshuser:P@ssw0rd" | chpasswd

echo "=== Настройка sudo без пароля для sshuser ==="
echo "sshuser ALL=(ALL) NOPASSWD: ALL" > /etc/sudoers.d/sshuser
chmod 440 /etc/sudoers.d/sshuser

echo "=== Готово ==="
echo ">>> Проверка: su - sshuser && sudo whoami"
