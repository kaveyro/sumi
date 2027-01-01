#!/bin/bash
# Mehrere Laeufe ohne Bild gleichzeitig, je Zeile einer:  bash tests/kopf.sh <<< "ab=14 saat=1 parade=.8"
cd "$(dirname "$0")/.."; G=C:/Godot/Godot_v4.8-stable_win64_console.exe; while read -r z; do [ -n "$z" ] && (r=$(timeout ${S:-50} "$G" --headless --audio-driver Dummy --fixed-fps 60 --path . -- pruefung szene=durchlauf bilder=${B:-30000} $z 2>&1 | grep -aE "Raum|ERGEBNIS|Stand|Erlitten|SCRIPT ERROR|^ERROR|^ +(at:|\[0)" | grep -vE "resources|clear \(|cleanup|leaked" | uniq -c | tail -${Z:-14}); echo "== $z"; echo "$r") & done; wait
