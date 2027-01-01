#!/bin/bash
# Vergleicht Gaben im selben Dauerkampf, 14 gleichzeitig:  bash tests/mess.sh "1 2 3" - wucht:2 l_nadel:2 ...
cd "$(dirname "$0")/.."; S=$1; shift
for s in $S; do for g in "$@"; do echo "$s $g"; done; done | xargs -P 14 -L 1 bash -c 'timeout 60 C:/Godot/Godot_v4.8-stable_win64_console.exe --headless --audio-driver Dummy --fixed-fps 60 --path . -- pruefung szene=mess bilder=99999 saat=$0 mit=$1 waffe=${WAFFE:-katana} 2>&1 | grep -aE "^MESS|^SCRIPT ERROR" -A4 | tee >(grep -a "SCRIPT ERROR" -A4 | sed "s/^/$1 /" >&2) | grep "^MESS"' | awk '{k[$2]+=$3; h[$2]+=$4; c[$2]++} END {for (x in k) printf "%-14s faellt %5.1f  getroffen %4.1f  (%d)\n", x, k[x]/c[x], h[x]/c[x], c[x]}' | sort -k3 -n
