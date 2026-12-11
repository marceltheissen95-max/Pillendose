import sys; sys.path.insert(0,'/tmp/mech')
from sim import *
from space import section
print("Schnittfläche Sockel z=12:", round(section('sockel',12).area), "mm²")
random.seed(4); res=[]
for i in range(60):
    mrg=MRG+random.uniform(-0.6,0.6); dx=random.uniform(-0.25,0.25); dyo=random.uniform(-0.25,0.25)
    err=[random.uniform(-0.15,0.15) for _ in range(N)]; dr=random.uniform(-0.25,0.15)
    pw,anchor,L=pawl(mrg,dx,dyo); W=wheel_poly(dr,err)
    stroke=STROKE+random.uniform(-0.3,0.0)   # Anschlag/Kappe ungenau
    tr=forward(pw,W,0,stroke,0.1); rend=tr[-1][1]
    half=next((dy for dy,r in tr if r>S/2),None)
    defl=release(pw,anchor,L,W,rend,stroke,0.2)
    res.append((rend,half,defl))
R=np.array([(a,b if b else 99,c) for a,b,c in res])
print(f"Rad bei Hubende: {R[:,0].min():.2f}..{R[:,0].max():.2f}° (nötig {S/2:.2f}..{1.5*S:.2f})")
print(f"Spitze überschritten ab Hub {R[:,1].min():.2f}..{R[:,1].max():.2f} mm (Hub {STROKE})")
print(f"Zungen-Auslenkung {R[:,2].min():.2f}..{R[:,2].max():.2f} mm")
print("Fehlschaltungen:", sum(1 for a,b,c in res if not (S/2<a<1.5*S)))
