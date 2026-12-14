#!/bin/sh
# SwayNC Bluetooth toggle state: is the adapter powered on?
# Switch command: bluetoothctl power on|off
bluetoothctl show 2>/dev/null | grep -q 'Powered: yes' && echo true || echo false
