#!/bin/sh
# MM    MM              dd           bb                         lll  1  hh      333333
# MMM  MMM   aa aa      dd   eee     bb      yy   yy      aa aa lll 111 hh         3333 nn nnn
# MM MM MM  aa aaa  dddddd ee   e    bbbbbb  yy   yy     aa aaa lll  11 hhhhhh    3333  nnn  nn
# MM    MM aa  aaa dd   dd eeeee     bb   bb  yyyyyy    aa  aaa lll  11 hh   hh     333 nn   nn
# MM    MM  aaa aa  dddddd  eeeee    bbbbbb       yy     aaa aa lll 111 hh   hh 333333  nn   nn
#                                             yyyyy
# Support - al1h3n(tg,ds) | Donate me - ko-fi.com/al1h3n
# beeper - create a notification.
# Part of the MolniOS project.
# ==============================================================================

# Optional: verbose mode.
# echo "[$(date)] Script triggered" >> /tmp/beeper.log

# Check if notification should be disabled.
case "$SWAYNC_APP_NAME" in blueman*) exit 0 ;; esac

# 1. Definitions. If custom file is provided, it'll be the dominant sound.
DEFAULT_SOUND=$MOLNIOS_DIR/sfx/notifications/breeze.mp3
if [ -f "$1" ];then
    FILE=$1
else
    FILE=$DEFAULT_SOUND
fi

# 2. pw-play (PipeWire, starts in milliseconds) first, mpv or paplay otherwise.
if command -v pw-play > /dev/null 2>&1; then
    pw-play --volume=0.5 "$FILE"
elif command -v mpv > /dev/null 2>&1; then
    mpv --no-terminal --volume=50 "$FILE"
else
    paplay "$FILE" --volume=32768
fi
