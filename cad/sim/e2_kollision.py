# Pillendose E2: Schnittvolumen je Teilepaar in Einbaulage. Aufruf: python3 e2_kollision.py 0 21.5 (Schritte)
import subprocess,sys,trimesh,os
from concurrent.futures import ThreadPoolExecutor
S=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','pillendose-e2.scad')
D={'sockel':'sockel();','motor':'motor();','ritzel':'ritzel_i();','platte':'platte();','auffang':'auffang();','schale1':'translate([0,0,BH]) schale();','schale2':'translate([0,0,BH+MH]) schale();','deckel':'translate([0,0,BH+2*MH]) deckel();'}
def dyn(s): return {f'treiber@{s}':f'rot({s}) treiber();',f'clipT@{s}':f'rot({s}) translate([0,0,TR_T]) clip(CL_A);',f'ring1@{s}':f'translate([0,0,BH]) rot({s}) ring();',f'clip1@{s}':f'translate([0,0,BH]) rot({s}) translate([0,0,RT]) clip(CL_R);',f'ring2@{s}':f'translate([0,0,BH+MH]) rot(st(2,{s})) ring();',f'clip2@{s}':f'translate([0,0,BH+MH]) rot(st(2,{s})) translate([0,0,RT]) clip(CL_R);'}
def vol(p):
    a,b,ca,cb=p; f='/tmp/e2_k_'+(a+'_'+b).replace('@','-')
    open(f+'.scad','w').write(f'use <{S}>\nP="x";include <{S}>\nP="x";\nintersection(){{ {ca} {cb} }}')
    os.path.exists(f+'.stl') and os.remove(f+'.stl')
    subprocess.run(['openscad','-o',f+'.stl',f+'.scad'],capture_output=True)
    try: m=trimesh.load(f+'.stl'); return a,b,round(float(m.volume),2),m.bounds.round(1).tolist()
    except Exception: return a,b,0,None
J=[]
st=list(D.items())
for i in range(len(st)):
    for j in range(i): J.append((st[i][0],st[j][0],st[i][1],st[j][1]))
for s in map(float,sys.argv[1:]):
    d=dyn(s); L=list(d.items())
    for i,(k,c) in enumerate(L):
        for n,e in st: J.append((k,n,c,e))
        for k2,c2 in L[:i]: J.append((k,k2,c,c2))
with ThreadPoolExecutor(4) as ex:
    for r in ex.map(vol,J):
        if r[2]>0.02: print(r)
