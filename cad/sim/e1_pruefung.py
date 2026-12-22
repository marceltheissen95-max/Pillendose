# Pillendose E1: Kollisionen, Verzahnung über eine Zahnteilung, Montagewege, Körperzahl
#   1. cad/sim/teile_einbaulage_e1.sh   2. python3 cad/sim/e1_pruefung.py
import trimesh, manifold3d as m3, numpy as np, os
D=os.environ.get('E1TMP','/tmp/e1')
T={}; C={}
def G(n):
    if n not in C:
        t=trimesh.load(f'{D}/{n}.stl'); T[n]=t
        C[n]=m3.Manifold(m3.Mesh(vert_properties=np.array(t.vertices,dtype=np.float32), tri_verts=np.array(t.faces,dtype=np.uint32)))
    return C[n]
def bb(M):
    b=M.bounding_box(); return ' '.join(f'{x:.1f}' for x in b)
print('--- Körper'); 
for n in ['sockel','trog','carousel','lid','tray','napf','turm','ritzel','box','cover']:
    M=G(n); print(f'{n:9s} wasserdicht={T[n].is_watertight} Körper={len(M.decompose())} Vol={M.volume()/1000:.1f} cm3 Box={bb(M)}')
print('--- Kollisionen in Einbaulage (> 0,5 mm3)')
names=['sockel','trog','carousel','lid','tray','napf','turm','ritzel','box','cover','motor','treiber','rp','plug','cable']
bad=0
def chk(a,b,A,B,tag=''):
    global bad
    I=A^B; v=I.volume()
    if v>0.5: bad+=1; print(f'{a:9s} {b:9s} {tag} {v:8.2f} mm3  {bb(I)}')
for i,a in enumerate(names):
    for b in names[i+1:]: chk(a,b,G(a),G(b))
for a in ['sockel','trog','turm','box','motor','treiber','plug','cable','lid','cover']:
    for r in ['napf_r','carousel_r']: chk(a,r,G(a),G(r))
print('Treffer:',bad)
print('--- Verzahnung: Ritzel 12 Z / Napf 72 Z über eine Teilung, Flankenspiel')
R=G('ritzel'); N=G('napf')
def rit(a): return R.translate([-45,0,0]).rotate([0,0,a]).translate([45,0,0])
for k in range(8):
    p=k*30/8; v=(rit(p)^N.rotate([0,0,p/6])).volume()
    lo=[]
    for s in (1,-1):
        d=0
        while d<3 and (rit(p+s*d)^N.rotate([0,0,p/6])).volume()<0.02: d+=0.1
        lo.append(d)
    print(f'Ritzel {p:5.2f}° Überdeckung {v:.3f} mm3, frei +{lo[0]:.1f}°/-{lo[1]:.1f}° (Napf {sum(lo)/6:.2f}° Spiel)')
print('--- Montage von oben (Weg in 0,5-mm-Schritten)')
steps=[('motor',30,['sockel']),('ritzel',30,['sockel','motor']),('turm',75,['sockel','motor','ritzel','treiber']),
 ('trog',50,['sockel','motor','turm','ritzel','cable']),('napf',90,['sockel','turm','ritzel','trog','motor']),('carousel',60,['trog','napf','turm']),
 ('box',50,['turm','napf','carousel','trog']),('cover',30,['box','rp']),('lid',30,['trog','box','cover','carousel']),('tray',60,['sockel','trog','lid'])]
for mv,d0,fx in steps:
    for f in fx:
        h=[]
        for s in np.arange(d0,-0.01,-0.5):
            I=G(mv).translate([0,0,float(s)])^G(f); v=I.volume()
            if v>0.05: h.append((float(s),v,bb(I)))
        if h: print(f'{mv} gegen {f}: Abstand {h[0][0]}..{h[-1][0]} mm, max {max(x[1] for x in h):.1f} mm3 bei {max(h,key=lambda x:x[1])[2]}')
    print(f'{mv}: geprüft')
