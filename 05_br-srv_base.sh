#!/bin/bash
# =============================================
# Модуль 1, Задание 1: Базовая настройка BR-SRV
# Запускать на: BR-SRV
# =============================================

echo "=== Настройка имени хоста ==="
hostnamectl set-hostname br-srv.au-team.irpo

echo "=== Настройка интерфейса ==="
mkdir -p /etc/net/ifaces/ens18
cat > /etc/net/ifaces/ens18/options << 'EOF'
BOOTPROTO=static
TYPE=eth
NM_CONTROLLED=no
EOF
echo "192.168.1.2/28" > /etc/net/ifaces/ens18/ipv4address
echo "default via 192.168.1.1" > /etc/net/ifaces/ens18/ipv4route

echo "=== DNS ==="
echo "nameserver 77.88.8.8" > /etc/resolv.conf

echo "=== Перезапуск сети ==="
systemctl restart network

echo "=== Проверка ==="
ip -c a
ping -c 2 192.168.1.1
ping -c 2 8.8.8.8

echo "=== BR-SRV настроен ==="
