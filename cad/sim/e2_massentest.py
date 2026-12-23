"""Massentest der Tablettenausgabe E2 (MuJoCo) auf dem ganzen Weg: Fach, Loch, leere Fächer der unteren Ringe, Rutsche, Auslauf, Schale.
  python3 e2_massentest.py <Szenario> <Ring 1-3> <Anzahl> <Seed>       Szenario: dosis, dosis+, morgens, mix6, tab9x3.5:8, ... (siehe e1_massentest.py)
Drehung und Rütteln wie die Firmware (3 ms je Halbschritt, Spiel je Mitnehmer). Umgebung überschreibt die Maße in G und VOR=1 = Stand vor der Änderung.
Ergebnis je Versuch: klemmt = hängt wirklich, rest = nicht in der Schale (auch Teile, die nur auf dem Haufen im Auslauf liegen), wo = Teil, Radius, Winkel, Höhe über dem Boden des Rings; frueh = aus dem nächsten Fach gefallen."""
import os,sys,json,math,numpy as np,mujoco
import e1_massentest as E
from e1_massentest import ring,P
e=lambda k,v: type(v)(float(os.environ[k])) if k in os.environ else v
VOR=e('VOR',0); E.KINDS['fisch28']=('kap',28,10,0); E.VOL['fisch28']=math.pi*25*18+math.pi*1000/6
S=360/23; RI,RA,RIB=51.0,71.7,0.86; RO=75.0; FH=e('FH',66.0); FT,GAP=2.0,0.6; MH=FT+GAP+FH+1; BH=48.5; F0=0.0        # Boden (Oberseite) des ausgebenden Rings bei z = 0
HO=S/2-(RIB/2)/(math.pi*RA/180); DT=e('DT',0.0005); V=e('V',S/4.785); RUETT=e('RUETT',3 if VOR else 4); AMP=e('AMP',0.55 if VOR else 0.60)
CZ=e('CZ',8.0); CS=e('CS',0.84); CW=e('CW',22.0); # Rutsche: Höhe am Rand, Gefälle, halbe Breite; der Auslauf ist nach oben bis zum Modul offen
RUCK=e('RUCK',0 if VOR else 20); RKV=e('RKV',6.2); RKT=e('RKT',2.0); RKW=e('RKW',1.0)    # Rucke je Rütteln: Anzahl, mm/s, Anlaufzeit ms, Weg mm
def wedge(r1,r2,a1,a2,z0,z1): return ring(r1,r2,a1,a2,z0 if callable(z0) else lambda r:z0,z1 if callable(z1) else lambda r:z1)
def model(items,mu,L):
    A=[];G=[];C=[[] for _ in range(L)]
    def add(l,v):
        n=f'm{len(A)}'; A.append(f'<mesh name="{n}" vertex="{" ".join(f"{x/1000:.6f}" for x in v.flatten())}"/>'); l.append(f'<geom type="mesh" mesh="{n}"/>')
    for l in range(L):                                           # l = 0 ist der ausgebende Ring, darunter die leeren
        z=-l*MH; hi=2.2*S+2*S if l==0 else 26
        for sg in (-1,1):                                        # Boden mit Loch (Keil je 3°, Loch innen/außen etwas größer als das Fach)
            st=HO; k=np.linspace(st,hi,int((hi-st)/3)+2)
            for a,b in zip(k[:-1],k[1:]): add(G,wedge(48.9,RO,*sorted((-90+sg*a,-90+sg*b)),z-FT,z))
        for a in np.linspace(-90-HO,-90+HO,5)[:-1]:
            w=2*HO/4; add(G,wedge(48.9,50.9,a,a+w,z-FT,z)); add(G,wedge(72.1,RO,a,a+w,z-FT,z))
        ks=range(-1,4) if l==0 else range(-1,3)
        for k in ks:
            a=math.radians(-90+(k-0.5)*S); ca,sa=math.cos(a),math.sin(a)
            add(C[l],np.array([(r*ca-t*sa,r*sa+t*ca,q) for r in (RI-0.6,RA+0.6) for q in (z+GAP,z+GAP+FH) for t in (-RIB/2,RIB/2)]))
        for a in np.arange(-90-1.5*S,-90+(max(ks)-0.5)*S-1e-6,S/4):
            add(C[l],wedge(RI-1.2,RI,a,a+S/4,z+GAP,z+GAP+FH)); add(C[l],wedge(RA,RA+1.2,a,a+S/4,z+GAP,z+GAP+FH))
    u=-(L-1)*MH-FT-BH                                           # Tischhöhe
    y=-RO-0.4; box=lambda x1,x2,y1,y2,z1,z2: add(G,np.array([(x,yy,z) for x in (x1,x2) for yy in (y1,y2) for z in (z1,z2)]))
    pr=lambda pts,w=30: add(G,np.array([(x,y-a,u+b) for x in (-w,w) for a,b in pts]))
    if VOR:                                                      # alte Rutsche: Kegelfläche, nur so breit wie das Loch
        ch=lambda r:u+15+RO-r; w1=HO+1.6; lo,hi=-90-w1,-90+w1; k=np.linspace(lo,hi,9); fe=HO-0.2
        for a,b in zip(k[:-1],k[1:]): add(G,wedge(50.3,RO,a,b,lambda r:ch(r)-3,ch)); add(G,wedge(48.2,50.3,a,b,u+36,u+BH-1)); add(G,wedge(73.71,RO,a,b,u+39,u+BH))
        for x in (lo,hi-1.2): add(G,wedge(50.3,RO,x,x+1.2,u+15,u+BH-0.4))
        add(G,wedge(73.71,RO,lo,-90-fe,u+15,u+BH)); add(G,wedge(73.71,RO,-90+fe,hi,u+15,u+BH)); box(-30,30,y-5.4,y,u,u+14); pr([(5,0),(15,0),(5,12)])
    else:                                                        # neue Rutsche: ebene Fläche bis auf den Schalenboden, senkrechte Wangen bei x = +-CW
        l=(CZ-2)/CS; add(G,np.array([(x,yy,z) for x in (-CW-1.2,CW+1.2) for yy,z in ((-44,u+CZ+(RO-44)*CS),(-RO-l,u+2),(-44,u-3),(-RO-l,u-3))]))
        for sg in (-1,1): add(G,np.array([(x,yy,z) for x in sorted((sg*CW,sg*(CW+1.2))) for yy in (-RO*math.cos(math.asin(CW/RO)),-44) for z in (u,u+BH-0.4)]))
        w=math.degrees(math.asin(CW/RO)); k=np.linspace(-90-w,-90+w,17)
        for a,b in zip(k[:-1],k[1:]): add(G,wedge(48.2,51.2,a,b,u+20,u+BH-1))
        for sg in (-1,1): box(*sorted((sg*(CW+1.6),sg*30)),-RO-l-0.4,-68,u,u+14)
    box(-30,30,y-46,y,u,u+1.6); box(-30,-28.6,y-46,y+4,u,u+17); box(28.6,30,y-46,y+4,u,u+17); box(-30,30,y-46,y-44.6,u,u+17)
    A.append('<mesh name="qdr" vertex="%s"/>'%' '.join(f'{x/1000:.6f}' for x in E.caplet(22,10,8).flatten())); B=[]
    for i,(f,k) in enumerate(items):
        fm,l,b,d=E.KINDS[k]; m=E.VOL[k]*1.2e-6
        q={'qdr':'type="mesh" mesh="qdr"','zyl':f'type="cylinder" size="{l/2000} {d/2000}"','ell':f'type="ellipsoid" size="{b/2000} {d/2000} {l/2000}"','kap':f'type="capsule" size="{b/2000} {(l-b)/2000}"'}[fm]
        B.append(f'<body name="p{i}" pos="{2+0.05*i} 2 0"><freejoint/><geom {q} mass="{m}" contype="2" conaffinity="3"/></body>')
    cars=''.join(f'<body name="car{l}"><joint name="j{l}" type="hinge" axis="0 0 1" armature="1000"/><geom type="sphere" size="0.001" mass="1" contype="0" conaffinity="0"/>{"".join(C[l])}</body>' for l in range(L))
    return mujoco.MjModel.from_xml_string(f'''<mujoco><option timestep="{DT}" gravity="0 0 -9.81" integrator="implicitfast" cone="elliptic" impratio="3"/><size memory="64M"/>
<default><geom friction="{mu} 0.003 0.0003" contype="1" conaffinity="2" condim="3" solref="0.002 1" solimp="0.95 0.99 0.0005" margin="0.0001"/></default><asset>{"".join(A)}</asset>
<worldbody>{"".join(G)}{cars}{"".join(B)}</worldbody></mujoco>''')
def trial(sc,L,seed,sehen=None):
    rng=np.random.default_rng(seed); items=E.plan(sc,rng); mu=float(os.environ.get('MU',0)) or rng.uniform(0.2,0.5); err=float(np.clip(rng.normal(0,0.4),-1.3,1.3)); m=model(items,mu,L); d=mujoco.MjData(m)
    N=len(items); J=[m.joint(f'j{l}').qposadr[0] for l in range(L)]; JV=[m.joint(f'j{l}').dofadr[0] for l in range(L)]; play=math.radians(0.055*S)
    a0=2.2*S; mot=math.radians(a0); ang=[mot]*L; T=[]; M=[]
    Q=[m.jnt_qposadr[m.body(f'p{i}').jntadr[0]] for i in range(N)]; D=[m.jnt_dofadr[m.body(f'p{i}').jntadr[0]] for i in range(N)]; park=set(range(N))
    def step(w=0.0,rec=False):
        nonlocal mot
        mot+=w*DT; soll=mot
        for l in range(L-1,-1,-1):                               # unterster Ring folgt dem Motor, jeder weitere mit Spiel
            neu=min(max(ang[l],soll-(play if L>1 and l<L-1 else 0)),soll); d.qpos[J[l]]=ang[l]; d.qvel[JV[l]]=(neu-ang[l])/DT; ang[l]=soll=neu
        for i in park: d.qpos[Q[i]:Q[i]+3]=(2+0.05*i,2,0); d.qvel[D[i]:D[i]+6]=0
        mujoco.mj_step(m,d)
        M.append(sum(d.qfrc_constraint[j] for j in JV)*1000)
        if rec: T.append(d.qfrc_constraint[JV[0]]*1000)
        if sehen: sehen(m,d)
    def run(t):
        for _ in range(int(t/DT)): step()
    def dreh(z,rec=False,v=V):
        z=math.radians(z); n=max(1,int(abs(z-mot)/math.radians(v)/DT)); w=(z-mot)/(n*DT)
        for _ in range(n): step(w,rec)
    a_=[i for i in range(N) if items[i][0]=='A']; b_=[i for i in range(N) if items[i][0]=='B']; rng.shuffle(a_); rng.shuffle(b_)
    for pair in zip(a_,b_):
        for i in pair:
            f,k=items[i]; fm,l,b,dd=E.KINDS[k]; aa=math.radians(-90+a0+(S if f=='B' else 0)); r=(RA+RI)/2; hl=max(l,b,dd)/2
            tr=np.array([-math.sin(aa),math.cos(aa),0]); ra=np.array([math.cos(aa),math.sin(aa),0])
            for _ in range(3000):
                q=rng.normal(size=4); q/=np.linalg.norm(q); R=np.zeros(9); mujoco.mju_quat2Mat(R,q); R=R.reshape(3,3)
                h=lambda v: sum(x/2*abs(R[:,j]@v) for j,x in enumerate((b,dd if fm in('ell','qdr') else b,l if fm!='zyl' else dd)))
                if 2*h(tr)<2*math.pi*RI*S/360+1.0 and 2*h(ra)<RA-RI-0.6: break
            else: return None
            park.discard(i); top=max([20]+[d.qpos[Q[j]+2]*1000 for j in range(N) if j not in park and j!=i])
            d.qpos[Q[i]:Q[i]+7]=[r*ra[0]/1000,r*ra[1]/1000,(top+2*hl+4)/1000,*q]; d.qvel[D[i]:D[i]+6]=0
        run(0.13)
    run(0.4)
    def spitze(i):
        fm,l,b,dd=E.KINDS[items[i][1]]; R=d.xmat[m.body(f'p{i}').id].reshape(3,3)[2]
        return d.qpos[Q[i]+2]*1000+((l-b)/2*abs(R[2])+b/2 if fm=='kap' else b/2*math.sqrt(max(0,1-R[2]**2))+dd/2*abs(R[2]) if fm=='zyl' else math.sqrt((b/2*R[0])**2+(dd/2*R[1])**2+(l/2*R[2])**2))
    hoehe=[round(float(max(spitze(i) for i in g)),1) for g in (a_,b_)]
    if max(hoehe)>FH+GAP: return dict(voll=1,hoehe=hoehe)       # Deckel ginge nicht zu: so würde man nicht füllen
    lage=lambda i:(math.hypot(*d.qpos[Q[i]:Q[i]+2])*1000,math.degrees(math.atan2(d.qpos[Q[i]+1],d.qpos[Q[i]])),d.qpos[Q[i]+2]*1000)
    out=lambda i: d.qpos[Q[i]+1]*1000<-RO-1                       # Mitte liegt vor dem Gehäuse, also in der Schale
    rest=lambda: [i for i in a_ if not out(i)]
    M.clear(); dreh(a0-1.1*S,True,11); x=np.array(T); x=x[len(x)//5:]; n=int(0.005/DT); x=x[:len(x)//n*n].reshape(-1,n).mean(1)
    dreh(err+0.35*S,v=11); dreh(err); 
    dm=lambda: float(abs(np.convolve(M,np.ones(40)/40,'valid')).max()) if len(M)>40 else 0.0      # Spitze, 20 ms gemittelt
    mfahrt=dm(); M.clear(); jig=-1; nach=len(rest())
    def ruck(n):                                                 # kurze schnelle Rucke: RV mm/s am Außenrand, in RT ms erreicht, RW mm weit
        nonlocal mot
        z0=mot
        for q in range(2*n):
            sg=-1 if q%2 else 1; vv=0.0; weg=0.0; dv=RKV/(RKT/1000/DT)
            while weg<RKW: vv=min(RKV,vv+dv); step(sg*vv/72); weg+=vv*DT
            while vv>1e-9: vv=max(0,vv-dv); step(sg*vv/72)
            run(0.03)
        dreh(math.degrees(z0))
    if RUCK and rest(): ruck(RUCK)
    for j in range(RUETT):
        dreh(err-0.05*S); 
        if not rest(): jig=j; break
        run(0.06); (RUCK and ruck(RUCK)); dreh(err+(AMP+(0.055*(L-1) if VOR else 0))*S); run(0.06)
    dreh(err-0.05*S); dreh(err); 
    if rest(): run(0.6)
    if not rest() and jig<0: jig=RUETT
    if not np.isfinite(d.qpos).all() or d.warning[mujoco.mjtWarning.mjWARN_BADQACC].number: return None
    R=rest(); klemmt=0
    if R:                                                        # Nimmt man die Schale leer: rutscht der Rest nach (lag nur auf dem Haufen) oder klemmt er?
        park|={i for i in range(N) if out(i)}; run(0.8); klemmt=len([i for i in R if not out(i)])
    return dict(mu=round(mu,3),err=round(err,2),n=len(a_),hoehe=hoehe,p95=round(float(np.percentile(abs(x),95)/2),2),mfahrt=round(mfahrt,1),mruett=round(dm(),1),nach=nach,jig=jig,rest=len(R),klemmt=klemmt,wo=[[items[i][1]]+[round(float(v),1) for v in lage(i)] for i in R],frueh=int(sum(lage(i)[2]<-FT-3 for i in b_)))
if __name__=='__main__':
    sc,L,n,s0=sys.argv[1],*map(int,sys.argv[2:5])
    for i in range(n): print(json.dumps(dict(sc=sc,ring=L,seed=s0+i,r=trial(sc,L,s0+i))),flush=True)
