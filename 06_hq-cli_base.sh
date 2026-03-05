#!/bin/bash
# =============================================
# Модуль 1, Задание 1: Базовая настройка HQ-CLI
# Запускать на: HQ-CLI
# Временная статика, позже будет DHCP
# =============================================

echo "=== Настройка имени хоста ==="
hostnamectl set-hostname hq-cli.au-team.irpo

echo "=== Настройка интерфейса (VLAN 200, временно статика) ==="
mkdir -p /etc/net/ifaces/ens18
cat > /etc/net/ifaces/ens18/options << 'EOF'
BOOTPROTO=static
TYPE=eth
NM_CONTROLLED=no
EOF
echo "192.168.0.34/27" > /etc/net/ifaces/ens18/ipv4address
echo "default via 192.168.0.33" > /etc/net/ifaces/ens18/ipv4route

echo "=== DNS ==="
echo "nameserver 77.88.8.8" > /etc/resolv.conf

echo "=== Перезапуск сети ==="
systemctl restart network

echo "=== Проверка ==="
ip -c a
ping -c 2 192.168.0.33
ping -c 2 8.8.8.8

echo "=== HQ-CLI настроен (временная статика) ==="
echo ">>> После настройки DHCP переключите на BOOTPROTO=dhcp"
