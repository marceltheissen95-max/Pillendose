#!/bin/bash
# Massentest auf 4 Kernen: run.sh <Geräte je Kern> [Start]
cd "$(dirname "$0")"; g++ -std=c++17 -O2 -Istub test_e2.cpp -o /tmp/mt2 || exit 1
for i in 0 1 2 3; do timeout 280 /tmp/mt2 $((${2:-0}+i*$1)) $1 > /tmp/mt2$i.txt & done; wait
grep -h -A1 "Geraet .*:" /tmp/mt2?.txt | head -${LINES_MAX:-12}; grep -h "ZAHL\|FEHLER" /tmp/mt2?.txt | awk '{k=$1; n=$2; $1=$2=""; s[k $0]+=n} END {for (i in s) print s[i], i}' | sort -k2; grep -h "GENAU\|ZU LANG" /tmp/mt2?.txt | sort -u
