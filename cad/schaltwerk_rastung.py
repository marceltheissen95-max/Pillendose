# Rastung: Rastkranz + Rastbolzen mit Feder, Zentrierung bei Reibung und Tastenkraft (pip install shapely)
# Rastung: Rastkranz (Dreieckwelle) + Rastbolzen mit Feder. Quasi-statisch mit Reibung.
import math
from shapely.geometry import Polygon, Point
from shapely import affinity
N=29; S=360/N; RV=48.0; RP=53.6; DA=14*S
def P(r,a): return (r*math.cos(math.radians(a)), r*math.sin(math.radians(a)))
ring=Polygon([P(RV if i==0 else RP, (k+0.5*i)*S) for k in range(N) for i in range(2)])
def nose(off, tipr=0.6, half=45):
    # Keilnase entlang Radialrichtung bei DA, Spitze bei Radius RV+off (abgerundet)
    t=math.tan(math.radians(half)); L=6
    pts=[(0,0),(L, L*t),(L,-L*t)]
    poly=Polygon(pts).buffer(tipr, 16)
    poly=affinity.translate(poly, RV+off+tipr*math.sqrt(2), 0)   # Spitze ungefähr bei RV+off
    return affinity.rotate(poly, DA, origin=(0,0))
def offset_at(rot):
    w=affinity.rotate(ring, rot, origin=(0,0)); lo,hi=-1.0,8.0
    for _ in range(30):
        m=(lo+hi)/2
        if w.intersection(nose(m)).area>1e-4: lo=m
        else: hi=m
    return hi
K=0.5; PRE=6.0; MU=0.3; RN=50.8
off0=offset_at(0)
print("Bolzen in Mulde: Versatz %.2f mm"%off0)
rows=[]
for i in range(0,63):
    rot=i*0.2
    o=offset_at(rot); o2=offset_at(rot+0.05)
    slope=(o2-o)/math.radians(0.05)            # dr/dphi [mm/rad]
    F=K*(PRE+o-off0)                            # Federkraft [N]
    r=RV+o
    tana=slope/r
    rows.append((rot,o,F,tana))
def torque_drive(F,tana,r):   # Rastmoment zur Mulde hin, gegen Reibung am Bolzen [Nm]
    return F*r/1000*(abs(tana)-MU)/(1+MU*abs(tana))
def torque_push(F,tana,r):    # nötiges Moment, um gegen die Rastung zu drehen [Nm]
    return F*r/1000*(abs(tana)+MU)/(1-MU*abs(tana)) if tana>0 else -torque_drive(F,tana,r)
maxpush=max(torque_push(F,t,RV+o) for rot,o,F,t in rows)
print("max. Rast-Gegenmoment beim Drücken: %.3f Nm"%maxpush)
for Tf in [0.03,0.06,0.09,0.12,0.15]:
    dead=[rot for rot,o,F,t in rows if torque_drive(F,t,RV+o)<Tf]
    nearV=[min(r, S-r) for r in dead if min(r,S-r)<2]
    nearP=[abs(r-S/2) for r in dead if abs(r-S/2)<3]
    print("Reibung %.2f Nm: Haltebereich um die Mulde ±%.1f°, um die Spitze ±%.1f°"%(Tf, max(nearV) if nearV else 0, max(nearP) if nearP else 0))
for Tf in [0.03,0.06,0.09,0.12]:
    Fbtn=(maxpush+Tf)/0.043 + 3.0
    print("Tastenkraft bei Reibung %.2f Nm: ca. %.1f N (%.1f kg) inkl. 3 N Tastenfeder"%(Tf,Fbtn,Fbtn/9.81))
print("Federkraft Bereich %.1f .. %.1f N"%(min(r[2] for r in rows), max(r[2] for r in rows)))
