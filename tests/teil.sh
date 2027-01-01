#!/bin/bash
# Ein Teil der Eingabepruefung, nur was schiefgeht:  bash tests/teil.sh platz      Nach einem Skriptfehler ist sofort Schluss, sonst wartet er bis zum Zeitlimit
cd "$(dirname "$0")/.."; T=$(mktemp); timeout ${S:-80} C:/Godot/Godot_v4.8-stable_win64_console.exe --headless --audio-driver Dummy --fixed-fps 60 --path . -- pruefung szene=eingabe teil=$1 bilder=40000 > $T 2>&1 & P=$!
while kill -0 $P 2>/dev/null; do sleep .5; if grep -aq "SCRIPT ERROR" $T; then sleep 1; kill $P; fi; done 2>/dev/null
grep -aE "^  |ERROR|ERGEBNIS|at:" $T | grep -vE "^  ok|leaked|still in use|cleanup|clear \(" | uniq -c | head -50
