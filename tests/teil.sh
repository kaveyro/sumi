#!/bin/bash
# Ein Teil der Eingabepruefung, nur was schiefgeht:  bash tests/teil.sh platz
cd "$(dirname "$0")/.."; timeout 80 C:/Godot/Godot_v4.8-stable_win64_console.exe --headless --audio-driver Dummy --fixed-fps 60 --path . -- pruefung szene=eingabe teil=$1 bilder=40000 2>&1 | grep -aE "^  |ERROR|ERGEBNIS|at:" | grep -vE "^  ok|leaked|still in use|cleanup|clear \(" | uniq -c | head -50
