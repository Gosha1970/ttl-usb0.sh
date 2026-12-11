#!/bin/sh
# install.sh - установка скриптов TTL через curl | sh

echo "📥 Установка ttl-usb0 на OpenWrt..."

# 1. Создаем временную директорию
TMPDIR="/tmp/ttl-install"
mkdir -p "$TMPDIR"

# 2. Скачиваем архив репозитория
ARCHIVE="https://github.com/Gosha1970/ttl-usb0.sh/archive/refs/heads/main.tar.gz"
curl -L -o "$TMPDIR/github.tar.gz" "$ARCHIVE" || {
    echo "❌ Ошибка скачивания архива с GitHub. Проверьте подключение к сети."
    exit 1
}

# 3. Распаковываем
tar xzf "$TMPDIR/github.tar.gz" -C "$TMPDIR" --strip-components=1 || {
    echo "❌ Ошибка распаковки архива."
    exit 1
}

# 4. Копируем скрипты в нужные места
# ttl-usb0.sh → /etc/
cp "$TMPDIR/ttl-usb0.sh" /etc/

# hotplug.d/iface/99-ttl-usb0 → /etc/hotplug.d/iface/
mkdir -p /etc/hotplug.d/iface
if [ -f "$TMPDIR/hotplug.d/iface/99-ttl-usb0" ]; then
    cp "$TMPDIR/hotplug.d/iface/99-ttl-usb0" /etc/hotplug.d/iface/
else
    echo "⚠️ Файл hotplug скрипта не найден, пропускаем."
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

# 8. Предложение применить сразу
read -p "Запустить ifup для тестирования? [Y/n] " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    /etc/ttl-usb0.sh add >/dev/null 2>&1 || true
    echo "✅ Правила применены для usb0."
fi

exit 0
