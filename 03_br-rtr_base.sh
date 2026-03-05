#!/bin/bash
# =============================================
# Модуль 1, Задание 1: Базовая настройка BR-RTR
# Запускать на: BR-RTR
# =============================================

echo "=== Настройка имени хоста ==="
hostnamectl set-hostname br-rtr.au-team.irpo

echo "=== Включение маршрутизации ==="
echo "net.ipv4.ip_forward = 1" > /etc/sysctl.d/99-forward.conf
sysctl -p /etc/sysctl.d/99-forward.conf

echo "=== Интерфейс в сторону ISP (ens18) ==="
mkdir -p /etc/net/ifaces/ens18
cat > /etc/net/ifaces/ens18/options << 'EOF'
BOOTPROTO=static
TYPE=eth
NM_CONTROLLED=no
EOF
echo "172.16.2.2/28" > /etc/net/ifaces/ens18/ipv4address
echo "default via 172.16.2.1" > /etc/net/ifaces/ens18/ipv4route

echo "=== Интерфейс в сторону BR-SRV (ens19, не более 16 адресов = /28) ==="
mkdir -p /etc/net/ifaces/ens19
cat > /etc/net/ifaces/ens19/options << 'EOF'
BOOTPROTO=static
TYPE=eth
NM_CONTROLLED=no
EOF
echo "192.168.1.1/28" > /etc/net/ifaces/ens19/ipv4address

echo "=== DNS ==="
echo "nameserver 77.88.8.8" > /etc/resolv.conf

echo "=== Перезапуск сети ==="
systemctl restart network

echo "=== Настройка NAT (nftables) ==="
cat > /etc/nftables/nftables.nft << 'EOF'
#!/usr/sbin/nft

table inet filter {
    chain input {
        type filter hook input priority 0;
    }
    chain forward {
        type filter hook forward priority 0;
    }
    chain output {
        type filter hook output priority 0;
    }
}

table inet nat {
    chain postrouting {
        type nat hook postrouting priority srcnat;
        oifname "ens18" masquerade
    }
}
EOF

systemctl enable --now nftables
systemctl restart nftables

echo "=== Проверка ==="
ip -c a
ping -c 2 172.16.2.1
ping -c 2 8.8.8.8

echo "=== BR-RTR настроен ==="
