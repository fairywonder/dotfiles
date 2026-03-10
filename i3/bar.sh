#!/bin/dash
. ~/.cache/wal/colors.sh

fifo="/tmp/dwmbar.fifo"
[ -e "$fifo" ] && rm "$fifo"
mkfifo "$fifo"
exec 3<>"$fifo"
trap 'pkill -P $$ 2>/dev/null; rm "$fifo" 2>/dev/null; exit' EXIT TERM INT
trap 'pkill -P $$' EXIT
pkill -f "pactl subscribe" 2>/dev/null

# Workspaces
(
    while :; do
        ws=$(i3-msg -t get_workspaces 2>/dev/null | tr ',' '\n' | grep -o '"name":"[^"]*"' | sed 's/"name":"//;s/"//' | while read -r name; do
            focused=$(i3-msg -t get_workspaces 2>/dev/null | tr ',' '\n' | grep "\"name\":\"$name\"" | grep -c '"focused":true')
            case "$name" in
                1) label="I" ;;
                2) label="II" ;;
                3) label="III" ;;
                4) label="IV" ;;
                5) label="V" ;;
                *) label="$name" ;;
            esac
            if [ "$focused" -gt 0 ]; then
                printf "%%{F$color6} %s %%{F-}" "$label"
            else
                printf "%%{F$color8} %s %%{F-}" "$label"
            fi
        done)
        echo "WRK$ws" >&3
        sleep 0.5
    done
) &

# Volume
(
    get_vol() {
        if pactl get-sink-mute @DEFAULT_SINK@ | grep -q 'yes'; then
            echo "VOL mute" >&3
        else
            vol=$(pactl get-sink-volume @DEFAULT_SINK@ | awk '{print $5}')
            echo "VOL vol $vol" >&3
        fi
    }
    get_vol
    pactl subscribe | while read -r event; do
        case "$event" in *'sink'*) get_vol ;; esac
    done
) &

# WiFi
(
    while :; do
        ssid=$(nmcli -t -f active,ssid dev wifi 2>/dev/null | awk -F: '/^yes/{print $2}')
        if [ -z "$ssid" ]; then
            echo "WIF disconnected" >&3
        else
            echo "WIF $ssid" >&3
        fi
        sleep 5
    done
) &

# Time
(
    while :; do
        echo "DAT$(date +'%m.%d  %H:%M')" >&3
        sleep 30
    done
) &

while read -r line <&3; do
    case "$line" in
        DAT*) time="${line#???}" ;;
        VOL*) volume="${line#???}" ;;
        WIF*) wifi="${line#???}" ;;
        WRK*) workspaces="${line#???}" ;;
    esac
    echo "%{l}  $workspaces  %{c}$time%{r}  $volume   $wifi  "
done | lemonbar -g 1900x30+10+8 -B "$background" -F "$foreground" -f "DejaVu Sans Mono:size=11"
