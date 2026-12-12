#!/bin/bash
# usage: gen.sh [names...]  (ohne Argumente alle)
cd /tmp/ips
declare -A P=( [sockel]="sockel();" [trog]="trog();" [carousel]="carousel4();" [carousel_r]="rotate(-SECT/2) carousel4();" [lid]="lid4();" [tray]="tray_inplace();"
 [napf]="napf();" [napf_r]="rotate(-SECT/2) napf();" [box]="box();" [cover]="boxcover();"
 [wheel]="translate([0,0,Z0]) mirror([1,0,0]) translate([0,0,WH_Z]) wheel_r();" [plunger]="translate([0,0,Z0]) mirror([1,0,0]) plunger_r(0);"
 [slider]="translate([0,0,Z0]) mirror([1,0,0]) slider_r();" [slider_p]="translate([0,0,Z0]) mirror([1,0,0]) translate([0,STROKE,0]) slider_r();"
 [cap]="cap4();" [plunger_o]="translate([0,0,Z0]) mirror([1,0,0]) plunger_r(5.8);" [slider_p]="translate([0,0,Z0]) mirror([1,0,0]) translate([0,STROKE,0]) slider_r();" [spring]="key_spring(0);" [spring_p]="key_spring(STROKE);" [wheel_p]="translate([0,0,Z0]) mirror([1,0,0]) translate([0,0,WH_Z]) rotate(SECT/2) wheel_r();" )
L="$@"; [ -z "$L" ] && L="${!P[@]}"
for n in $L; do
 (echo 'include </home/user/Pillendose/cad/pillendose-m4s.scad>'; echo 'M4PART="none";'; echo "${P[$n]}") > $n.scad
 openscad -o $n.stl $n.scad > $n.log 2>&1 &
done; wait
