#!/bin/bash
# Massentest auf 4 Kernen: run.sh <Geräte je Kern> [Start]
cd "$(dirname "$0")"; g++ -std=c++17 -O2 -Istub -include algorithm massentest_e1.cpp -o /tmp/mt || exit 1
for i in 0 1 2 3; do timeout 280 /tmp/mt $((${2:-0}+i*$1)) $1 > /tmp/mt$i.txt & done; wait
grep -h "Geraet\|Bild" /tmp/mt?.txt | sort -k3 | awk '!x[$3$4$5]++' | head -20; grep -h "SUMME" /tmp/mt?.txt; grep -h FEHLER /tmp/mt?.txt | sort -k4 
