Скрипты изменяют TTL и HopLimit пакетов для интерфейса USB-модема.

Требования OpenWrt 25.12

Интерфейс USB-модема называется usb0 (проверьте через ifconfig -a)

Используется nftables с цепочкой inet fw4 mangle_postrouting

Установлены пакеты: kmod-nft-*, procd_nftables
*******************************************************************************

/etc/ttl-usb0.sh - основной скрипт изменения TTL

/etc/hotplug.d/iface/99-ttl-usb0 - hotplug для интерфейса usb0

curl -sS https://raw.githubusercontent.com/Gosha1970/ttl-usb0.sh/main/install.sh | sh

