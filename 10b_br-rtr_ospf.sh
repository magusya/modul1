#!/bin/bash
# =============================================
# Модуль 1, Задание 7: Динамическая маршрутизация OSPF на BR-RTR
# Запускать на: BR-RTR
# =============================================

echo "=== Установка FRR ==="
apt-get update && apt-get install -y frr

echo "=== Включение OSPF в FRR ==="
sed -i 's/^ospfd=no/ospfd=yes/' /etc/frr/daemons

echo "=== Запуск FRR ==="
systemctl enable --now frr
systemctl restart frr

echo "=== Настройка OSPF ==="
vtysh << 'EOF'
configure terminal
router ospf
 network 10.0.0.0/30 area 0
 network 192.168.1.0/28 area 0
 passive-interface ens19
exit
interface tun0
 ip ospf authentication message-digest
 ip ospf message-digest-key 1 md5 P@ssw0rd
exit
exit
write memory
EOF

echo "=== Проверка ==="
vtysh -c "show ip ospf neighbor"
vtysh -c "show ip route ospf"

echo "=== Проверка связи с HQ ==="
ping -c 3 192.168.0.1
ping -c 3 192.168.0.2

echo "=== Готово ==="
