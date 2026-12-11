import trimesh, numpy as np, math, sys
sys.path.insert(0,'/tmp/mech')
from sim import *
from shapely.geometry import Polygon
from shapely.ops import unary_union
import manifold3d as m3
def section(n,z):
    t=trimesh.load(f'/tmp/ip/{n}.stl'); M=m3.Manifold(m3.Mesh(vert_properties=np.array(t.vertices,dtype=np.float32), tri_verts=np.array(t.faces,dtype=np.uint32)))
    g=Polygon()
    for loop in M.slice(z).to_polygons():
        q=Polygon([(-x,y) for x,y in loop]).buffer(0); g=g.symmetric_difference(q)
    return g
pw,anchor,L=pawl(); W=wheel_poly()
tr=forward(pw,W,0,STROKE); rend=tr[-1][1]
Wr=affinity.rotate(W,rend,origin=(0,0))
worst=0
for z in [16-7.4,16-4,16-1.2]:
    fix=unary_union([section('sockel',z),section('trog',z)])
    for dy in np.arange(STROKE,-1e-9,-0.2):
        g=affinity.translate(pw,0,dy); a=(anchor[0],anchor[1]+dy)
        phi=0
        if Wr.intersection(g).area>2e-3:
            for k in range(1,400):
                if Wr.intersection(affinity.rotate(g,k*0.05,origin=a)).area<2e-3: phi=k*0.05; break
        gd=affinity.rotate(g,phi,origin=a)
        ov=gd.intersection(fix).area
        worst=max(worst,ov)
        if ov>0.01: print(f"z={z} dy={dy:.1f} phi={phi:.2f} Überdeckung {ov:.2f} mm² bei {gd.intersection(fix).bounds}")
    # Freiraum neben der Zunge bei voller Auslenkung
print("max Überdeckung", worst)
