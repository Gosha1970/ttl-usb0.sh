#!/bin/sh
# install.sh - установка скриптов TTL через curl | sh

echo "📥 Установка ttl-usb0 на OpenWrt..."

# 1. Создаем временную директорию
TMPDIR="/tmp/ttl-install"
mkdir -p "$TMPDIR"

# 2. Скачиваем архив репозитория (вместо tar.gz используем git clone или curl + tar без strip-components)
ARCHIVE="https://github.com/Gosha1970/ttl-usb0.sh/archive/refs/heads/main.tar.gz"
curl -L -o "$TMPDIR/github.tar.gz" "$ARCHIVE" || {
    echo "❌ Ошибка скачивания архива с GitHub. Проверьте подключение к сети."
    exit 1
}

# 3. Распаковываем (БЕЗ --strip-components)
tar xzf "$TMPDIR/github.tar.gz" -C "$TMPDIR" || {
    echo "❌ Ошибка распаковки архива."
    exit 1
}

# 4. Копируем скрипты в нужные места

# ttl-usb0.sh → /etc/
if [ -f "$TMPDIR/ttl-usb0.sh" ]; then
    cp "$TMPDIR/ttl-usb0.sh" /etc/
else
    echo "⚠️ Файл ttl-usb0.sh не найден в архиве."
fi

# hotplug.d/iface/99-ttl-usb0 → /etc/hotplug.d/iface/
mkdir -p /etc/hotplug.d/iface
if [ -f "$TMPDIR/hotplug.d/iface/99-ttl-usb0" ]; then
    cp "$TMPDIR/hotplug.d/iface/99-ttl-usb0" /etc/hotplug.d/iface/
else
    echo "⚠️ Файл hotplug скрипта не найден в архиве, создаем новый."
    # Создаем базовый hotplug скрипт если его нет в репозитории
    cat > /etc/hotplug.d/iface/99-ttl-usb0 << 'EOF'
#!/bin/sh

# Реагируем только на наш интерфейс
[ "$INTERFACE" = "usb0" ] || exit 0

case "$ACTION" in
    ifup)
        # Задержка 10 секунд в фоне, чтобы не блокировать горячее подключение
        (
            sleep 10
            /etc/ttl-usb0.sh add
        ) &
        ;;
    ifdown)
        # При отключении удаляем правило сразу, без задержки
        /etc/ttl-usb0.sh del
        ;;
esac

exit 0
EOF
fi

# 5. Даем права запуска
chmod +x /etc/ttl-usb0.sh "/etc/hotplug.d/iface/99-ttl-usb0" 2>/dev/null || true

# 6. Удаляем временные файлы
rm -rf "$TMPDIR"

# 7. Сообщения об успехе
echo "✅ Установка завершена!"
echo "📝 Проверьте настройки:"
echo "   /etc/ttl-usb0.sh - основной скрипт изменения TTL"
echo "   /etc/hotplug.d/iface/99-ttl-usb0 - hotplug для интерфейса usb0"
echo ""
echo "⚠️  Перезагрузите интерфейс (ifup/ifdown) или устройство, чтобы применить изменения."

exit 0
