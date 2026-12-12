# Analytisches Kollisionsmodell aus den CAD-Parametern (große konvexe Stücke, keine Nähte quer zur Rutschrichtung)
import numpy as np, math, pickle, os, sys
SL=float(os.environ.get('SLOPE','45')); WX=float(os.environ.get('WINX','0')); OUT=os.environ.get('OUT','hulls3')
Z0=16; R_W=float(os.environ.get('RW','100')); R_TW=R_W+1.4; R_IN4=float(os.environ.get('RIN','62')); R_P=R_W-0.6; SLOPE_Z=4.5; CONE_T=1.2; CL=0.6
Z_TOP=Z0+SLOPE_Z+float(os.environ.get('POCKET','45'))+1; Z_WALL=Z_TOP+1.6; WIN_H=24; S=360/29; RIB=1.2
WIN_A=S/2-(0.6)/(math.pi*R_W/180)-0.6+WX; SPOUT_A=WIN_A+1.6/(math.pi*R_W/180)+1.0; R3=R_W+3.2; TRAY_R=R3+4.4; FRONT=-90
zc=lambda r: Z0+SLOPE_Z+(R_W-r)*math.tan(math.radians(SL))
zl=lambda r: Z0+SLOPE_Z-(r-R_W)
P=lambda r,a,z:(r*math.cos(math.radians(a)),r*math.sin(math.radians(a)),z)
def ring_piece(r1,r2,a1,a2,zf1,zf2):   # zf(r) unten/oben
    return np.array([P(r,a,zf(r)) for r in (r1,r2) for a in (a1,a2) for zf in (zf1,zf2)])
static=[]; car=[]
# Kegel (radiale Streifen à 1°)
for a in np.arange(-150,-10,1.0):
    static.append(ring_piece(61,R_W+0.3,a,a+1,lambda r:zc(r)-1.7,zc))
# Rutsche im Trog + Sockel (setzt 45° nach außen fort)
for a in np.arange(-90-SPOUT_A,-90+SPOUT_A-1e-6,1.0):
    a2=min(a+1,-90+SPOUT_A)
    static.append(ring_piece(R_W,TRAY_R+0.5,a,a2,lambda r:zl(r)-1.7,zl))
# Seitenwangen
wd=1.2/(math.pi*R_W/180)
for s in (-1,1):
    a1=-90+s*SPOUT_A; a2=a1-s*wd
    static.append(ring_piece(R_W,TRAY_R,min(a1,a2),max(a1,a2),lambda r:zl(r)-1,lambda r:zl(r)+11))
# Trogwand mit Fenster
for a in np.arange(-150,-10,2.0):
    lo=zc(R_W)-2
    if -90-WIN_A-2 < a < -90+WIN_A:     # Fensterbereich fein
        for b in np.arange(a,a+2,0.25):
            mid=b+0.125
            z0=zc(R_W)-0.3+WIN_H if abs(mid+90)<WIN_A else lo
            static.append(ring_piece(R_W,R_TW,b,b+0.25,lambda r:z0,lambda r:Z_WALL))
    else:
        static.append(ring_piece(R_W,R_TW,a,a+2,lambda r:lo,lambda r:Z_WALL))
# Deckel
for a in np.arange(-150,-10,5.0):
    static.append(ring_piece(min(56,R_IN4-5),R_TW+1.2,a,a+5,lambda r:Z_WALL,lambda r:Z_WALL+1.2))
# Fächerring: Rippen (exakt konvex), Innenring, Blindfach-Außenwand
for i in range(29):
    a=FRONT+(i+0.5)*S; da=RIB/2
    pts=[]
    for r,z in [(R_IN4-0.6,zc(R_IN4-0.6)+CL),(R_P,zc(R_P)+CL),(R_P,Z_TOP),(R_IN4-0.6,Z_TOP)]:
        for t in (-da,da):
            ca,sa=math.cos(math.radians(a)),math.sin(math.radians(a))
            pts.append((r*ca-t*sa,r*sa+t*ca,z))
    car.append(np.array(pts))
for a in np.arange(0,360,3.0):
    car.append(ring_piece(R_IN4-1.2,R_IN4,a,a+3,lambda r:zc(R_IN4-1.2)+CL,lambda r:Z_TOP))
for a in np.arange(FRONT-S/2,FRONT+S/2-1e-6,S/6):
    car.append(ring_piece(R_P-1.4,R_P,a,a+S/6,lambda r:zc(r)+CL,lambda r:Z_TOP))
H=pickle.load(open(os.environ.get('TRAYH','/tmp/pill/hulls2.pkl'),'rb'))
pickle.dump({'trog':static[:-28],'tray':H['tray'],'carousel':car},open(f'/tmp/pill/{OUT}.pkl','wb'))
print(len(static),len(car),len(H['tray']))
