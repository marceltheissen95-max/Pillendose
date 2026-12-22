#!/bin/bash
# Einbaulage aller Teile nach /tmp/e1
cd "${E1TMP:-/tmp/e1}"
CAD=$(cd "${E1CAD:-/home/user/Pillendose/cad}" && pwd)
declare -A P=( [sockel]="sockel_e();" [trog]="trog();" [carousel]="carousel4();" [carousel_r]="rotate(-SECT/2) carousel4();" [lid]="lid4();" [tray]="tray_inplace();"
 [napf]="napf_e();" [napf_r]="rotate(-SECT/2) napf_e();" [turm]="turm();" [ritzel]="ritzel();" [box]="box_e();" [cover]="boxcover_e();"
 [motor]="motor();" [treiber]="treiber();" [rp]="rp_e();" [plug]="usb_plug();" [cable]="cable();" )
L="$@"; [ -z "$L" ] && L="${!P[@]}"
printf '%s\n' $L | xargs -P 4 -I{} bash -c 'true'
for n in $L; do printf 'include <%s/pillendose-e1.scad>\nE1PART="none";\n%s\n' "$CAD" "${P[$n]}" > $n.scad; done
printf '%s\n' $L | xargs -P 4 -I{} sh -c 'openscad -o {}.stl {}.scad > {}.log 2>&1'
grep -il "warning\|error" *.log
