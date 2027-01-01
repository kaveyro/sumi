#!/bin/bash
# Mehrere Bilder auf ein Blatt:  bash tests/blatt.sh 2 ziel a b c d   (Spalten, Name, Bilder ohne .png)
cd "$(dirname "$0")/../bilder"; s=$1; z=$2; shift 2; i=(); for b in "$@"; do i+=(-i "$b.png"); done; n=$#; f=; for ((k=0;k<n;k++)); do f+="[$k:v]scale=$((1900/s)):-1[a$k];"; l+="[a$k]"; p+="$( ((k)) && echo '|')$(((k%s)*(1900/s)))_$(((k/s)*(1900/s*9/16)))"; done
if ((n>1)); then ffmpeg -v error -y "${i[@]}" -filter_complex "$f${l}xstack=inputs=$n:layout=$p" $z.jpg; else ffmpeg -v error -y "${i[@]}" $z.jpg; fi
