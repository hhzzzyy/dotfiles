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

    BRIGHT=$(brightnessctl -m 2>/dev/null | awk -F, '{gsub("%","",$4); print $4}')
    [ -z "$BRIGHT" ] && BRIGHT="?"

    VOL=$(wpctl get-volume @DEFAULT_AUDIO_SINK@ 2>/dev/null \
        | awk '{printf "%d", $2 * 100}')
    wpctl get-volume @DEFAULT_AUDIO_SINK@ 2>/dev/null | grep -q MUTED && VOL="${VOL}M"

    echo " $WIFI | $IP | M:$MEM | T:${CPU_TEMP}°C | BRI:${BRIGHT}% | VOL:${VOL}% | B:${BAT}%${CHG} | [$TIME] "

    sleep 0.5
done
