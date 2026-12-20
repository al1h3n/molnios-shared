#!/bin/sh
# Rofi on niri. XWayland on purpose: niri clips its blur to the rounded window
# geometry (rules.kdl). -x11 keeps WAYLAND_DISPLAY for the apps rofi launches.
# Rofi ignores Xsettings, so pass the output scale as DPI, and scale its px
# corner radius too so it stays 20 logical px like niri's clip.
scale=$(niri msg focused-output 2>/dev/null | sed -n 's/^[[:space:]]*Scale:[[:space:]]*\([0-9.]*\).*/\1/p')
dpi=$(awk -v s="${scale:-1}" 'BEGIN{printf "%d", 96*s + 0.5}')
r=$(awk -v s="${scale:-1}" 'BEGIN{printf "%d", 20*s + 0.5}')
exec rofi -x11 -normal-window -dpi "$dpi" \
    -theme-str "window{border-radius:${r}px;} headerbox{border-radius:${r}px ${r}px 0 0;}" "$@"
