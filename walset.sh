#!/bin/sh
wal -i "$1"
pkill lemonbar
bash ~/.config/i3/bar.sh &
