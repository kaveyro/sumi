#!/bin/bash
# Kontaktbogen: bash tests/bogen.sh SPALTEN BREITE "crop=..." bild1 bild2 ...   -> bilder/k_blatt.png
cd "$(dirname "$0")/../bilder"; rm -f k_blatt.png; N=$1; B=$2; C=$3; shift 3; c=(); f=""; k=0; for x in "$@"; do c+=(-i "$x"); f="$f[$k]${C:-null},scale=$B:-2,setsar=1[a$k];"; k=$((k+1)); done
[ $k -lt 2 ] && { [ $k = 1 ] && ffmpeg -y -v error "${c[@]}" -vf "${C:-null},scale=$B:-2" k_blatt.png; echo "$k Bilder"; exit; }
l=""; for ((i=0;i<k;i++)); do s=$((i%N)); z=$((i/N)); x=0; for ((j=0;j<s;j++)); do x="$x+w0"; done; y=0; for ((j=0;j<z;j++)); do y="$y+h0"; done; l="$l|$x"_"$y"; done
ffmpeg -y -v error "${c[@]}" -filter_complex "$f$(for ((i=0;i<k;i++)); do printf '[a%d]' $i; done)xstack=inputs=$k:layout=${l:1}:fill=black" k_blatt.png; echo "$k Bilder"
