# Massentest der Tablettenausgabe E1 (MuJoCo): viele Pillengrößen, Mengen, Reibwerte, zufällige Lage
#   python3 cad/sim/e1_massentest.py <Szenario> <Anzahl Versuche> <Seed>      Szenario z. B. "tab9x3.5:8" oder "mix6"
# Voreinstellung = E1 (Fenster WH=40 mm, Überhub OV=0,8°); alter Stand: WH=24 OV=0
# Je Versuch: Fach A und Nachbarfach B gefüllt. Motor dreht A vor das Fenster (Stellfehler zufällig), rüttelt 5 x 8°
# rückwärts wie die Firmware. Gezählt: Rest in A, Rüttelbewegungen bis leer, zu früh gefallene Tabletten aus B.
# Ausschnitt statt ganzem Gerät: Kegel, Wand mit Fenster, Rutsche, Schale (als Quader), 4 Rippen, Innenring, Deckel.
import mujoco, numpy as np, math, sys, json, os
S=360/int(os.environ.get('SEKT','29')); RW=float(os.environ.get('RW','80')); RTW=RW+1.31; RIN=float(os.environ.get('RIN','61')); RP=RW-0.6; Z0=16; SL=4.5; CL=0.6; ZT=Z0+SL+float(os.environ.get('POCKET','74.5'))+1; ZW=ZT+1.6; RIB=0.86; R3=RW+3.2; TR=R3+4.4
WIN=S/2-(RIB/2)/(math.pi*RW/180); SP=WIN+1.6/(math.pi*RW/180)+1.0; WH=float(os.environ.get('WH','40'))
DT=float(os.environ.get('DT','0.0005')); JIG=int(os.environ.get('JIG','5')); JA=float(os.environ.get('JIGA','8')); V=float(os.environ.get('V','11')); OV=float(os.environ.get('OV','0.8'))
zc=lambda r: Z0+SL+(RW-r); zl=lambda r: Z0+SL-(r-RW)
P=lambda r,a,z:(r*math.cos(math.radians(a)),r*math.sin(math.radians(a)),z)
def ring(r1,r2,a1,a2,f1,f2): return np.array([P(r,a,f(r)) for r in (r1,r2) for a in (a1,a2) for f in (f1,f2)])
# Größen: (Form, Länge/Durchmesser, Breite, Dicke) in mm
KINDS={'tab5x2.5':('zyl',5,5,2.5),'tab7x3':('zyl',7,7,3),'tab9x3.5':('zyl',9,9,3.5),'tab11x4.5':('zyl',11,11,4.5),'tab13x5':('zyl',13,13,5),
 'oblong16x7':('ell',16,7,5.5),'oblong19x9':('ell',19,9,7),'oblong22x10':('ell',22,10,8),
 'kapsel3':('kap',15.9,5.8,0),'kapsel1':('kap',19.4,6.9,0),'kapsel0':('kap',21.7,7.65,0),'kapsel00':('kap',23.3,8.5,0),
 'weichoval':('ell',14,9.5,9.5),'weichlang':('kap',25,9.5,0),'dragee7':('ell',7,7,5.6)}
VOL={k:(math.pi*b*b/4*d if f=='zyl' else math.pi/6*L*b*d if f=='ell' else math.pi*b*b/4*(L-b)+math.pi*b**3/6) for k,(f,L,b,d) in KINDS.items()}
MIX=['tab5x2.5','tab7x3','tab9x3.5','tab11x4.5','oblong16x7','oblong19x9','kapsel3','kapsel1','kapsel0','weichoval','dragee7']
# Marcels Tagesdosis (22.12.2026): D3K2-Kapsel (Gr. 0 angenommen), Omega-3 1000 mg, 2x Alpha Men (22x10x8 aus 1,7 g geschätzt),
# Candesartan (Ø 9,5 = 32 mg), Rosuvastatin (Ø 9 = 20 mg); dosis+ = zusätzlich ein großes Oblong 19x9
KINDS.update({'alphamen':('qdr',22,10,8),'cande':('zyl',9.5,9.5,3.5),'rosu':('zyl',9,9,4)}); VOL.update({'alphamen':0.74*22*10*8,'cande':math.pi*9.5**2/4*3.5,'rosu':math.pi*81/4*4})
DOSIS=['kapsel0','weichlang','alphamen','alphamen','cande','rosu']
def caplet(L,b,d,n=12):      # runde Enden, gewölbte Seiten
    P=[]
    for i in range(n+1):
        x=-1+2*i/n; k=max(0.0,1-abs(x)**4)**0.5
        for a in np.linspace(0,2*math.pi,14,endpoint=False):
            c,q=math.cos(a),math.sin(a); e=0.75; P.append((b/2*k*math.copysign(abs(c)**e,c),d/2*k*math.copysign(abs(q)**e,q),L/2*x))
    return np.unique(np.round(np.array(P),4),axis=0)
TEILE={'morgens':['kapsel0','alphamen','cande'],'abends':['weichlang','alphamen','rosu'],'morgens+':['kapsel0','alphamen','cande','oblong19x9']}     # Dosis auf 2 Einnahmen verteilt
def plan(sc,rng):
    if sc in TEILE: return [(f,k) for f in 'AB' for k in TEILE[sc]]
    if sc=='alpha1': return [(f,k) for f in 'AB' for k in DOSIS if k!='alphamen']+[(f,'alphamen') for f in 'AB']
    if sc in('dosis','dosis+'): return [(f,k) for f in 'AB' for k in DOSIS+(['oblong19x9'] if sc=='dosis+' else [])]
    if sc.startswith('mix'):                # n Stück gemischt, höchstens 1 großes Teil (Kapsel 00 oder 22-mm-Oblong) je Fach
        n=int(sc[3:]); out=[]
        for f in 'AB':
            k=[str(x) for x in rng.choice(MIX,n)]
            if rng.random()<0.5: k[0]=str(rng.choice(['kapsel00','oblong22x10']))
            out+=[(f,x) for x in k]
        return out
    k,n=sc.split(':'); return [(f,k) for f in 'AB' for _ in range(int(n))]
def model(items,mu):
    A=[];G=[];C=[]
    def add(L,v):
        n=f'm{len(A)}'; A.append(f'<mesh name="{n}" vertex="{" ".join(f"{x/1000:.6f}" for x in v.flatten())}"/>'); L.append(f'<geom type="mesh" mesh="{n}"/>')
    for a in np.arange(-150,-30,2.0): add(G,ring(RIN-1,RW+0.3,a,a+2,lambda r:zc(r)-1.7,zc))
    n=16
    for i in range(n):
        a=-90-SP+2*SP*i/n; add(G,ring(RW,TR+0.5,a,a+2*SP/n,lambda r:zl(r)-1.7,zl))
    wd=1.2/(math.pi*RW/180)
    for s in (-1,1):
        a1=-90+s*SP; a2=a1-s*wd; add(G,ring(RW,TR,min(a1,a2),max(a1,a2),lambda r:zl(r)-1,lambda r:zl(r)+11))
    lo=zc(RW)-2; e=[-150]+list(np.linspace(-150,-90-WIN,21)[1:])
    for i in range(20):
        add(G,ring(RW,RTW,e[i],e[i+1],lambda r:lo,lambda r:ZW)); add(G,ring(RW,RTW,-180-e[i+1],-180-e[i],lambda r:lo,lambda r:ZW))
    for i in range(6): a=-90-WIN+2*WIN*i/6; add(G,ring(RW,RTW,a,a+2*WIN/6,lambda r:zc(RW)-0.3+WH,lambda r:ZW))
    for a in range(-150,-30,12): add(G,ring(RIN-5,RTW+1,a,a+12,lambda r:ZW,lambda r:ZW+1.2))
    # Schale
    y0=-TR; bx=lambda x1,x2,y1,y2,z1,z2: add(G,np.array([(x,y,z) for x in (x1,x2) for y in (y1,y2) for z in (z1,z2)]))
    bx(-35,35,y0-50,y0,0,1.6); bx(-35,-33.4,y0-50,y0,1.6,15); bx(33.4,35,y0-50,y0,1.6,15); bx(-35,35,y0-50,y0-48.4,1.6,18)
    bh=zl(TR)-0.6; add(G,np.array([(x,y,z) for x in (-35,35) for y,z in ((y0,0),(y0-6.5,0),(y0,bh),(y0-6.5,bh-6.5))]))
    # Fächerring-Ausschnitt: A = Fach bei -90 (Gelenkwinkel 0), B bei -90+S; Rippen bei ±0,5 / 1,5 / -1,5
    for k in (-1.5,-0.5,0.5,1.5):
        a=math.radians(-90+k*S); ca,sa=math.cos(a),math.sin(a); pts=[]
        for r,z in ((RIN-0.6,zc(RIN-0.6)+CL),(RP,zc(RP)+CL),(RP,ZT),(RIN-0.6,ZT)):
            for t in (-RIB/2,RIB/2): pts.append((r*ca-t*sa,r*sa+t*ca,z))
        add(C,np.array(pts))
    for a in np.arange(-90-1.5*S,-90+1.5*S-1e-6,S/4): add(C,ring(RIN-1.2,RIN,a,a+S/4,lambda r:zc(RIN-1.2)+CL,lambda r:ZT))
    A.append('<mesh name="qdr" vertex="%s"/>'%' '.join(f'{x/1000:.6f}' for x in caplet(22,10,8).flatten())); B=[]
    for i,(f,k) in enumerate(items):
        fm,L,b,d=KINDS[k]; m=VOL[k]*1.2e-6
        g={'zyl':f'type="cylinder" size="{L/2000} {d/2000}"','ell':f'type="ellipsoid" size="{b/2000} {d/2000} {L/2000}"','qdr':'type="mesh" mesh="qdr"','kap':f'type="capsule" size="{b/2000} {(L-b)/2000}"'}[fm]
        B.append(f'<body name="p{i}" pos="{2+0.05*i} 2 0"><freejoint/><geom {g} mass="{m}"/></body>')
    return mujoco.MjModel.from_xml_string(f'''<mujoco><option timestep="{DT}" gravity="0 0 -9.81" integrator="implicitfast" cone="elliptic" impratio="3"/><size memory="64M"/>
<default><geom friction="{mu} 0.003 0.0003" condim="3" solref="0.002 1" solimp="0.95 0.99 0.0005" margin="0.0001"/></default><asset>{"".join(A)}</asset>
<worldbody>{"".join(G)}<body name="car"><joint name="j" type="hinge" axis="0 0 1" armature="1000"/><geom type="sphere" size="0.001" mass="1" contype="0" conaffinity="0"/>{"".join(C)}</body>{"".join(B)}</worldbody></mujoco>''')
def trial(sc,seed):
    rng=np.random.default_rng(seed); items=plan(sc,rng); mu=rng.uniform(0.3,0.6); err=float(np.clip(rng.normal(0,0.4),-1.3,1.3)); m=model(items,mu); d=mujoco.MjData(m)
    N=len(items); jq=m.joint('j').qposadr[0]; jv=m.joint('j').dofadr[0]; st=dict(a=math.radians(S),w=0.0)     # Start: A noch ein Fach vor dem Fenster
    Q=[7*0+m.jnt_qposadr[m.body(f'p{i}').jntadr[0]] for i in range(N)]; D=[m.jnt_dofadr[m.body(f'p{i}').jntadr[0]] for i in range(N)]
    parked=set(range(N))
    def step():
        for i in parked: d.qpos[Q[i]:Q[i]+3]=(2+0.05*i,2,0); d.qvel[D[i]:D[i]+6]=0
        d.qpos[jq]=st['a']; d.qvel[jv]=st['w']; mujoco.mj_step(m,d); st['a']+=st['w']*DT
    def run(t):
        for _ in range(int(t/DT)): step()
    def drehen(z,v=V):
        z=math.radians(z); t=abs(z-st['a'])/math.radians(v); n=max(1,int(t/DT)); st['w']=(z-st['a'])/(n*DT)
        for _ in range(n): step()
        st['w']=0; st['a']=z
    def loc(i):
        p=d.qpos[Q[i]:Q[i]+3]*1000; r=math.hypot(p[0],p[1]); a=math.degrees(math.atan2(p[1],p[0])); return r,a,p[2]
    def out(i): r,a,z=loc(i); return r>RTW+2 and z<40
    # Einfüllen: zufällige Reihenfolge, von oben
    order=[]; a_=[i for i in range(N) if items[i][0]=='A']; b_=[i for i in range(N) if items[i][0]=='B']; rng.shuffle(a_); rng.shuffle(b_)
    for x,y in zip(a_,b_): order.append((x,y))
    for pair in order:
        for i in pair:
            f,k=items[i]; fm,L,b,dd=KINDS[k]; ac=-90+S+(S if f=='B' else 0); r=rng.uniform(RIN+0.35*(RW-RIN),RW-b/2-1.5); w=2*math.pi*r*S/360-RIB-0.8
            long=max(L,b)
            for _ in range(2000):
                q=rng.normal(size=4); q/=np.linalg.norm(q); R=np.zeros(9); mujoco.mju_quat2Mat(R,q); R=R.reshape(3,3); aa=math.radians(ac)
                T=np.array([-math.sin(aa),math.cos(aa),0]); E=np.array([math.cos(aa),math.sin(aa),0])
                h=lambda n: (b/2*math.sqrt(max(0,1-(R[:,2]@n)**2))+dd/2*abs(R[:,2]@n) if fm=='zyl' else math.sqrt((b/2*(R[:,0]@n))**2+(dd/2*(R[:,1]@n))**2+(L/2*(R[:,2]@n))**2) if fm in('ell','qdr') else (L-b)/2*abs(R[:,2]@n)+b/2)
                if 2*h(T)<w and r+h(E)<RW-0.3 and r-h(E)>RIN+0.3: break
                r=rng.uniform(RIN+4,RW-4); w=2*math.pi*r*S/360-RIB-0.8
            else: return None
            parked.discard(i); d.qpos[Q[i]:Q[i]+7]=[r*math.cos(aa)/1000,r*math.sin(aa)/1000,(ZT-h(np.array([0,0,1.0]))-1)/1000,*q]; d.qvel[D[i]:D[i]+6]=0
        run(0.11)
    run(0.35)
    # Einfüllen gültig? jede Tablette im richtigen Fach und unter dem Rand
    for i,(f,k) in enumerate(items):
        r,a,z=loc(i); c=-90+S+(S if f=='B' else 0)
        if abs(a-c)>S/2+0.5 or not RIN-1<r<RW+1: return None
        if z>ZT-3 and not os.environ.get('HOCH'): return dict(voll=1)
    def spitze(i):               # höchster Punkt einer Tablette
        fm,L,b,dd=KINDS[items[i][1]]; R=d.xmat[m.body(f'p{i}').id].reshape(3,3)[2]
        return d.qpos[Q[i]+2]*1000+((L-b)/2*abs(R[2])+b/2 if fm=='kap' else b/2*math.sqrt(max(0,1-R[2]**2))+dd/2*abs(R[2]) if fm=='zyl' else math.sqrt((b/2*R[0])**2+(dd/2*R[1])**2+(L/2*R[2])**2))
    hoehe=[max(spitze(i) for i in g) for g in (a_,b_)]; A=a_; B=b_; res=dict(hoch=[round(float(h)-Z0-SL,1) for h in hoehe],mu=mu,err=err,n=len(A),jig=-1,teile=[k for _,k in items])
    drehen(err); run(0.06)
    if OV: drehen(err-OV); run(0.06)
    def rest(): return [i for i in A if not out(i)]
    if not rest(): res['jig']=0
    for j in range(JIG):
        if res['jig']>=0 and all(out(i) for i in A): break
        drehen(err+JA); run(0.06); drehen(err-OV); run(0.06)
        if not rest() and res['jig']<0: res['jig']=j+1
    if OV: drehen(err)
    if rest(): run(0.8)
    R=rest(); res['rest']=len(R); res['restteile']=[items[i][1] for i in R]; res['frueh']=sum(out(i) for i in B)
    res['neben']=sum(1 for i in A if abs(d.qpos[Q[i]])*1000>36 or d.qpos[Q[i]+2]*1000<0)
    res['wo']=[[round(float(v),1) for v in loc(i)] for i in R]
    if not R and res['jig']<0: res['jig']=JIG
    if not np.isfinite(d.qpos).all() or d.warning[mujoco.mjtWarning.mjWARN_BADQACC].number: return None
    return res
if __name__=='__main__':
    sc=sys.argv[1]; n=int(sys.argv[2]); s0=int(sys.argv[3])
    for i in range(n): print(json.dumps(dict(sc=sc,seed=s0+i,r=trial(sc,s0+i))),flush=True)
