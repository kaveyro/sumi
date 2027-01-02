#!/bin/bash
# Uebersetzungsfehler aller Skripte mit Zeilennummern, Folgefehler anderer Dateien zuletzt und nur, wenn es keine echten gibt
cd "$(dirname "$0")/.."
# Hoechstens zwoelf gleichzeitig: jedes braucht rund 0,4 GB, und nebenher laeuft oft ein grosses Spiel
A=$(ls scripts/*.gd werkzeug/*.gd tests/pruefung.gd | xargs -P 12 -I{} bash -c 'C:/Godot/Godot_v4.8-stable_win64_console.exe --headless --audio-driver Dummy --path . --check-only -s "{}" 2>&1 | grep -A1 "Parse Error" | grep -v "^--" | paste - -')
python tests/fallen.py | grep -v "^0 Stellen"
F="Could not parse global|Could not resolve|have a set type|resolve external|Could not find type|because of a parser"; E=$(echo "$A" | grep -vE "$F" | sort -u); echo "${E:-$(echo "$A" | sort -u | head -5)}" | sed 's/SCRIPT ERROR: Parse Error: //; s/at: GDScript::reload//' | grep .
