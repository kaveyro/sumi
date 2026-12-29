#!/bin/bash
# Baut Sumi.exe (ohne Installation, alles in einer Datei) und packt sie: bash web/windows.sh -> web/zwischen/Sumi-windows.zip
# Braucht windows_release_x86_64.exe aus Godots Export-Vorlagen in web/vorlagen (offizielles Paket 4.8-stable).
cd "$(dirname "$0")/.." || exit 1; Z=web/zwischen/windows; mkdir -p $Z; rm -f "${Z:?}"/* web/zwischen/Sumi-windows.zip
${GODOT:-/c/Godot/Godot_v4.8-stable_win64_console.exe} --headless --audio-driver Dummy --path . --export-release Windows $Z/Sumi.exe 2>&1 | grep -iE "error|warn"; [[ -f $Z/Sumi.exe ]] || exit 1
cp web/quelle/licenses.txt $Z/; (cd $Z && 7z a -tzip -mx=5 ../Sumi-windows.zip . > /dev/null 2>&1) || powershell -NoProfile -Command "Compress-Archive -Path '$Z/*' -DestinationPath web/zwischen/Sumi-windows.zip"; ls -la $Z web/zwischen/Sumi-windows.zip
