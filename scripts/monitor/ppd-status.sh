#!/bin/sh
# SwayNC power-saver toggle state. Switch command (no pkexec: polkit lets the
# active session change profiles):
# sh -c '[ "$SWAYNC_TOGGLE_STATE" = true ] && powerprofilesctl set power-saver || powerprofilesctl set balanced'
[ "$(powerprofilesctl get)" = power-saver ] && echo true || echo false
