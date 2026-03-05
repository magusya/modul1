#!/bin/bash
# =============================================
# Модуль 1, Задание 9: Переключение HQ-CLI на DHCP
# Запускать на: HQ-CLI
# =============================================

echo "=== Переключение на DHCP ==="
cat > /etc/net/ifaces/ens18/options << 'EOF'
BOOTPROTO=dhcp
TYPE=eth
NM_CONTROLLED=no
EOF

rm -f /etc/net/ifaces/ens18/ipv4address
rm -f /etc/net/ifaces/ens18/ipv4route

echo "=== Перезапуск сети ==="
systemctl restart network

echo "=== Проверка ==="
ip -c a show ens18
ip route

echo "=== Готово ==="
echo ">>> HQ-CLI должен получить адрес из диапазона 192.168.0.34-62"
