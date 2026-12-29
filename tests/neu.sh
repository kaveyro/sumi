#!/bin/bash
# Bilder einzelner Schlaege der neuen Gegner:  bash tests/neu.sh name typ ab was "10 35 52" [argumente]
cd "$(dirname "$0")/.."; k=0; b=; for w in ${4//,/ }; do for x in $5; do b+="$((60+150*k+x)),"; done; k=$((k+1)); done
bash tests/bild.sh 40 szene=neu name=$1 typ=$2 ab=$3 was=$4 bilder=${b%,} "${@:6}" | grep -vE "Controller|langsam|leaked|cleanup|resources still|at: clear"
