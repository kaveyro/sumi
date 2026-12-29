#!/bin/bash
# Ein kopfloser Lauf:  bash tests/schnell.sh szene=durchlauf saat=3 parade=.6 bilder=40000
cd "$(dirname "$0")/.."; timeout 55 C:/Godot/Godot_v4.8-stable_win64_console.exe --headless --audio-driver Dummy --fixed-fps 60 --path . -- pruefung "$@" 2>&1 | grep -aE "^  Raum|^  FEHLT|ERGEBNIS|Stand|Erl|passiv|ERROR" -A${NACH:-0} | grep -vE "resources still|clear \(core|^--" | uniq -c | head -${Z:-30}
