#!/bin/bash
# =============================================
# Модуль 1, Задание 9: DHCP сервер на HQ-RTR
# Запускать на: HQ-RTR
# =============================================

echo "=== Установка DHCP сервера ==="
apt-get update && apt-get install -y dhcp-server

echo "=== Настройка DHCP ==="
cat > /etc/dhcp/dhcpd.conf << 'EOF'
subnet 192.168.0.32 netmask 255.255.255.224 {
    range 192.168.0.34 192.168.0.62;
    option routers 192.168.0.33;
    option domain-name-servers 192.168.0.2;
    option domain-name "au-team.irpo";
}
EOF

echo "=== Привязка DHCP к интерфейсу VLAN 200 ==="
# В зависимости от дистрибутива, файл конфигурации может отличаться
if [ -f /etc/sysconfig/dhcpd ]; then
    echo 'DHCPDARGS="ens19.200"' > /etc/sysconfig/dhcpd
fi

echo "=== Запуск DHCP ==="
systemctl enable --now dhcpd

echo "=== Проверка ==="
systemctl status dhcpd

echo "=== Готово ==="
echo ">>> Теперь на HQ-CLI переключите интерфейс на DHCP"
echo ">>> Измените BOOTPROTO=dhcp в /etc/net/ifaces/ens18/options"
echo ">>> И удалите файлы ipv4address и ipv4route"
