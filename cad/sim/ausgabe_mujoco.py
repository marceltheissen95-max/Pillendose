import os
os.environ.setdefault('MUJOCO_GL','egl')
import mujoco, numpy as np, pickle, math, sys, json
S=360/29; FRONT=-90
MU=float(sys.argv[1]) if len(sys.argv)>1 else 0.35
NPRESS=int(sys.argv[2]) if len(sys.argv)>2 else 4
SEED=int(sys.argv[3]) if len(sys.argv)>3 else 1
KIND=sys.argv[4] if len(sys.argv)>4 else 'mix'
RW=float(os.environ.get('RW','100')); RIN=float(os.environ.get('RIN','62')); ZT=16+4.5+float(os.environ.get('POCKET','45'))+1
H=pickle.load(open('/tmp/pill/'+os.environ.get('HULLS','hulls3n')+'.pkl','rb'))
sc=0.001
assets=[];geoms_static=[];geoms_car=[]
for n,parts in H.items():
    for i,v in enumerate(parts):
        nm=f"{n}{i}"
        vs=" ".join(f"{x*sc:.6f}" for x in v.flatten())
        assets.append(f'<mesh name="{nm}" vertex="{vs}"/>')
        g=f'<geom type="mesh" mesh="{nm}" rgba="{ {"trog":".6 .6 .65 1","sockel":".5 .5 .55 1","tray":".3 .5 .8 1","carousel":".95 .5 .15 1","lid":".8 .9 1 .2"}[n]}"/>'
        (geoms_car if n=='carousel' else geoms_static).append(g)
rng=np.random.default_rng(SEED)
pills=[]; bodies=[]; spawn={}
def zc(r): return 16+4.5+(100-r)
for k in range(1,NPRESS+1):
    a=FRONT+k*S
    kinds={'mix':['cap00','tab','tab','ball','ball'],'voll':['cap00']*6,'k2':['cap00']*2,'k3':['cap00']*3,'k4':['cap00']*4,'tab8':['tab']*8,'mix2':['cap00','cap00','tab','tab','ball','ball','tab']}[KIND]
    for j,kd in enumerate(kinds):
        r=rng.uniform(RIN+(RW-RIN)*0.35,RW-5); aa=a+rng.uniform(-1.5,1.5); z=ZT-4.5
        w=2*math.pi*r*(S-1)/360-1       # lichte Fachbreite
        L={'cap00':23.3,'tab':9,'ball':7}[kd]
        # zufällige Lage, Kapsel so gekippt, dass sie von oben ins Fach passt
        while True:
            q=rng.normal(size=4); q/=np.linalg.norm(q)
            Rm=np.zeros(9); mujoco.mju_quat2Mat(Rm,q); ax=Rm.reshape(3,3)[:,2]
            tanv=np.array([-math.sin(math.radians(aa)),math.cos(math.radians(aa)),0])
            if kd!='cap00' or abs(ax@tanv)*(L-8.5)+8.5<w: break
        x,y=r*math.cos(math.radians(aa)),r*math.sin(math.radians(aa))
        nm=f"p{k}_{j}"; pills.append((nm,k,kd))
        if kd=='cap00': g=f'<geom type="capsule" size="{4.25*sc} {7.4*sc}" mass="0.0009" rgba=".9 .2 .2 1"/>'
        elif kd=='tab': g=f'<geom type="cylinder" size="{4.5*sc} {1.75*sc}" mass="0.00035" rgba="1 1 1 1"/>'
        else: g=f'<geom type="ellipsoid" size="{3.5*sc} {3.5*sc} {2.8*sc}" mass="0.0002" rgba=".9 .8 .2 1"/>'
        spawn[nm]=([x*sc,y*sc,z*sc],q)
        bodies.append(f'<body name="{nm}" pos="{2+0.03*len(bodies)} 2 0.01"><freejoint/>{g}</body>')
xml=f'''<mujoco><option timestep="0.0002" gravity="0 0 -9.81" integrator="implicitfast" cone="elliptic" impratio="5"/>
<default><geom friction="{MU} 0.005 0.0005" condim="3" solref="0.002 1" solimp="0.95 0.99 0.0005" margin="0.0001"/></default>
<asset>{"".join(assets)}</asset>
<worldbody><geom type="plane" size="1 1 .01" rgba=".9 .9 .9 1"/>{"".join(geoms_static)}
<body name="car" mocap="true">{"".join(geoms_car)}</body>
{"".join(bodies)}</worldbody></mujoco>'''
open('/tmp/pill/model.xml','w').write(xml)
m=mujoco.MjModel.from_xml_string(xml); d=mujoco.MjData(m)
# Blindfach-Kollisionen der Hüllen untereinander ausschließen (statisch vs mocap egal)
car=m.body('car').id
def setrot(deg):
    th=math.radians(deg); d.mocap_quat[0]=[math.cos(th/2),0,0,math.sin(th/2)]
TR=os.environ.get('TRACE')
tt=[0]
def run(t):
    for i in range(int(t/m.opt.timestep)):
        mujoco.mj_step(m,d); tt[0]+=1
        if TR and tt[0]%250==0:
            p=d.body(TR).xpos/sc; print(f"t={tt[0]*m.opt.timestep:.2f} r={math.hypot(p[0],p[1]):.1f} a={math.degrees(math.atan2(p[1],p[0])):.1f} z={p[2]:.1f} v={np.linalg.norm(d.body(TR).cvel[3:]):.2f}")
def where(nm):
    p=d.body(nm).xpos/sc; r=math.hypot(p[0],p[1]); a=math.degrees(math.atan2(p[1],p[0]))
    if p[0]>0.5/sc: return 'Schale'
    if r>RW+3.5 and abs(a+90)<25 and p[2]<30: return 'Schale'
    if r>RW+0.5 and abs(a+90)<15: return 'Rutsche'
    if RW-5<r<RW+0.5 and abs(a+90)<8 and p[2]>14: return 'Fenster'
    if RIN-2<r<RW+0.5 and p[2]>14: return 'Fach'
    if p[2]<12: return 'Tisch'
    return f'weg({r:.0f},{a:.0f},{p[2]:.0f})'
setrot(0)
for nm,k,kd in pills:      # einzeln einfüllen
    jid=m.body(nm).jntadr[0]; qa=m.jnt_qposadr[jid]; va=m.jnt_dofadr[jid]
    p,q=spawn[nm]; d.qpos[qa:qa+3]=p; d.qpos[qa+3:qa+7]=q; d.qvel[va:va+6]=0
    run(0.35)
run(0.5)
def fachnr(nm):
    p=d.body(nm).xpos; a=math.degrees(math.atan2(p[1],p[0])); return round((a-FRONT)/S)
bad_fill=[nm for nm,k,kd in pills if fachnr(nm)!=k or where(nm)!='Fach']
print('Füllfehler:',bad_fill,flush=True)
rot=0; log=[]
REN=os.environ.get('REN')
if REN:
    rd=mujoco.Renderer(m,480,640)
    def snap(tag):
        for cam,(az,el,dist,la) in {'top':(90,-89,0.16,(0,-0.085,0.05)),'front':(90,-25,0.22,(0,-0.09,0.04)),'side':(0,-15,0.2,(0,-0.1,0.04)),'zoom':(90,-20,0.07,(0,-0.1,0.035)),'zoomside':(180,-10,0.08,(0,-0.1,0.035)),'fach':(90,-70,0.11,(0,-0.085,0.045)),'schräg':(60,-30,0.2,(0,-0.11,0.03))}.items():
            c=mujoco.MjvCamera(); c.azimuth=az; c.elevation=el; c.distance=dist; c.lookat[:]=la
            rd.update_scene(d,camera=c); import PIL.Image as I; I.fromarray(rd.render()).save(f'/tmp/pill/f_{tag}_{cam}.png')
    snap('0')
frames=[]
MOTOR=int(os.environ.get('MOTOR','0')); JIG=int(os.environ.get('JIG','0')); JIGA=float(os.environ.get('JIGA','5'))
def drehen(ziel,v=10.0):
    global rot
    n=max(1,int(abs(ziel-rot)/v/0.005)); d0=(ziel-rot)/n
    for i in range(n): rot+=d0; setrot(rot); run(0.005)
for press in range(1,NPRESS+1):
    # M4: Drücken: Rad folgt der Klinke bis 14,2°, Loslassen: Rastung zieht auf 12,41° zurück
    if MOTOR:   # E1: Schrittmotor, 10 Grad/s, ohne Überschwingen
        drehen(-press*S)
    else:
        for i in range(70): rot-= (S+1.79)/70; setrot(rot); run(0.005)
        for i in range(10): rot+= 1.79/10; setrot(rot); run(0.005)
    rot=-press*S; setrot(rot)
    if REN and press==1:
        for i,tq in enumerate([0.1,0.15,0.25,1.15]): run(tq); snap(f'1m{i}')
    else: run(1.5)
    for _ in range(JIG if MOTOR else 0):   # E1: rütteln, nur rückwärts (dort ist nur das schon geleerte Fach)
        drehen(-press*S+JIGA); drehen(-press*S)
    if MOTOR and JIG: run(0.5)
    if REN: snap(str(press))
    st={}
    for nm,k,kd in pills: st[nm]=where(nm)
    out=[(nm,kd) for nm,k,kd in pills if k==press]
    log.append({'druck':press,'fach':press,'in_schale':sum(st[nm]=='Schale' for nm,_ in out),'von':len(out),
                'zustand':{nm+':'+kd:st[nm] for nm,kd in out},
                'falsche_fächer_in_schale':[nm for nm,k,kd in pills if k>press and st[nm]=='Schale']})
    for nm,k,kd in pills:
        if k==press and kd=='cap00':
            p=d.body(nm).xpos/sc; R=d.body(nm).xmat.reshape(3,3); ax=R[:,2]; a=math.atan2(p[1],p[0])
            rad=np.array([math.cos(a),math.sin(a),0]); tan=np.array([-math.sin(a),math.cos(a),0])
            print(f"  Kapsel Fach {k}: {st[nm]} r={math.hypot(p[0],p[1]):.1f} z={p[2]:.1f} Winkel zur Fachmitte {math.degrees(a)-(-90):.1f}°, Achse radial {abs(ax@rad):.2f} tangential {abs(ax@tan):.2f} senkrecht {abs(ax[2]):.2f}",flush=True)
    # Schale leeren (Nutzer nimmt die Tabletten heraus)
    for idx,(nm,k,kd) in enumerate(pills):
        if st[nm] in ('Schale','Tisch'):
            jid=m.body(nm).jntadr[0]; qa=m.jnt_qposadr[jid]; va=m.jnt_dofadr[jid]
            d.qpos[qa:qa+3]=[1.0+0.03*idx,1.0,0.01]; d.qvel[va:va+6]=0
    

tot=sum(x['in_schale'] for x in log)
for x in log: x['zustand']={k:v for k,v in x['zustand'].items() if k.split(':')[0] not in bad_fill}; n=sum(x['von'] for x in log)-len(bad_fill)
bad=[ (x['druck'],k,v) for x in log for k,v in x['zustand'].items() if v!='Schale']
wrong=set(w for x in log for w in x['falsche_fächer_in_schale'])
print(f"mu={MU} seed={SEED} {KIND}: {tot}/{n} in der Schale; Rest {bad}; zu früh: {sorted(wrong)}",flush=True)
