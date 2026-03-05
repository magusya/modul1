#!/bin/bash
# =============================================
# Модуль 1, Задание 1: Базовая настройка HQ-SRV
# Запускать на: HQ-SRV
# =============================================

echo "=== Настройка имени хоста ==="
hostnamectl set-hostname hq-srv.au-team.irpo

echo "=== Настройка интерфейса (VLAN 100) ==="
mkdir -p /etc/net/ifaces/ens18
cat > /etc/net/ifaces/ens18/options << 'EOF'
BOOTPROTO=static
TYPE=eth
NM_CONTROLLED=no
EOF
echo "192.168.0.2/27" > /etc/net/ifaces/ens18/ipv4address
echo "default via 192.168.0.1" > /etc/net/ifaces/ens18/ipv4route

echo "=== DNS ==="
echo "nameserver 77.88.8.8" > /etc/resolv.conf

echo "=== Перезапуск сети ==="
systemctl restart network

echo "=== Проверка ==="
ip -c a
ping -c 2 192.168.0.1
ping -c 2 8.8.8.8

echo "=== HQ-SRV настроен ==="
