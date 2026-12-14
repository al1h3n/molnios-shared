#!/usr/bin/env bash
# MolniOS Main Menu Launcher
# Quick launcher script for the main menu

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MENU_SCRIPT="$SCRIPT_DIR/molnios-menu.sh"
PRESET_FILE="$SCRIPT_DIR/custom/main-menu-preset.sh"

# Default backend (auto-detect)
BACKEND="auto"
DEBUG=0
INPUT_BACKEND=""
ROFI_CONFIG=""

# Parse arguments
while [[ $# -gt 0 ]]; do
    case "$1" in
        -r|--rofi)   BACKEND="rofi"; shift ;;
        -y|--yad)    BACKEND="yad"; shift ;;
        -w|--walker) BACKEND="walker"; shift ;;
        -Y|--yofi)   BACKEND="yofi"; shift ;;
        -t|--tui)    BACKEND="tui"; shift ;;
        -c|--rofi-config)    ROFI_CONFIG="$2"; shift 2 ;;
        -d|--debug)          DEBUG=1; shift ;;
        -i|--input-backend)  INPUT_BACKEND="$2"; shift 2 ;;
        -h|--help)
            cat << EOF
MolniOS Main Menu Launcher
Usage: $0 [OPTIONS]
OPTIONS:
    -r, --rofi              Force rofi backend
    -y, --yad               Force yad backend
    -w, --walker            Force walker backend (walker --dmenu)
    -Y, --yofi              Force yofi backend (yofi dialog)
    -t, --tui               Force terminal UI backend (gum, falling back to fzf)
    -c, --rofi-config FILE  Custom rofi config file path
    -d, --debug             Enable debug mode
    -i, --input-backend NAME  Value-entry backend (rofi, yad, walker, tui, terminal, auto)
    -h, --help              Show this help
EXAMPLES:
$0                      # Auto-detect backend
$0 --rofi               # Use rofi
$0 --walker             # Use walker
$0 --yad -d             # Use yad with debug
$0 --tui                # Use terminal UI (gum/fzf), in this terminal
$0 -c ~/.config/rofi/custom.rasi  # Use custom rofi config
EOF
            exit 0
            ;;
        *)
            echo "Unknown option: $1"
            exit 1
            ;;
    esac
done

# An array, not a string for `bash -c`: paths with spaces survive, and there
# is no extra shell in between.
args=(--preset "$PRESET_FILE" --backend "$BACKEND")
[[ $DEBUG -eq 1 ]] && args+=(--debug)
[[ -n "$INPUT_BACKEND" ]] && args+=(--input-backend "$INPUT_BACKEND")
[[ -n "$ROFI_CONFIG" ]] && args+=(--rofi-config "$ROFI_CONFIG")

exec bash "$MENU_SCRIPT" "${args[@]}"
