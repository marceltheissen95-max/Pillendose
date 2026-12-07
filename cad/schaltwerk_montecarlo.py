# Monte-Carlo: volle Umdrehung (29 Schritte) mit Drucktoleranzen. Aufruf: nominal | mc <von> <bis> | partial
# Volle Umdrehung (29 Schritte) mit Toleranzen, Monte Carlo
import math, random, sys, json
from shapely.geometry import Polygon, LineString, Point
from shapely import affinity
N=29; S=360/N; RT=46.0; RR=40.0
def P(r,a): return (r*math.cos(math.radians(a)), r*math.sin(math.radians(a)))
def wheel_poly(rng, tol):
    pts=[]
    sc=1+rng.gauss(0,0.002)*tol
    for k in range(N):
        a=k*S + (rng.gauss(0,0.067)*tol)      # Flankenlage je Zahn (sigma 0,05 mm)
        pts+=[P(RR*sc,a),P(RT*sc,a)]
    return Polygon(pts)
def push_nub(dx, dy, off):
    PM=-S/2; MRG=1.6; tc=-S-MRG
    u=(math.cos(math.radians(PM)),math.sin(math.radians(PM)))
    pc=P(43,tc); pc=(pc[0]-off*math.sin(math.radians(tc))*-1, pc[1]+off*math.cos(math.radians(tc))*-1)
    A=(pc[0]-0.9*u[0],pc[1]-0.9*u[1]); B2=(pc[0]+4.8*u[0],pc[1]+4.8*u[1]); C=P(46.6,tc-0.45*S)
    return affinity.translate(Polygon([A,B2,C]),dx,dy)
def fixed_nub(off, rotp):
    tf=14*S+rotp; m=0.15
    A=P(41.2,tf-m); B2=P(47.8,tf-m); C=P(46.6,tf-m-0.45*S)
    return affinity.translate(Polygon([A,B2,C]), off[0], off[1])
def ov(a,b): return a.intersection(b).area>5e-3
def run(seed, tol=1.0, strokes=None, steps=29, verbose=False):
    rng=random.Random(seed)
    wp=wheel_poly(rng,tol)
    stroke=11.6+rng.uniform(-0.3,0.3)*tol            # Anschlag Kappe/Wand
    play=(math.degrees(0.2/6.5)+rng.uniform(-0.1,0.1)/6.5*57.3*tol) # Passfederspiel je Seite [deg]
    platerot=rng.uniform(-0.15,0.15)*tol             # Träger gegen Bodenplatte verdreht
    noff=rng.uniform(-0.1,0.1)*tol                    # Nasenlage Schubklinke
    foff=(rng.uniform(-0.1,0.1)*tol, rng.uniform(-0.1,0.1)*tol)
    fx=fixed_nub(foff, 0)
    wheel=0.0; car=0.0; res=[]
    for k in range(steps):
        st = strokes[k] if strokes else stroke
        e=(rng.uniform(-0.1,0.1)*tol, rng.uniform(-0.1,0.1)*tol)   # Rad-Spiel auf dem Zapfen
        sx=rng.uniform(-0.2,0.2)*tol                                # Schieber-Spiel in den Schienen
        def W(a): return affinity.translate(affinity.rotate(wp,a,origin=(0,0)),e[0],e[1])
        rot=wheel; dy=0.0; wmax=wheel
        while dy<=st+1e-9:
            nub=push_nub(sx,dy,noff); n=0
            while ov(W(rot),nub) and n<600: rot+=0.03; n+=1
            wmax=max(wmax,rot); dy+=0.2
        # Loslassen: Schubklinke zieht Rad zurück bis Sperrklinke (oder Ausgangslage)
        r=rot
        while not ov(W(r),fx) and r>wheel-0.5: r-=0.02
        r_drag = r+0.02 if ov(W(r),fx) else r
        # Karussell wird nur vorwärts mitgenommen (Passfederspiel), Reibung hält es sonst fest
        car = max(car, wmax - play)
        car_drag = max(car - 0, r_drag + play) if r_drag + play < car else car   # wenn Rad weiter zurück als Spiel: Karussell bleibt
        wheel = r_drag
        target=(k+1)*S
        res.append(dict(step=k+1, wheel_err=wheel-target, wmax_err=wmax-target, car_err=car-target - platerot))
        if verbose: print(res[-1])
    return dict(stroke=stroke, play=play, steps=res)
if __name__=="__main__":
    mode=sys.argv[1]
    if mode=="nominal":
        r=run(0,tol=0.0,verbose=False)
        e=[s['wheel_err'] for s in r['steps']]; c=[s['car_err'] for s in r['steps']]
        print("nominal 29 steps: wheel err min/max %.2f/%.2f  carousel err min/max %.2f/%.2f, all steps one tooth: %s"%(min(e),max(e),min(c),max(c), all(abs(x)<3 for x in e)))
    elif mode=="mc":
        a,b=int(sys.argv[2]),int(sys.argv[3]); out=[]
        for sd in range(a,b):
            r=run(sd); out.append(dict(stroke=r['stroke'],play=r['play'],w=[s['wheel_err'] for s in r['steps']],c=[s['car_err'] for s in r['steps']]))
        json.dump(out,open('/tmp/sim/mc_%d.json'%a,'w'))
    elif mode=="partial":
        for st in [5,8,9.5,10.2,10.6,13.0,14.0]:
            r=run(0,tol=0,strokes=[st]*3,steps=3)
            print("Hub %.1f mm:"%st, ["Rad %+.2f° / Karussell %+.2f°"%(s['wheel_err']+s['step']*S - s['step']*S, s['car_err']) for s in r['steps']])
