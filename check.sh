`bash
#!/bin/sh
# check.sh - проверка структуры установки

echo "=== Проверка установленных скриптов ==="

for file in /etc/ttl-usb0.sh /etc/hotplug.d/iface/99-ttl-usb0; do
    if [ -f "$file" ]; then
        echo "✅ $file — существует"
    else
        echo "❌ $file — отсутствует!"
        exit 1
    fi
done

echo ""
echo "=== Проверка прав доступа ==="

for file in /etc/ttl-usb0.sh /etc/hotplug.d/iface/*.sh; do
    if [ -f "$file" ]; then
        perms=$(stat -c %a "$file")
        if [ "$perms" = "755" ] || [ "$perms" = "755" ]; then
            echo "✅ $file — права: $perms"
        else
            echo "⚠️  $file — некорректные права: $perms"
        fi
    fi
done

echo ""
echo "=== Проверка работы nftables ==="

if nft list chain inet fw4 mangle_postrouting >/dev/null 2>&1; then
    echo "✅ Цепочка inet fw4 mangle_postrouting существует"
else
    echo "⚠️  Цепочки inet fw4 mangle_postrouting не найдена"
fi

exit 0
