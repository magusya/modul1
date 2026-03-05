#!/bin/bash
# =============================================
# Модуль 1, Задание 10: DNS сервер на HQ-SRV
# Запускать на: HQ-SRV
# =============================================

echo "=== Установка BIND ==="
apt-get update && apt-get install -y bind

echo "=== Настройка named.conf ==="
cat > /etc/bind/named.conf << 'EOF'
options {
    listen-on { any; };
    forwarders { 77.88.8.8; 77.88.8.3; };
    allow-query { any; };
    dnssec-validation no;
};

zone "au-team.irpo" {
    type master;
    file "/etc/bind/zone/au-team.irpo";
};

zone "0.168.192.in-addr.arpa" {
    type master;
    file "/etc/bind/zone/192.168.0.rev";
};

zone "1.168.192.in-addr.arpa" {
    type master;
    file "/etc/bind/zone/192.168.1.rev";
};
EOF

echo "=== Создание директории для зон ==="
mkdir -p /etc/bind/zone

echo "=== Прямая зона au-team.irpo ==="
cat > /etc/bind/zone/au-team.irpo << 'EOF'
$TTL 86400
@   IN  SOA hq-srv.au-team.irpo. admin.au-team.irpo. (
        2026010101  ; Serial
        3600        ; Refresh
        600         ; Retry
        604800      ; Expire
        86400       ; Minimum TTL
)
@       IN  NS  hq-srv.au-team.irpo.

hq-rtr      IN  A   192.168.0.1
hq-srv      IN  A   192.168.0.2
hq-cli      IN  A   192.168.0.34
br-rtr       IN  A   192.168.1.1
br-srv       IN  A   192.168.1.2
docker      IN  A   172.16.2.1
web          IN  A   172.16.1.1
EOF

echo "=== Обратная зона 192.168.0.x ==="
cat > /etc/bind/zone/192.168.0.rev << 'EOF'
$TTL 86400
@   IN  SOA hq-srv.au-team.irpo. admin.au-team.irpo. (
        2026010101  ; Serial
        3600        ; Refresh
        600         ; Retry
        604800      ; Expire
        86400       ; Minimum TTL
)
@       IN  NS  hq-srv.au-team.irpo.

1       IN  PTR hq-rtr.au-team.irpo.
2       IN  PTR hq-srv.au-team.irpo.
34      IN  PTR hq-cli.au-team.irpo.
EOF

echo "=== Обратная зона 192.168.1.x ==="
cat > /etc/bind/zone/192.168.1.rev << 'EOF'
$TTL 86400
@   IN  SOA hq-srv.au-team.irpo. admin.au-team.irpo. (
        2026010101  ; Serial
        3600        ; Refresh
        600         ; Retry
        604800      ; Expire
        86400       ; Minimum TTL
)
@       IN  NS  hq-srv.au-team.irpo.
EOF

echo "=== Запуск BIND ==="
systemctl enable --now named

echo "=== Проверка конфигурации ==="
named-checkconf
named-checkzone au-team.irpo /etc/bind/zone/au-team.irpo

echo "=== Проверка разрешения имён ==="
echo ">>> Выполните: nslookup hq-srv.au-team.irpo 127.0.0.1"

echo "=== Готово ==="
