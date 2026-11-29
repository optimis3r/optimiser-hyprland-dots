#!/usr/bin/env bash

# Variables
msg='** note ** 👀 Click or Return to choose || Ctrl V to Paste'

# Check if rofi is already running
if pidof rofi > /dev/null; then
  pkill rofi
fi

cat "$VESPER_ROOT/desktop/emoji.txt" | \
rofi -i -dmenu -mesg "$msg" | \
awk '{print $1}' | \
head -n 1 | \
tr -d '\n' | \
wl-copy

exit

