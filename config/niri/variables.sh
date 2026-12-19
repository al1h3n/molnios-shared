#!/bin/sh

set -a

l_path=$MOLNIOS_DIR
conf=$MOLNIOS_DIR/config
scripts=$MOLNIOS_DIR/scripts

shell=sh
terminal="wezterm start --" # For Noctalia v5 color generation.
terminal_wezterm_forced="wezterm --config-file $conf/wezterm/wezterm.lua start --"
terminal_kitty="kitty -1 -c $conf/kitty/kitty.conf"
multiterminal="$terminal zellij -c $conf/zellij/config.kdl"

# Rofi.
rofi_noicons="-no-show-icons -theme-str 'listview{columns: 1;}'"
rofi_icons="-show-icons"
# XWayland on purpose (rounded blur, see rules.kdl). xwayland-satellite only
# scales X apps that read Xsettings (GTK/Qt); rofi does not, so at a fractional
# output scale it renders at 96 DPI and looks smaller than everything else.
# Hand it the focused output's scale as DPI instead.
rofi_scale=$(niri msg focused-output 2>/dev/null | sed -n 's/^[[:space:]]*Scale:[[:space:]]*\([0-9.]*\).*/\1/p')
rofi_dpi=$(awk -v s="${rofi_scale:-1}" 'BEGIN{printf "%d", 96*s + 0.5}')
# -x11 (undocumented in rofi 2.1, shown by `rofi -x11 -help`) picks XWayland
# without unsetting WAYLAND_DISPLAY. The old `env -u WAYLAND_DISPLAY` leaked
# into every app rofi launched, so Wayland-only apps died on start (Electron
# with NIXOS_OZONE_WL=1, e.g. Bitwarden: "Failed to connect to Wayland
# display"); drun has no launch template to hand it back.
menuid="rofi -x11 -normal-window -dpi $rofi_dpi"

if grep -q "ID=nixos" /etc/os-release 2>/dev/null; then
    menuconfig=""
else
    menuconfig="-config $conf/rofi"
fi

menu="$menuid $menuconfig -show"
appmenu="$menu drun $rofi_icons"
emojimenu="$menu emoji $rofi_noicons"
commandmenu="$menu run $rofi_noicons"
switchmenu="$menu window $rofi_icons"
youtube="yt-x -s -l rofi --rofi-theme-main $menuconfig"

# Utilities & System Scripts
# No switcher.

gpu="$shell $scripts/monitor/gpu.sh"
temp="$shell $scripts/monitor/temp.sh"
reload="$shell $scripts/reloadus.sh"
brightness="$shell $scripts/brightness.sh"
gamemode="$shell $scripts/gamemode.sh"
eyedropper="ie-r"
actionmenu="wlogout -nl $conf/wlogout/layout -C $conf/wlogout/wlogout.css"
task_manager="$terminal btop"

# Clipboard
clipman="bash $scripts/clipboard-images.sh"
cliptext="wl-paste --type text --watch cliphist store"
clipmage="wl-paste --type image --watch cliphist store"
clipsave="wl-clip-persist --clipboard regular"

# Screenshots, Recording, & OCR
record="$shell $scripts/record.sh"
ocr="$shell $scripts/ocr-select.sh"
ocr_simple='grim -g "$(slurp -b 000000CC -s FFFFFF00 -c 00FF00 -w 1)" - | tesseract stdin stdout | wl-copy'

# Daemons & Background Services
permissions="polkit-gnome-authentication-agent-1"
hyprpermissions="hyprpolkitagent"
network="nm-applet"
bluetooth="blueman-applet"
bar_waybar="waybar -c $conf/waybar/config-niri.jsonc -s $conf/waybar/style.css" # Pointed to your niri config
noctalia="noctalia"
qbar="qs"
notify="swaync -c $conf/swaync/swaync.json -s $conf/swaync/swaync-style-niri.css"
lock="hyprlock -q -c $conf/hypr/hyprlock-glass.conf"

# Appearance
wallpaperengine="waypaper"
wallpaper="$wallpaperengine --restore"
idlewallpaper="mpvpaper-stop"
borders="$shell $scripts/colors/borderline.sh"

# General Applications
explorer="thunar"
explorercli="$terminal yazi"
editor="$terminal nvim"
player="mpv --keep-open --player-operation-mode=pseudo-gui --force-window --volume-max=200"
blueman="blueman-manager"
netman="nm-connection-editor"
vmanager="virt-manager"

# Electron / Web App Wrappers
browser="$shell $scripts/launchers/electron.sh browser"
discord="$shell $scripts/launchers/electron.sh discord"
notes="$shell $scripts/launchers/electron.sh notes"
coder="$shell $scripts/launchers/electron.sh coder"
musicplayer="$shell $scripts/launchers/electron.sh spotify"
telegram="$shell $scripts/launchers/telegram.sh"

set +a

# Execute whatever argument is passed to this script.
eval "$@"
