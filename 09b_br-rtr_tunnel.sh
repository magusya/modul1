#!/bin/bash
# =============================================
# Модуль 1, Задание 6: GRE туннель на BR-RTR
# Запускать на: BR-RTR
# =============================================

echo "=== Создание GRE туннеля ==="
mkdir -p /etc/net/ifaces/tun0
cat > /etc/net/ifaces/tun0/options << 'EOF'
TYPE=iptun
TUNTYPE=gre
TUNLOCAL=172.16.2.2
TUNREMOTE=172.16.1.2
TUNOPTIONS='ttl 64'
HOST=ens18
NM_CONTROLLED=no
EOF
echo "10.0.0.2/30" > /etc/net/ifaces/tun0/ipv4address

echo "=== Перезапуск сети ==="
systemctl restart network

echo "=== Проверка ==="
ip -c a show tun0
ip tunnel show

echo "=== Проверка связи через туннель ==="
ping -c 3 10.0.0.1

echo "=== Готово ==="
