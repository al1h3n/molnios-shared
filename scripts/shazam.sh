#!/usr/bin/env bash
# shazam - recognise the song that is playing (5 s of the speakers' output).
# Needs songrec, jq and PipeWire's pw-record. -d prints debug notifications.
debug_notify(){
    [[ "$DEBUG" == "1" ]] || return 0
    notify-send -h int:transient:1 "󰎆 Shazam Debug" "$1"
    echo "$1"
}
notify(){
    notify-send -h int:transient:1 " Shazam" "$1"
}

exists(){
    command -v "$1" &>/dev/null
}

DEBUG=0
while getopts "d" opt; do
    case $opt in
        d) DEBUG=1 ;;
        *) ;;
    esac
done

for dep in notify-send songrec jq pw-record; do
    exists "$dep" || { notify-send -u critical " Dependency error" "$dep isn't installed"; exit 1; }
done
notify "Listening for 5 seconds.."

tmpf=$(mktemp --suffix=.wav "${XDG_RUNTIME_DIR:-/tmp}/shazam_XXXXXX")
trap 'rm -f "$tmpf"' EXIT

# stream.capture.sink: record the default output's monitor (what you hear),
# not the microphone. Replaces `parec --device=$(pactl get-default-sink).monitor`.
debug_notify "Recording the default sink's monitor"
timeout 5 pw-record -P '{ stream.capture.sink = true }' "$tmpf"

result=$(songrec audio-file-to-recognized-song "$tmpf" 2>/dev/null |
    jq -r '.track // {} | if .title then "\(.title) — \(.subtitle // "")" else empty end' 2>/dev/null)

notify "${result:-"Song wasn't recognized"}"
echo "${result:-"Song wasn't recognized"}"
