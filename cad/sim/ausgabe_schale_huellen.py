import trimesh, manifold3d as m3, numpy as np, pickle, math, time
def L(n):
    t=trimesh.load(f'/tmp/ip/{n}.stl'); return m3.Manifold(m3.Mesh(vert_properties=np.array(t.vertices,dtype=np.float32), tri_verts=np.array(t.faces,dtype=np.uint32)))
def wedge(a1,a2,r0=0,r=200,z0=-5,z1=120):
    A=np.linspace(a1,a2,4)
    pts=[(r*math.cos(math.radians(a)),r*math.sin(math.radians(a))) for a in A]
    pts=pts+([(r0*math.cos(math.radians(a)),r0*math.sin(math.radians(a))) for a in A[::-1]] if r0>0 else [(0,0)])
    return m3.Manifold.extrude(m3.CrossSection([pts]),z1-z0).translate([0,0,z0])
out={}
cfg={'trog':(-135,-15,1.0,1.5,[0,200]),'sockel':(-110,-70,1.0,1.5,[0,200]),'tray':(-115,-65,1.5,2,[0,200]),'carousel':(-125,-15,1.0,3,[55,75,90,110])}
for n,(a1,a2,da,dz,rb) in cfg.items():
    t0=time.time(); M=L(n)^wedge(a1,a2,r=200); hulls=[]
    for a in np.arange(a1,a2,da):
        W=M^wedge(a,a+da)
        if W.is_empty(): continue
        for ri in range(len(rb)-1):
            WR=W^wedge(a-0.01,a+da+0.01,rb[ri],rb[ri+1]) if len(rb)>2 else W
            if WR.is_empty(): continue
            for z in np.arange(-1,100,dz):
                P=WR^m3.Manifold.cube([400,400,dz]).translate([-200,-200,z])
                if P.is_empty(): continue
                for c in P.decompose():
                    if c.volume()<0.05: continue
                    h=c.hull().to_mesh(); hulls.append(np.array(h.vert_properties)[:,:3])
    out[n]=hulls; print(n,len(hulls),'Hüllen',round(time.time()-t0),'s',flush=True)
pickle.dump(out,open('/tmp/pill/hulls2.pkl','wb'))
