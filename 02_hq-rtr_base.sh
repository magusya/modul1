#!/bin/bash
# =============================================
# Модуль 1, Задания 1,4: Базовая настройка HQ-RTR + VLAN
# Запускать на: HQ-RTR
# =============================================

echo "=== Настройка имени хоста ==="
hostnamectl set-hostname hq-rtr.au-team.irpo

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
echo "172.16.1.2/28" > /etc/net/ifaces/ens18/ipv4address
echo "default via 172.16.1.1" > /etc/net/ifaces/ens18/ipv4route

echo "=== Базовый trunk-интерфейс (ens19) ==="
mkdir -p /etc/net/ifaces/ens19
cat > /etc/net/ifaces/ens19/options << 'EOF'
BOOTPROTO=static
TYPE=eth
NM_CONTROLLED=no
EOF

echo "=== VLAN 100 (HQ-SRV, не более 32 адресов = /27) ==="
mkdir -p /etc/net/ifaces/ens19.100
cat > /etc/net/ifaces/ens19.100/options << 'EOF'
BOOTPROTO=static
TYPE=vlan
PARENT=ens19
VID=100
NM_CONTROLLED=no
EOF
echo "192.168.0.1/27" > /etc/net/ifaces/ens19.100/ipv4address

echo "=== VLAN 200 (HQ-CLI, не менее 16 адресов = /27) ==="
mkdir -p /etc/net/ifaces/ens19.200
cat > /etc/net/ifaces/ens19.200/options << 'EOF'
BOOTPROTO=static
TYPE=vlan
PARENT=ens19
VID=200
NM_CONTROLLED=no
EOF
echo "192.168.0.33/27" > /etc/net/ifaces/ens19.200/ipv4address

echo "=== VLAN 999 (Управление, не более 8 адресов = /29) ==="
mkdir -p /etc/net/ifaces/ens19.999
cat > /etc/net/ifaces/ens19.999/options << 'EOF'
BOOTPROTO=static
TYPE=vlan
PARENT=ens19
VID=999
NM_CONTROLLED=no
EOF
echo "192.168.0.65/29" > /etc/net/ifaces/ens19.999/ipv4address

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
ping -c 2 172.16.1.1
ping -c 2 8.8.8.8

echo "=== HQ-RTR настроен ==="
