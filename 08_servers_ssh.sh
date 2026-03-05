#!/bin/bash
# =============================================
# Модуль 1, Задание 5: Настройка SSH на серверах
# Запускать на: HQ-SRV и BR-SRV
# =============================================

echo "=== Резервная копия sshd_config ==="
cp /etc/openssh/sshd_config /etc/openssh/sshd_config.bak

echo "=== Настройка SSH ==="
sed -i 's/^#\?Port .*/Port 2026/' /etc/openssh/sshd_config
sed -i 's/^#\?MaxAuthTries .*/MaxAuthTries 2/' /etc/openssh/sshd_config
sed -i 's/^#\?Banner .*/Banner \/etc\/ssh_banner/' /etc/openssh/sshd_config

# Разрешить вход только для sshuser
if ! grep -q "^AllowUsers" /etc/openssh/sshd_config; then
    echo "AllowUsers sshuser" >> /etc/openssh/sshd_config
else
    sed -i 's/^AllowUsers .*/AllowUsers sshuser/' /etc/openssh/sshd_config
fi

echo "=== Создание баннера ==="
echo "Authorized access only" > /etc/ssh_banner

echo "=== Перезапуск SSH ==="
systemctl restart sshd

echo "=== Проверка конфигурации ==="
grep -E "^(Port|AllowUsers|MaxAuthTries|Banner)" /etc/openssh/sshd_config

echo "=== Готово ==="
echo ">>> SSH доступен на порту 2026, только для sshuser"
