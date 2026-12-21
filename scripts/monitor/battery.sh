#!/usr/bin/env sh
# Battery: icon + charge (hyprlock, Main+Ctrl+F1). First BAT* found; PCs have none.
for bat in /sys/class/power_supply/BAT*; do break; done
[ -d "$bat" ] || { echo "󰦉 No battery"; exit 0; }

cap=$(cat "$bat/capacity")
[ "$(cat "$bat/status")" = Charging ] && { echo " Charging $cap%"; exit 0; }

if [ "$cap" -ge 90 ]; then i=""
elif [ "$cap" -ge 60 ]; then i=""
elif [ "$cap" -ge 40 ]; then i=""
elif [ "$cap" -ge 10 ]; then i=""
else i=""
fi
echo "$i $cap%"
