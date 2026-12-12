import sys; sys.path.insert(0,'/tmp/mech')
from sim import *
import trimesh, manifold3d as m3
from shapely.ops import unary_union
def section(n,z):
    t=trimesh.load(f'/tmp/ips/{n}.stl'); M=m3.Manifold(m3.Mesh(vert_properties=np.array(t.vertices,dtype=np.float32), tri_verts=np.array(t.faces,dtype=np.uint32)))
    g=Polygon()
    for loop in M.slice(z).to_polygons(): g=g.symmetric_difference(Polygon([(-x,y) for x,y in loop]).buffer(0))
    return g
FIX={z:unary_union([section('sockel',z),section('trog',z)]) for z in [16-7.4,16-4,16-1.2]}
random.seed(7); res=[]; space_hits=0
for i in range(100):
    mrg=MRG+random.uniform(-0.6,0.6); dx=random.uniform(-0.25,0.25); dyo=random.uniform(-0.25,0.25)
    err=[random.uniform(-0.15,0.15) for _ in range(N)]; dr=random.uniform(-0.25,0.15)
    pw,anchor,L=pawl(mrg,dx,dyo); W=wheel_poly(dr,err)
    stroke=STROKE+random.uniform(-0.3,0.0)
    tr=forward(pw,W,0,stroke,0.1); rend=tr[-1][1]
    half=next((dy for dy,r in tr if r>S/2),None)
    Wr=affinity.rotate(W,rend,origin=(0,0)); dmax=0
    for dy in np.arange(stroke,-1e-9,-0.25):
        g=affinity.translate(pw,0,dy); a=(anchor[0],anchor[1]+dy); phi=0
        if Wr.intersection(g).area>2e-3:
            best=None
            for sgn in (1,-1):
                for k in range(1,400):
                    if Wr.intersection(affinity.rotate(g,sgn*k*0.05,origin=a)).area<2e-3:
                        if best is None or k*0.05<abs(best): best=sgn*k*0.05
                        break
            phi=best
        dmax=max(dmax,abs(math.radians(phi))*L)
        gd=affinity.rotate(g,phi,origin=a)
        if any(gd.intersection(f).area>0.01 for f in FIX.values()): space_hits+=1
    res.append((rend,half or 99,dmax))
R=np.array(res)
print(f"100 Varianten: Rad bei Hubende {R[:,0].min():.2f}..{R[:,0].max():.2f}° (nötig {S/2:.2f}..{1.5*S:.2f}); Spitze überschritten ab {R[:,1].min():.2f}..{R[:,1].max():.2f} mm; Zungen-Auslenkung {R[:,2].min():.2f}..{R[:,2].max():.2f} mm; Fehlschaltungen {sum(1 for a,b,c in res if not (S/2<a<1.5*S))}; Klinke stößt an Sockel/Trog: {space_hits}")
