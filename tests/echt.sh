#!/bin/bash
# Testteile in der fertigen Windows-Fassung (ohne Typpruefung, wie beim Spieler): bash tests/echt.sh hiebe tinte ...   Ein Absturz zeigt sich als Code 139 oder 5
# BAU=0 nimmt das letzte Paket noch einmal
cd "$(dirname "$0")/.."; E=web/zwischen/probe_exe; mkdir -p $E/app; cp -u web/vorlagen/windows_release_x86_64.exe $E/probe.exe
[ "$BAU" = 0 ] || C:/Godot/Godot_v4.8-stable_win64_console.exe --headless --audio-driver Dummy --path . --export-pack ProbeWin $E/probe.pck 2>&1 | grep -iE "error" | head -3
for x in "$@"; do mkdir -p $E/app/$x; echo $x; done | xargs -P ${P:-10} -I{} bash -c 'APPDATA="$(pwd -W)/web/zwischen/probe_exe/app/{}" timeout ${S:-90} web/zwischen/probe_exe/probe.exe --headless --audio-driver Dummy --fixed-fps 60 -- pruefung szene=eingabe teil={} bilder=40000 > web/zwischen/probe_exe/{}.txt 2>&1; c=$?; echo "{}: Code $c  $(grep -ao "Eingabe [0-9/]*" web/zwischen/probe_exe/{}.txt | tail -1)"; true' 2>/dev/null
