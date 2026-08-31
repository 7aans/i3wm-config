#!/bin/bash

DIR="/home/ans/Pictures/Screenshot"
mkdir -p "$DIR"

FILE="$DIR/Screenshot-$(date '+%Y-%m-%d_%H-%M-%S').png"

gnome-screenshot -f "$FILE"

xclip -selection clipboard -t image/png -i < "$FILE"
