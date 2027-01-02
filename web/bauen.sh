#!/bin/bash
# Baut die Browserfassung nach web/seite:  bash web/bauen.sh [Probe]     Probe nimmt die Pruefszenen mit nach web/zwischen/probe
# Braucht Godots Export-Vorlagen web_nothreads_*.zip in web/vorlagen (offizielles Paket 4.8-stable).
cd "$(dirname "$0")/.." || exit 1; A=${1:-Web}; W=web/seite; [[ $A == Probe ]] && W=web/zwischen/probe; G=${GODOT:-/c/Godot/Godot_v4.8-stable_win64_console.exe}; Z=web/zwischen/export$A; mkdir -p $W $Z; rm -rf "${W:?}"/* "${Z:?}"/*
[[ web/zwischen/daten.bin -nt web/packen.py && -z $(find modelle -newer web/zwischen/daten.bin -name '*.bin') ]] || python web/packen.py > /dev/null || exit 1
$G --headless --audio-driver Dummy --path . --export-release $A $Z/index.html 2>&1 | grep -E "ERROR|rror:"; [[ -f $Z/index.pck ]] || exit 1
cp $Z/index.js $Z/index.audio*.js $W/; cp $Z/index*.png $W/ 2>/dev/null; cp web/quelle/{start.js,entpacken.js,ps5.js,mit.js,sprache.js,licenses.txt} schrift/*.woff2 docs/title.jpg web/zwischen/daten.bin web/quelle/shader.bin $W/
python -X utf8 web/stimmen.py $W/sprache || exit 1      # Stimmen in Buendeln, der Browser holt eines erst, wenn jemand daraus spricht
gzip -9 -n -c $Z/index.wasm > $W/index.wasm.gz.bin & gzip -9 -n -c $Z/index.pck | split -b 15M -a 1 --additional-suffix=.bin - $W/index.pck_; wait
g() { stat -c %s $W/$1; }; g_() { stat -c %s $1; }; sed -e "s|@ADRESSE@|${ADRESSE:-https://sumi-b2h.pages.dev}|" -e "s|<script src=\"start.js\">|<script>window.PAKETE = {wasm: $(g index.wasm.gz.bin), $(cd $W; for x in index.pck_*.bin; do n=${x#index.}; echo -n "${n%.bin}: $(g_ $x), "; done) daten: $(g daten.bin), shader: $(g shader.bin)};</script>\n&|" $Z/index.html > $W/index.html
[[ -z $(find shader -newer web/quelle/shader.bin -name '*.gdshader*' ! -name '*.uid') ]] || echo "Hinweis: Shader sind neuer als shader.bin, nach groesseren Aenderungen node web/shader.mjs laufen lassen"
ls -la $W | awk '{print $5, $9}'; du -sh $W
