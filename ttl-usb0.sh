#!/bin/sh

ACTION="$1"          # "add" или "del"
IFACE="usb0"         # интерфейс USB-модема телефона
TTL_VALUE=65
CHAIN="inet fw4 mangle_postrouting"

# --- Проверяем, существует ли цепочка fw4 ---
nft list chain $CHAIN >/dev/null 2>&1 || {
    logger -t ttl-usb0 "fw4 chain not found, exiting"
    exit 0
}

case "$ACTION" in
    add)
        # Проверяем, нет ли уже нашего правила (чтобы не дублировать)
        if nft list chain $CHAIN 2>/dev/null | grep -q "oifname \"$IFACE\" ip ttl set $TTL_VALUE"; then
            logger -t ttl-usb0 "TTL rule already exists, skip"
            exit 0
        fi

        nft insert rule $CHAIN oifname "$IFACE" ip ttl set $TTL_VALUE
        nft insert rule $CHAIN oifname "$IFACE" ip6 hoplimit set $TTL_VALUE
        logger -t ttl-usb0 "TTL rules added for $IFACE"
        ;;

    del)
        # Удаляем правило IPv4, если оно есть
        HANDLE=$(nft -a list chain $CHAIN 2>/dev/null | \
                 grep "oifname \"$IFACE\" ip ttl set $TTL_VALUE" | \
                 grep -o 'handle [0-9]*' | awk '{print $2}')

        if [ -n "$HANDLE" ]; then
            nft delete rule $CHAIN handle $HANDLE
            logger -t ttl-usb0 "Deleted IPv4 TTL rule (handle $HANDLE)"
        fi

        # Удаляем правило IPv6, если оно есть
        HANDLE6=$(nft -a list chain $CHAIN 2>/dev/null | \
                  grep "oifname \"$IFACE\" ip6 hoplimit set $TTL_VALUE" | \
                  grep -o 'handle [0-9]*' | awk '{print $2}')

        if [ -n "$HANDLE6" ]; then
            nft delete rule $CHAIN handle $HANDLE6
            logger -t ttl-usb0 "Deleted IPv6 TTL rule (handle $HANDLE6)"
        fi

        # Если ни одно правило не найдено — просто сообщаем в лог
        if [ -z "$HANDLE" ] && [ -z "$HANDLE6" ]; then
            logger -t ttl-usb0 "No TTL rules found for $IFACE"
        fi
        ;;
esac

exit 0
