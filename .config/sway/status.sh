#!/bin/bash

while true; do
    TIME=$(date '+%Y-%m-%d %H:%M')

    BAT=$(cat /sys/class/power_supply/macsmc-battery/capacity 2>/dev/null)
    STATUS=$(cat /sys/class/power_supply/macsmc-battery/status 2>/dev/null)

    case "$STATUS" in
	Charging)
            CHG="+"
            ;;
	Full)
            CHG="="
            ;;
	*)
            CHG="-"
            ;;
    esac

    CPU_TEMP=$(cat /sys/class/thermal/thermal_zone0/temp 2>/dev/null)
    CPU_TEMP=$((CPU_TEMP/1000))

    MEM=$(free -h | awk '/Mem:/ {print $3 "/" $2}')

    WIFI=$(nmcli -t -f active,ssid dev wifi \
        | grep '^yes' \
        | cut -d: -f2)

    IP=$(ip route get 1.1.1.1 2>/dev/null \
    | awk '{for(i=1;i<=NF;i++) if($i=="src") print $(i+1)}')
    [ -z "$IP" ] && IP="NoNet"

    echo "[$TIME] | $WIFI | $IP | B:${BAT}%${CHG} | T:${CPU_TEMP}°C | M:$MEM"

    sleep 2
done
