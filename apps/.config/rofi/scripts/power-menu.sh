#!/usr/bin/env bash

opt_poweroff="  Power Off"
opt_reboot="  Reboot"
opt_hibernate="⏾  Hibernate"

options="$opt_poweroff\n$opt_reboot\n$opt_hibernate"
selected=$(echo -e "$options" | rofi -dmenu -i -p "Power" \
    -theme ~/.config/rofi/themes/rounded-nord.rasi \
    -theme-str 'entry { enabled: false; }')
case "$selected" in
    "$opt_poweroff")
        systemctl poweroff
        ;;
    "$opt_reboot")
        systemctl reboot
        ;;
    "$opt_hibernate")
        systemctl hibernate
        ;;
esac
