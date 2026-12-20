#!/usr/bin/env bash
# Borderline - Used to get 2 main colors of theme for Hyprland/Niri dynamically.
# Part of MolniOS project.
# ==============================================================================

# Clear previous cached wallpapers.
TMPFRAME=$(mktemp /tmp/borderline_XXXXXX.png)
trap 'rm -f "$TMPFRAME"' EXIT

if [ -f /etc/profiles/per-user/"$(whoami)"/etc/profile.d/hm-session-vars.sh ]; then
    . /etc/profiles/per-user/"$(whoami)"/etc/profile.d/hm-session-vars.sh
fi
[ -f ~/.nix-profile/etc/profile.d/nix.sh ] && . ~/.nix-profile/etc/profile.d/nix.sh
export PATH="/run/current-system/sw/bin:$HOME/.nix-profile/bin:$PATH"
export XDG_RUNTIME_DIR="/run/user/$(id -u)"

# Functions.
notify(){
    notify-send -h int:transient:1 "$@"
}

nerr(){
    notify-send -u critical "$@"
}

# Arguments handling.
while getopts "r:c" opt;do
  case $opt in
  	r)
      reload
      ;;
    c)
      change "$@"
      ;;
    \?)
      echo "Invalid option: -$OPTARG">&2
      exit 1
      ;;
  esac
done

# 0. Dependencies (compositor CLIs: only for the ones running, see 1).
need(){
    for cmd in "$@";do
        command -v "$cmd" &>/dev/null || { nerr Borderline "Missing dependency: $cmd"; exit 1; }
    done
}
need grep cut xargs file magick ffmpeg

# 1. Detect running compositors: Hyprland, niri, or both.
HYPRLAND_RUNNING=false
NIRI_RUNNING=false

if [ -n "$HYPRLAND_INSTANCE_SIGNATURE" ]; then
    need hyprctl
    hyprctl version &>/dev/null && HYPRLAND_RUNNING=true
fi

# niri sets NIRI_SOCKET for its children; msg fails without a live socket.
if [ -n "$NIRI_SOCKET" ] || [ "$XDG_CURRENT_DESKTOP" = niri ]; then
    need niri
    niri msg version &>/dev/null && NIRI_RUNNING=true
fi

if ! $HYPRLAND_RUNNING && ! $NIRI_RUNNING; then
    nerr Borderline "No supported compositor found (Hyprland or Niri)."
    exit 1
fi

# 2. Get current wallpaper path.
WAYPAPER_CONFIG=~/.config/waypaper/config.ini
NOCTALIA_STATE=~/.local/state/noctalia/settings.toml

if [ -n "$1" ];then
    WALLPAPER=$1
elif [ -f "$WAYPAPER_CONFIG" ];then
    WALLPAPER=$(grep "^wallpaper = " "$WAYPAPER_CONFIG" | cut -d= -f2- | xargs)
fi

# [wallpaper.last] path = "..." - quoted, so strip the quotes.
if [ -z "$WALLPAPER" ] && [ -f "$NOCTALIA_STATE" ];then
    WALLPAPER=$(sed -n '/^\[wallpaper.last\]/,/^\[/{s/^path *= *"\(.*\)"/\1/p}' "$NOCTALIA_STATE")
fi

if [ -z "$WALLPAPER" ];then
    nerr Borderline "No wallpaper path found (waypaper, noctalia, or argument)."
    exit 1
fi

# Expand leading ~ that either config may have stored literally.
case "$WALLPAPER" in "~"/*) WALLPAPER="$HOME${WALLPAPER#\~}";; esac

if [ ! -f "$WALLPAPER" ];then
    nerr Borderline "Wallpaper file does not exist: $WALLPAPER"
    exit 1
fi

# 3. Extract colors.
# If it's video (mpvpaper), extract first frame.
# If it's image, use it directly.
IS_VIDEO=$(file --mime-type -b "$WALLPAPER" | grep video)

if [ -n "$IS_VIDEO" ];then
    # Extract frame from video
    # -vframes 1: get 1 frame
    # -f image2pipe: pipe output to magick
    TMPFRAME=$(mktemp /tmp/borderline_XXXXXX.png)
    ffmpeg -i "$WALLPAPER" -y -vframes 1 -v quiet "$TMPFRAME"
    MAGICK_SOURCE="$TMPFRAME"
else
    # Standard image
    MAGICK_SOURCE="$WALLPAPER"
fi

# 4. Get dominant colors using ImageMagick.
# -resize -> Speed up processing.
# -colors 2 -> Quantize to 2 dominant colors.
hex_colors=$(magick "$MAGICK_SOURCE" -resize 160x90! +dither -colors 2 -unique-colors txt:- 2>/dev/null | \
    grep -oE '#[0-9A-Fa-f]{6}' | head -n 2)

# Read into variables.
color1=$(echo "$hex_colors" | sed -n '1p')
color2=$(echo "$hex_colors" | sed -n '2p')

# Fallback if image is monochrome (only 1 color found).
if [ -z "$color2" ]; then
    color2=$color1
fi

# 5. Apply borders per compositor.

# 5.1. Hyprland.
if $HYPRLAND_RUNNING;then
    c1="rgba(${color1:1}FF)"
    c2="rgba(${color2:1}FF)"
    echo "$c1 and $c2"
    hyprctl eval "hl.config({ general = { col = { active_border = { colors = { '$c1', '$c2' }, angle = 45 } } } })"
fi

# 5.2. Niri.
# Strategy: sed-replace active-color / inactive-color lines inside
# focus-ring block in niri config, then reload config.
# Expects lines of form (with any leading whitespace):
#   active-color   "#RRGGBB"
#   inactive-color "#RRGGBB"
# Lines must exist in the config already; borderline will not insert them.
# Niri doesn't support dynamic border animations.
if $NIRI_RUNNING; then
    # The file niri loads: $NIRI_CONFIG, else config.kdl (older copies: niri.kdl).
    _niri_dir="${XDG_CONFIG_HOME:-$HOME/.config}/niri"
    [ -f "$_niri_dir/config.kdl" ] && _niri_default="$_niri_dir/config.kdl" || _niri_default="$_niri_dir/niri.kdl"
    NIRI_CONFIG="${NIRI_CONFIG:-$_niri_default}"
    NIRI_CONFIG_DIR=$(dirname "$NIRI_CONFIG")
    NIRI_FOCUS_RING_CONFIG=""
    for candidate in "$NIRI_CONFIG" "$NIRI_CONFIG_DIR"/modules/*.kdl;do
        [[ -f "$candidate" ]] || continue
        grep -qE "^[[:space:]]*focus-ring[[:space:]]*\\{" "$candidate" && {
            NIRI_FOCUS_RING_CONFIG="$candidate"
            break
        }
    done

    if [ -z "$NIRI_FOCUS_RING_CONFIG" ]; then
        nerr Borderline "Niri focus-ring config not found under: $NIRI_CONFIG_DIR"
    else
        niri_c1="${color1}FF"
        niri_c2="${color2}FF"
        sed -i \
            -E "s|^(\s*active-color\s+)\"#[0-9A-Fa-f]{6,8}\"|\1\"${niri_c1}\"|" \
            "$NIRI_FOCUS_RING_CONFIG"

        sed -i \
            -E "s|^(\s*inactive-color\s+)\"#[0-9A-Fa-f]{6,8}\"|\1\"${niri_c2}\"|" \
            "$NIRI_FOCUS_RING_CONFIG"
        niri validate -c "$NIRI_CONFIG" &>/dev/null || \
            nerr Borderline "Niri rejected the updated focus-ring config"
    fi
fi


# 5. Update Kitty terminal elements.
KITTY_TEMP="/tmp/kitty_borderline_theme.conf"
cat <<EOF > "$KITTY_TEMP"
cursor=$color1
cursor_text_color=$color2
active_border_color=$color1
inactive_border_color=$color2
bell_border_color=$color1
active_tab_foreground=$color2
active_tab_background=$color1
inactive_tab_foreground=$color1
inactive_tab_background=$color2
url_color=$color1
selection_foreground=$color2
selection_background=$color1
EOF

# Enable nullglob to safely handle missing sockets
shopt -s nullglob
sockets=("$XDG_RUNTIME_DIR"/kitty-borderline-*)


# If no sockets found, we are done (already updated)
if [ ${#sockets[@]} -eq 0 ]; then
    _compositors=""
    $HYPRLAND_RUNNING && _compositors="Hyprland"
    $NIRI_RUNNING && _compositors="${_compositors:+$_compositors + }Niri"
    notify "Borderline" "Theme applied via ${_compositors} (no Kitty open)\n$color1 / $color2"
    exit 0
fi

# Apply to all found Kitty instances
need kitty
for socket in "${sockets[@]}"; do
    if [ -S "$socket" ]; then
        # Point set-colors to temp file. No leading @: these are real
        # filesystem sockets (see kitty.conf's listen_on), not abstract ones.
        kitty @ --to "unix:$socket" set-colors -a "$KITTY_TEMP" &>/dev/null
    fi
done


_compositors=""
$HYPRLAND_RUNNING && _compositors="Hyprland"
$NIRI_RUNNING && _compositors="${_compositors:+$_compositors + }Niri"
notify "Borderline" "Theme applied via ${_compositors}\n$color1 / $color2"
