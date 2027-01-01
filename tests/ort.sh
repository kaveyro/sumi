#!/bin/bash
# Mehrere Aufnahmen gleichzeitig, je Zeile eine:  bash tests/ort.sh <<< "name=a szene=ort art=32 bilder=110"
cd "$(dirname "$0")/.."; while read -r z; do [ -n "$z" ] && (bash tests/bild.sh ${S:-20} $z 2>&1 | grep -E "ERGEBNIS|SCRIPT|ERROR|at:" | grep -vE "leaked|cleanup|resources|clear|servers" | sort | uniq -c | head -12) & done; wait
