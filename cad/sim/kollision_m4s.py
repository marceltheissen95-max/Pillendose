import trimesh, manifold3d as m3, numpy as np
def L(n):
    t=trimesh.load(f'/tmp/ips/{n}.stl'); return m3.Manifold(m3.Mesh(vert_properties=np.array(t.vertices,dtype=np.float32), tri_verts=np.array(t.faces,dtype=np.uint32)))
names=['sockel','trog','carousel','carousel_r','lid','tray','napf','napf_r','box','cover','wheel','plunger','slider','slider_p','wheel_p','cap']
M={n:L(n) for n in names}
pairs=[('sockel','trog'),('sockel','wheel'),('sockel','plunger'),('sockel','slider'),('sockel','slider_p'),('trog','wheel'),('trog','slider'),('trog','slider_p'),('trog','plunger'),
('trog','carousel'),('trog','carousel_r'),('carousel','lid'),('trog','lid'),('sockel','tray'),('trog','tray'),('trog','napf'),('trog','napf_r'),('carousel','napf'),('carousel_r','napf_r'),('napf','box'),('napf_r','box'),('napf','lid'),('carousel','box'),('lid','box'),('box','cover'),('lid','cover'),('napf','cover'),('trog','box'),('carousel','cover'),
('tray','slider'),('tray','slider_p'),('wheel','slider'),('wheel','plunger'),('carousel','wheel'),('slider','plunger'),('sockel','lid'),('wheel_p','sockel'),('wheel_p','trog'),('napf','wheel'),('cap','lid'),('cap','napf'),('cap','carousel'),('napf','slider'),('napf','plunger')]
for a,b in pairs:
    v=(M[a]^M[b]).volume()
    print(f'{a:10s} {b:10s} {v:8.2f} mm3', '' if v<1 else ' <-- KOLLISION')
for n in names: print(n, trimesh.load(f'/tmp/ips/{n}.stl').is_watertight, np.round(trimesh.load(f'/tmp/ips/{n}.stl').bounds,1).tolist())
