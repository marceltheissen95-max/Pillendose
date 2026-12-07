# Kinematik-Simulation Schaltwerk der mechanischen Version M1 (pip install shapely)
# Aufruf: python3 schaltwerk_simulation.py <Hub in mm>
import math
from shapely.geometry import Polygon, LineString
from shapely import affinity
N=29; S=360/N; RT=46.0; RR=40.0
def P(r,a): return (r*math.cos(math.radians(a)), r*math.sin(math.radians(a)))
def wheel(rot=0):
    pts=[]
    for k in range(N):
        a=k*S+rot; pts+= [P(RR,a),P(RT,a)]
    return Polygon(pts)
MRG=1.6; PM=-S/2; AO=0.9
def push_nub(dy=0):
    tc=-S-MRG; u=(math.cos(math.radians(PM)),math.sin(math.radians(PM)))
    pc=P(43,tc)
    A=(pc[0]-AO*u[0],pc[1]-AO*u[1]); B2=(pc[0]+4.8*u[0],pc[1]+4.8*u[1])
    C=P(46.6,tc-0.45*S)
    poly=Polygon([A,B2,C]); f0=((B2[0]+C[0])/2,(B2[1]+C[1])/2)
    beam=LineString([f0,(49.2,-40)]).buffer(0.65)
    return affinity.translate(poly.union(beam),0,dy), A,B2,C,f0
def fixed_nub():
    tf=14*S; m=0.15
    A=P(41.2,tf-m); B2=P(47.8,tf-m); C=P(46.6,tf-m-0.45*S)
    f0=((B2[0]+C[0])/2,(B2[1]+C[1])/2)
    beam=LineString([f0,(-50.5,33)]).buffer(0.65)
    return Polygon([A,B2,C]).union(beam)
print("push nub pts", [tuple(round(v,2) for v in p) for p in push_nub()[1:]])
fx=fixed_nub()
print("rest overlap push", wheel(0).intersection(push_nub()[0]).area, "fixed", wheel(0).intersection(fx).area)
# forward stroke: find wheel angle so push nub (rigid) doesn't overlap, angle monotonic
rot=0; STROKE=float(__import__('sys').argv[1]) if len(__import__('sys').argv)>1 else 11.2
dy=0; first=None
while dy<=STROKE+1e-9:
    nub=push_nub(dy)[0]
    n=0
    while wheel(rot).intersection(nub).area>5e-3 and n<400: rot+=0.05; n+=1
    if rot>0 and first is None: first=dy
    dy+=0.2
print(f"contact begins at dy={first:.1f}, wheel rot at stroke end={rot:.2f} deg (sector {S:.2f})")
# fixed pawl: with this rot, has fixed nub dropped past the next face? check rest with rot-S
# after release wheel goes back until fixed nub contacts: find r between rot and S where fixed overlaps
r=rot
while wheel(r).intersection(fx).area<5e-3 and r>S-4: r-=0.02

print(f"fixed pawl catches at rot={r:.2f}  error vs sector={r-S:+.2f} deg; overtravel past drop={rot-S:.2f}")
# fixed pawl region traversal check: rigid fixed nub must deflect; report needed lift
