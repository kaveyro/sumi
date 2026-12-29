#!/bin/bash
# Uebersetzungsfehler aller Skripte mit Zeilennummern
cd "$(dirname "$0")/.."; for f in scripts/*.gd werkzeug/*.gd tests/pruefung.gd; do C:/Godot/Godot_v4.8-stable_win64_console.exe --headless --audio-driver Dummy --path . --check-only -s "$f" 2>&1 | grep -A1 "Parse Error" | grep -v "^--" & done; wait
