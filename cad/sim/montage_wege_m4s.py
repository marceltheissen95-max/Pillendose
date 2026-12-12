import trimesh, manifold3d as m3, numpy as np, sys, json
def L(n):
    t=trimesh.load(f'/tmp/ips/{n}.stl'); return m3.Manifold(m3.Mesh(vert_properties=np.array(t.vertices,dtype=np.float32), tri_verts=np.array(t.faces,dtype=np.uint32)))
C={}
def G(n):
    if n not in C: C[n]=L(n)
    return C[n]
steps=[
 ("Rastbolzen (ausgelenkt) in Sockel", "plunger_o", (0,0,1), 30, ["sockel"]),
 ("Schaltrad auf Zapfen",               "wheel",     (0,0,1), 60, ["sockel","plunger_o"]),
 ("Taste in Schienen",                  "slider",    (0,0,1), 40, ["sockel","wheel","plunger"]),
 ("Trog aufsetzen",                     "trog",      (0,0,1), 70, ["sockel","wheel","plunger","slider"]),
 ("Napf auf Welle",                     "napf",      (0,0,1), 60, ["sockel","wheel","trog","slider"]),
 ("Fächerring auflegen",                "carousel",  (0,0,1), 60, ["trog","napf","sockel"]),
 ("Deckel aufsetzen",                   "lid",       (0,0,1), 60, ["trog","carousel","napf","sockel"]),
 ("Blindkappe einsetzen",               "cap",       (0,0,1), 50, ["lid","napf","carousel"]),
 ("Ausgabeschale einschieben",          "tray",      (0,0,1), 70, ["sockel","trog","lid"]),
 ("Box (Elektronik) einsetzen",         "box",       (0,0,1), 50, ["lid","napf","carousel","trog"]),
 ("Bedienplatte auf Box",               "cover",     (0,0,1), 40, ["box","lid","carousel"]),
]
sel=sys.argv[1:]
for name,mv,d,d0,fixed in steps:
    if sel and mv not in sel: continue
    M=G(mv); hits={}
    for s in np.arange(d0,-0.01,-0.5):
        T=M.translate([d[0]*s,d[1]*s,d[2]*s])
        for f in fixed:
            I=T^G(f); v=I.volume()
            if v>0.05:
                mm=I.to_mesh(); V=np.array(mm.vert_properties)[:,:3]
                r=np.hypot(V[:,0],V[:,1]); a=np.degrees(np.arctan2(V[:,1],V[:,0]))
                h=hits.setdefault(f,[]); h.append((round(float(s),1),round(v,2),[round(float(x),1) for x in V.min(0)],[round(float(x),1) for x in V.max(0)],round(float(r.min()),1),round(float(r.max()),1)))
    print(f"== {name}  ({mv})")
    if not hits: print("   frei, keine Berührung auf dem ganzen Weg")
    for f,h in hits.items():
        vmax=max(x[1] for x in h)
        print(f"   gegen {f}: Überdeckung bei Abstand {h[0][0]}..{h[-1][0]} mm, max {vmax} mm³")
        for x in h[::max(1,len(h)//6)]: print("     ",x)
