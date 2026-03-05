#!/bin/bash
# =============================================
# Модуль 1, Задание 1-2: Базовая настройка ISP
# Запускать на: ISP
# =============================================

echo "=== Настройка имени хоста ==="
hostnamectl set-hostname isp.au-team.irpo

echo "=== Включение маршрутизации ==="
echo "net.ipv4.ip_forward = 1" > /etc/sysctl.d/99-forward.conf
sysctl -p /etc/sysctl.d/99-forward.conf

echo "=== Настройка интерфейсов ==="

# WAN (интернет по DHCP) — ens19 (или ens18, зависит от стенда)
# Убедитесь, что WAN-интерфейс уже настроен и получает DHCP

# Интерфейс в сторону HQ-RTR (172.16.1.0/28)
mkdir -p /etc/net/ifaces/ens20
cat > /etc/net/ifaces/ens20/options << 'EOF'
BOOTPROTO=static
TYPE=eth
NM_CONTROLLED=no
EOF
echo "172.16.1.1/28" > /etc/net/ifaces/ens20/ipv4address

# Интерфейс в сторону BR-RTR (172.16.2.0/28)
mkdir -p /etc/net/ifaces/ens21
cat > /etc/net/ifaces/ens21/options << 'EOF'
BOOTPROTO=static
TYPE=eth
NM_CONTROLLED=no
EOF
echo "172.16.2.1/28" > /etc/net/ifaces/ens21/ipv4address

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
        oifname "ens19" masquerade
    }
}
EOF

systemctl enable --now nftables
systemctl restart nftables

echo "=== Настройка DNS ==="
echo "nameserver 77.88.8.8" > /etc/resolv.conf

echo "=== Проверка ==="
ip -c a
ping -c 2 8.8.8.8

echo "=== ISP настроен ==="
