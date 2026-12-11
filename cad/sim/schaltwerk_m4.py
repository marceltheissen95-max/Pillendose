# Schaltwerk M4: 2D-Kinematik + Kräfte, mehrfaches Drücken, Monte-Carlo mit Drucktoleranzen
import math, random, numpy as np
from shapely.geometry import Polygon, LineString, Point
from shapely import affinity
from shapely.ops import unary_union
N=29; S=360/N; TR_T=46; TR_R=40; DET_RV=48; DET_RP=53.6; DET_A=14*S
STROKE=11.6; FING_T=1.3; MRG=1.6
H_PAWL=-0.8-(-12.7+4.8+0.3)            # Höhe der Klinke (Extrusion)
E=2000.0                               # PETG E-Modul [MPa]
K_SPR=0.5; F0=3.0                      # Rastfeder: 0,5 N/mm, 3 N vorgespannt
K_KEY=0.2; L_KEY0=30; L_KEY_IN=26      # Tastenfeder
MU=0.25
def P(r,a): a=math.radians(a); return (r*math.cos(a), r*math.sin(a))
def mid(a,b): return ((a[0]+b[0])/2,(a[1]+b[1])/2)
def wheel_poly(dr=0.0, err=None):
    pts=[]
    for k in range(N):
        e=err[k] if err is not None else 0
        pts+=[P(TR_R,k*S+e),P(TR_T+dr,k*S+e)]
    return Polygon(pts)
def det_poly(err=None):
    pts=[]
    for k in range(N):
        pts+=[P(DET_RV,k*S),P(DET_RP,(k+.5)*S)]
    return Polygon(pts)
def pawl(mrg=MRG, dx=0, dyo=0):
    PU=(math.cos(math.radians(-S/2)),math.sin(math.radians(-S/2)))
    PC=P(43,-S-mrg); PA=(PC[0]-.9*PU[0],PC[1]-.9*PU[1]); PB=(PC[0]+4.8*PU[0],PC[1]+4.8*PU[1]); PCC=P(46.6,-S-mrg-.45*S)
    anchor=(49.2,-40.0)
    nub=Polygon([PA,PB,PCC]); root=mid(PB,PCC)
    beam=LineString([root,anchor]).buffer(FING_T/2)
    g=unary_union([nub,beam]); g=affinity.translate(g,dx,dyo)
    return g,(anchor[0]+dx,anchor[1]+dyo),math.dist(root,anchor)
# Rastbolzen-Nase (lokal: x radial nach außen ab Nasenspitze)
nose_local=Polygon([(0,0),(6,6),(6,-6)]).buffer(0.6,quad_segs=8)
nose_local=affinity.translate(nose_local,0.6*math.sqrt(2),0)
nose_local=nose_local.intersection(Polygon([(-1,-3),(14,-3),(14,3),(-1,3)]))
def nose(open_):
    g=affinity.translate(nose_local,DET_RV+open_,0); return affinity.rotate(g,DET_A,origin=(0,0))
DP=det_poly()
def plunger_open(rot):
    """kleinste Auslenkung ohne Überdeckung mit dem Rastkranz (Feder drückt nach innen)"""
    d=affinity.rotate(DP,rot,origin=(0,0))
    lo,hi=-1.0,8.0
    for _ in range(30):
        m=(lo+hi)/2
        if d.intersection(nose(m)).area>1e-4: lo=m
        else: hi=m
    return hi
# Rasttabelle über eine Teilung
ROTS=np.linspace(0,S,241); OPEN=np.array([plunger_open(r) for r in ROTS])
dOPEN=np.gradient(OPEN,np.radians(ROTS))
def det_torque(rot):   # Rückstellmoment [Nmm], positiv = treibt Rad vorwärts
    ph=rot%S; o=np.interp(ph,ROTS,OPEN); g=np.interp(ph,ROTS,dOPEN)
    return -(F0+K_SPR*max(o,0))*g
peakT=max(abs(det_torque(r)) for r in ROTS)
print(f"Teilung {S:.3f}°; Rastbolzen-Hub {OPEN.max():.2f} mm; max. Rastmoment {peakT:.0f} Nmm")
# Totzone um die Spitze, in der Reibung das Rad halten könnte
def deadband(Tf):
    ph=[r for r in ROTS if abs(det_torque(r))<Tf and 1<r<S-1]
    return (min(ph),max(ph)) if ph else None
def forward(pw,wheel,rot0,dmax,step=0.05):
    """Taste drücken: Klinke starr, schiebt Rad; liefert Rad-Winkel je Hub"""
    rot=rot0; out=[]
    for dy in np.arange(0,dmax+1e-9,step):
        g=affinity.translate(pw,0,dy)
        n=0
        while affinity.rotate(wheel,rot,origin=(0,0)).intersection(g).area>2e-3 and n<2000: rot+=0.02; n+=1
        out.append((dy,rot))
    return out
def release(pw,anchor,L,wheel,rot,dmax,step=0.1):
    """Taste zurück: Rad steht (Rastung), Klinke federt über den nächsten Zahn; max. Durchbiegung"""
    W=affinity.rotate(wheel,rot,origin=(0,0)); dmaxdef=0
    for dy in np.arange(dmax,-1e-9,-step):
        g=affinity.translate(pw,0,dy); a=(anchor[0],anchor[1]+dy)
        if W.intersection(g).area<2e-3: continue
        best=None
        for sgn in (1,-1):
            for k in range(1,400):
                phi=sgn*k*0.05
                if W.intersection(affinity.rotate(g,phi,origin=a)).area<2e-3: best=k*0.05 if best is None else min(best,k*0.05); break
        dmaxdef=max(dmaxdef,math.radians(best)*L if best else 99)
    return dmaxdef
def press_cycle(rot,stroke,pw,anchor,L,wheel):
    tr=forward(pw,wheel,rot,stroke)
    r_end=tr[-1][1]
    # nach dem Loslassen: Rastung zieht in die nächstgelegene Mulde in Drehrichtung des Moments
    k=math.floor((r_end+S/2)/S+1e-9)   # nächste Mulde
    defl=release(pw,anchor,L,wheel,r_end,stroke)
    return k*S, r_end, defl, tr
if __name__=="__main__":
    pw,anchor,L=pawl(); W=wheel_poly()
    # Fingersteifigkeit
    I=H_PAWL*FING_T**3/12; kf=3*E*I/L**3
    print(f"Federzunge: L={L:.1f} mm, h={H_PAWL:.1f} mm, t={FING_T} mm, Steifigkeit {kf:.2f} N/mm")
    tr=forward(pw,W,0,STROKE)
    first=next(dy for dy,r in tr if r>0.01); half=next((dy for dy,r in tr if r>S/2),None)
    print(f"Leerweg bis Kontakt {first:.2f} mm; Rastspitze überschritten ab {half:.2f} mm Hub; Rad bei vollem Hub {tr[-1][1]:.2f}° (Teilung {S:.2f}°, Grenze {1.5*S:.2f}°)")
    defl=release(pw,anchor,L,W,tr[-1][1],STROKE)
    Ff=kf*defl; alpha=math.atan(6/(43*math.radians(S)))
    Tback=43*(Ff*math.tan(alpha)+MU*Ff/math.cos(alpha))
    eps=1.5*FING_T*defl/L**2
    print(f"Rückhub: Zunge biegt {defl:.2f} mm aus (Dehnung {eps*100:.2f} %), Kraft {Ff:.2f} N, Rückdrehmoment aufs Rad ≈{Tback:.0f} Nmm vs Rastmoment {peakT:.0f} Nmm (Sicherheit {peakT/Tback:.1f})")
    # Tastenkraft
    Tf=37.0   # Reibmoment volles Karussell (geschätzt)
    Fmax=0
    for (dy,r) in tr:
        T=max(0,-det_torque(r))+Tf if r>0.01 else 0
        F=T/43/0.85+K_KEY*(L_KEY0-L_KEY_IN+dy)
        Fmax=max(Fmax,F)
    print(f"max. Tastenkraft ≈{Fmax:.1f} N ({Fmax/9.81*1000:.0f} g), Reibmoment voll befüllt angenommen {Tf} Nmm; Totzone an der Spitze: {deadband(Tf)}")
    # Halber Druck: Ergebnis je Hub
    print("Hub [mm] -> Fächer weiter:", [(round(dy,1), math.floor((r+S/2)/S)) for dy,r in tr[::20]])
    # 30 volle Drücke
    rot=0; errs=[]
    for i in range(30):
        rot,r_end,defl,_=press_cycle(rot,STROKE,pw,anchor,L,W); errs.append(round(rot/S,3))
    print("30 volle Drücke -> Fach-Nr:", errs)
