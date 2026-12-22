# Konzeptprüfung Ø 15 cm: Fächer mit mitdrehender Außenwand auf flachem, festem Boden mit Loch vorne (statt Kegel + Wandfenster)
#   python3 e15_konzept.py <Szenario> <Anzahl> <Seed>    Umgebung: RIN Innenradius, SEKT Fächer, SCHACHT Länge des Schachts unter dem Loch
#   (= leeres Fach des unteren Rings, durch das der obere Ring ausgibt), H Fachhöhe, NEIG Trichterneigung
# Ergebnis je Versuch: Füllhöhe (höchster Punkt), Drehmoment je gefülltem Fach, Rest nach 5x Rütteln, zu früh gefallene Tabletten
import os,sys,json,math,numpy as np,mujoco
os.environ.setdefault('RW','71.5'); os.environ.setdefault('RIN','50')
import e1_massentest as E
from e1_massentest import ring,P
S=E.S; RW=E.RW; RIN=E.RIN; RIB=0.86; H=float(os.environ.get('H','140')); SCH=float(os.environ.get('SCHACHT','0')); DT=E.DT; F0=100.0     # Boden bei z = 100
hw=lambda r: S/2-(RIB/2)/(math.pi*r/180)           # halber Öffnungswinkel wie das Fach
def model(items,mu):
    A=[];G=[];C=[]
    def add(L,v):
        n=f'm{len(A)}'; A.append(f'<mesh name="{n}" vertex="{" ".join(f"{x/1000:.6f}" for x in v.flatten())}"/>'); L.append(f'<geom type="mesh" mesh="{n}"/>')
    W=hw(RW); t0=lambda r:F0; b0=lambda r:F0-2
    for sg in (-1,1):                                            # Boden links und rechts vom Loch
        e=np.arange(W,62+S,3.0)
        for a,b in zip(e[:-1],e[1:]): add(G,ring(RIN-2,RW+1.5,*sorted((-90+sg*a,-90+sg*b)),b0,t0))
    lo=F0-2-SCH; g=1.0                                           # Schacht: Fachquerschnitt + 1 mm Luft außen
    if SCH:
        for sg in (-1,1): add(G,ring(RIN-3,RW+3,*sorted((-90+sg*(W),-90+sg*(W+1.5))),lambda r:lo,b0))
        for a in np.linspace(-90-W-1.5,-90+W,6): 
            add(G,ring(RW+0.6,RW+2,a,a+(2*W+1.5)/5,lambda r:lo,b0)); add(G,ring(RIN-2,RIN-0.6,a,a+(2*W+1.5)/5,lambda r:lo,b0))
    for k in range(-1,4):                                        # Rippen; A bei k=0..1 (Gelenkwinkel 0 = vor dem Loch)
        a=math.radians(-90+(k-0.5)*S); ca,sa=math.cos(a),math.sin(a)
        add(C,np.array([(r*ca-t*sa,r*sa+t*ca,z) for r in (RIN-0.6,RW+0.6) for z in (F0+0.6,F0+H) for t in (-RIB/2,RIB/2)]))
    for a in np.arange(-90-1.5*S,-90+2.5*S-1e-6,S/4):
        add(C,ring(RIN-1.2,RIN,a,a+S/4,lambda r:F0+0.6,lambda r:F0+H)); add(C,ring(RW,RW+1.2,a,a+S/4,lambda r:F0+0.6,lambda r:F0+H))
    A.append('<mesh name="qdr" vertex="%s"/>'%' '.join(f'{x/1000:.6f}' for x in E.caplet(22,10,8).flatten())); B=[]
    for i,(f,k) in enumerate(items):
        fm,L,b,d=E.KINDS[k]; m=E.VOL[k]*1.2e-6
        q={'qdr':'type="mesh" mesh="qdr"','zyl':f'type="cylinder" size="{L/2000} {d/2000}"','ell':f'type="ellipsoid" size="{b/2000} {d/2000} {L/2000}"','kap':f'type="capsule" size="{b/2000} {(L-b)/2000}"'}[fm]
        B.append(f'<body name="p{i}" pos="{2+0.05*i} 2 0"><freejoint/><geom {q} mass="{m}"/></body>')
    return mujoco.MjModel.from_xml_string(f'''<mujoco><option timestep="{DT}" gravity="0 0 -9.81" integrator="implicitfast" cone="elliptic" impratio="3"/><size memory="64M"/>
<default><geom friction="{mu} 0.003 0.0003" condim="3" solref="0.002 1" solimp="0.95 0.99 0.0005" margin="0.0001"/></default><asset>{"".join(A)}</asset>
<worldbody>{"".join(G)}<body name="car"><joint name="j" type="hinge" axis="0 0 1" armature="1000"/><geom type="sphere" size="0.001" mass="1" contype="0" conaffinity="0"/>{"".join(C)}</body>{"".join(B)}</worldbody></mujoco>''')
def trial(sc,seed):
    rng=np.random.default_rng(seed); items=E.plan(sc,rng); mu=float(os.environ.get('MU',0)) or rng.uniform(0.2,0.5); err=float(np.clip(rng.normal(0,0.4),-1.3,1.3)); m=model(items,mu); d=mujoco.MjData(m)
    N=len(items); jq=m.joint('j').qposadr[0]; jv=m.joint('j').dofadr[0]; a0=2.2*S; st=[math.radians(a0),0.0]
    Q=[m.jnt_qposadr[m.body(f'p{i}').jntadr[0]] for i in range(N)]; D=[m.jnt_dofadr[m.body(f'p{i}').jntadr[0]] for i in range(N)]; park=set(range(N)); T=[]
    def run(t,rec=False):
        for _ in range(int(t/DT)):
            for i in park: d.qpos[Q[i]:Q[i]+3]=(2+0.05*i,2,0); d.qvel[D[i]:D[i]+6]=0
            d.qpos[jq]=st[0]; d.qvel[jv]=st[1]; mujoco.mj_step(m,d); st[0]+=st[1]*DT
            if rec: T.append(d.qfrc_constraint[jv]*1000)
    def dreh(z,rec=False,v=11):
        z=math.radians(z); t=abs(z-st[0])/math.radians(v); st[1]=(z-st[0])/(max(1,int(t/DT))*DT); run(t+1e-9,rec); st[1]=0; st[0]=z
    a_=[i for i in range(N) if items[i][0]=='A']; b_=[i for i in range(N) if items[i][0]=='B']; rng.shuffle(a_); rng.shuffle(b_)
    for pair in zip(a_,b_):
        for i in pair:
            f,k=items[i]; fm,L,b,dd=E.KINDS[k]; aa=math.radians(-90+a0+(S if f=='B' else 0)); r=(RW+RIN)/2; hl=max(L,b,dd)/2
            tr=np.array([-math.sin(aa),math.cos(aa),0]); ra=np.array([math.cos(aa),math.sin(aa),0]); n=max(2*math.pi*r*S/360-RIB,1)
            for _ in range(3000):                                # zufällige Lage, die durch die Öffnung passt
                q=rng.normal(size=4); q/=np.linalg.norm(q); R=np.zeros(9); mujoco.mju_quat2Mat(R,q); R=R.reshape(3,3)
                h=lambda v: sum(x/2*abs(R[:,j]@v) for j,x in enumerate((b,dd if fm in('ell','qdr') else b,L if fm!='zyl' else dd)))
                if 2*h(tr)<2*math.pi*RIN*S/360+1.0 and 2*h(ra)<RW-RIN-0.6: break
            else: return None
            park.discard(i); top=max([F0+20]+[d.qpos[Q[j]+2]*1000 for j in range(N) if j not in park and j!=i])
            d.qpos[Q[i]:Q[i]+7]=[r*ra[0]/1000,r*ra[1]/1000,(top+2*hl+4)/1000,*q]; d.qvel[D[i]:D[i]+6]=0
        run(0.13)
    run(0.4)
    def spitze(i):
        fm,L,b,dd=E.KINDS[items[i][1]]; R=d.xmat[m.body(f'p{i}').id].reshape(3,3)[2]
        return d.qpos[Q[i]+2]*1000-F0+((L-b)/2*abs(R[2])+b/2 if fm=='kap' else b/2*math.sqrt(max(0,1-R[2]**2))+dd/2*abs(R[2]) if fm=='zyl' else math.sqrt((b/2*R[0])**2+(dd/2*R[1])**2+(L/2*R[2])**2))
    hoehe=[round(float(max(spitze(i) for i in g)),1) for g in (a_,b_)]
    dreh(a0-1.1*S,True); x=np.array(T); x=x[len(x)//5:]; n=int(0.005/DT); x=x[:len(x)//n*n].reshape(-1,n).mean(1)
    dreh(err); run(0.06); dreh(err-0.8); run(0.06)
    out=lambda i: d.qpos[Q[i]+2]*1000<F0-2-SCH-3
    rest=lambda: [i for i in a_ if not out(i)]
    run(0.15); jig=0 if not rest() else -1
    for j in range(5):
        if jig>=0: break
        dreh(err+8); run(0.06); dreh(err-0.8); run(0.06)
        if not rest(): jig=j+1
    if rest(): run(0.6)
    R=rest(); 
    return dict(mu=round(mu,3),err=round(err,2),n=len(a_),hoehe=hoehe,moment=round(float(abs(x.mean())/2),2),p95=round(float(np.percentile(abs(x),95)/2),2),jig=jig,rest=len(R),wo=[[items[i][1]]+[round(float(v),1) for v in (math.hypot(*d.qpos[Q[i]:Q[i]+2])*1000,math.degrees(math.atan2(d.qpos[Q[i]+1],d.qpos[Q[i]])),d.qpos[Q[i]+2]*1000-F0)] for i in R],frueh=int(sum(out(i) for i in b_)))
if __name__=='__main__':
    for i in range(int(sys.argv[2])): print(json.dumps(dict(sc=sys.argv[1],seed=int(sys.argv[3])+i,r=trial(sys.argv[1],int(sys.argv[3])+i))),flush=True)
