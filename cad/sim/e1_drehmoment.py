# Drehmoment am Fächerring: 3 gefüllte Fächer (Rippen schieben die Tabletten über Kegel und Wand), Mittel und Spitze je Fach (abseits vom Fenster)
#   python3 e1_drehmoment.py <Szenario> <Anzahl> <Seed> <Reibwert>
import sys,json,math,numpy as np,mujoco
import e1_massentest as E
def lauf(sc,seed,mu):
    rng=np.random.default_rng(seed); one=[k for f,k in E.plan(sc,rng) if f=='A']; items=[(f,k) for f in (0,1,2) for k in one]
    m=E.model(items,mu); d=mujoco.MjData(m); N=len(items); jq=m.joint('j').qposadr[0]; jv=m.joint('j').dofadr[0]
    Q=[m.jnt_qposadr[m.body(f'p{i}').jntadr[0]] for i in range(N)]; D=[m.jnt_dofadr[m.body(f'p{i}').jntadr[0]] for i in range(N)]; park=set(range(N)); a0=math.radians(3.3*E.S); st=[a0,0.0]; T=[]
    def step(rec=False):
        for i in park: d.qpos[Q[i]:Q[i]+3]=(2+0.05*i,2,0); d.qvel[D[i]:D[i]+6]=0
        d.qpos[jq]=st[0]; d.qvel[jv]=st[1]; mujoco.mj_step(m,d); st[0]+=st[1]*E.DT
        if rec: T.append(-math.copysign(1,st[1])*d.qfrc_constraint[jv]*1000)
    L=[rng.permutation(len(one)) for _ in range(3)]
    for t in range(len(one)):
        for f in range(3):
            i=f*len(one)+int(L[f][t]); a=math.radians(-90+3.3*E.S+(f-1)*E.S); k=items[i][1]; hl=max(E.KINDS[k][1],E.KINDS[k][2])/2; r=(E.RW+E.RIN)/2; park.discard(i)
            tilt=rng.uniform(-0.4,0.4); ax=np.array([math.sin(tilt)*math.cos(a),math.sin(tilt)*math.sin(a),math.cos(tilt)]); q=np.zeros(4); mujoco.mju_quatZ2Vec(q,ax)
            d.qpos[Q[i]:Q[i]+7]=[r*math.cos(a)/1000,r*math.sin(a)/1000,(E.ZT-hl-1)/1000,*q]; d.qvel[D[i]:D[i]+6]=0
        for _ in range(int(0.12/E.DT)): step()
    for _ in range(int(0.4/E.DT)): step()
    st[1]=-math.radians(11)
    for _ in range(int(1.2*E.S/11/E.DT)): step(True)
    T=np.array(T); n=int(0.005/E.DT); T=T[:len(T)//n*n].reshape(-1,n).mean(1); g=sum(E.VOL[k] for k in one)*1.2e-3
    mid=T[len(T)//5:]; return dict(sc=sc,seed=seed,mu=mu,gramm=round(g,2),mittel=round(float(mid.mean()/3),3),p95=round(float(np.percentile(mid,95)/3),3),kurve=[round(float(x),2) for x in mid[::4]/3])
if __name__=='__main__':
    for i in range(int(sys.argv[2])): print(json.dumps(lauf(sys.argv[1],int(sys.argv[3])+i,float(sys.argv[4]))),flush=True)
