# Rendert die Bilder der Einbauanleitung Nachrüstsatz (Strichzeichnungs-Stil).
# Aufruf aus cad/: python3 anleitung_erinnerung_render.py ../docs/mechanisch/anleitung-erinnerung/img s1 s2 ...
# Vorher die Teile nach /tmp/raw_m1 exportieren (siehe Kopf von anleitung-erinnerung.scad).
import subprocess, sys, os
SCAD = os.environ.get('SCAD', 'anleitung-erinnerung.scad')
from PIL import Image, ImageFilter, ImageChops, ImageOps
import numpy as np
CAMS = {  # rotx, rotz (gimbal), extra
 'parts': (40, 0), 's1': (62, 30), 's2': (62, 30), 's3': ((68,-130,85), (0.6,-1,0.45), 190), 's3b': ((0,130,25), (0.6,1,0.5), 170),
 's4': ((-70,-92,100), (-1,-0.9,1.2), 150), 's5': ((-75,-88,100), (-1,-0.9,1.2), 150), 's6': (50, 20), 's7': (50, 20), 's8': ((65,-95,85), (0.35,1,0.75), 210),
 # M2 (anleitung-m2.scad)
 'a1': (62, 30), 'a2': ((68,-125,92), (0.6,-1,0.5), 230), 'a3': ((68,0,92), (0.5,1,0.45), 150),
 'a3b': ((68,0,92), (0.6,-1,0.35), 150), 'a4': ((68,-140,92), (0.8,-1,0.45), 260),
 'a5': ((-70,-92,100), (-1,-0.9,1.2), 150), 'a5b': ((-75,-88,100), (-1,-0.9,1.2), 150),
 'a6': (50, 20), 'a7': (55, 20), 'a9': (62, 30), 'a10': (72, 20), 'a11': (62, 30),
 's8b': ((80,-140,93), (0.7,-1,0.35), 200), 's10': (62, 30), 's12': (72, 20), 's13': (62, 30), 'done': (62, 25),
}
def render(step, out):
    c = CAMS[step]
    if len(c) == 2:
        cam = [f'--camera=0,0,0,{c[0]},0,{c[1]},500','--viewall','--autocenter']
    else:
        ctr, d, dist = c; n = np.linalg.norm(d); eye = [ctr[i] + d[i]/n*900 for i in range(3)]
        cam = ['--camera=' + ','.join(f'{v:.1f}' for v in eye + list(ctr))]
    cmd = ['xvfb-run','-a','-s','-screen 0 1600x1400x24','openscad','-D',f'STEP="{step}"', *cam,'--projection=o',
           '--imgsize=3000,2400','--colorscheme=Tomorrow','-o',out,SCAD]
    subprocess.run(cmd, check=True, capture_output=True)
    if len(c) == 3:   # Ausschnitt um die Bildmitte (Zoom ohne Clipping)
        im = Image.open(out); f = c[2] / 900; W_, H_ = im.size
        w, h = W_*f, H_*f
        im.crop((int(W_/2 - w/2), int(H_/2 - h/2), int(W_/2 + w/2), int(H_/2 + h/2))).resize((1800, int(1800*h/w)), Image.LANCZOS).save(out)
def lineart(src, dst):
    im = Image.open(src).convert('RGB'); a = np.asarray(im).astype(int)
    bg = a[2,2]
    mask = (np.abs(a - bg).sum(2) > 12)
    # Flächen: Grau zu Papier-Tönen aufhellen, Farben (Orange etc.) behalten
    r,g,b = a[...,0],a[...,1],a[...,2]
    sat = a.max(2) - a.min(2)
    lum = (0.3*r + 0.59*g + 0.11*b)
    grey = sat < 30
    out = a.copy().astype(float)
    lev = np.clip((lum/255)**0.8, 0, 1)
    q = np.round(lev*5)/5
    gval = 125 + q*130
    for c in range(3): out[...,c] = np.where(grey, gval, out[...,c])
    out[~mask] = 255
    o = Image.fromarray(out.clip(0,255).astype(np.uint8))
    # Kanten aus Original (Helligkeitssprünge) + Silhouette
    e = Image.fromarray(lum.astype(np.uint8)).filter(ImageFilter.FIND_EDGES)
    e = np.asarray(e) > 16
    m = Image.fromarray((mask*255).astype(np.uint8)).filter(ImageFilter.FIND_EDGES)
    edges = e | (np.asarray(m) > 0)
    ed = Image.fromarray((edges*255).astype(np.uint8)).filter(ImageFilter.MaxFilter(3))
    o = np.asarray(o).copy(); o[np.asarray(ed) > 0] = [28,28,32]
    o = Image.fromarray(o)
    bbox = Image.fromarray((mask*255).astype(np.uint8)).getbbox()
    if bbox:
        x0,y0,x1,y1 = bbox; pad = 20
        o = o.crop((max(0,x0-pad),max(0,y0-pad),min(o.width,x1+pad),min(o.height,y1+pad)))
    o.thumbnail((1000, 900), Image.LANCZOS)
    o.save(dst, optimize=True)
for st in sys.argv[2:]:
    raw = f'/tmp/rend/{st}.png'
    render(st, raw); lineart(raw, f'{sys.argv[1]}/{st}.png'); print(st, 'ok')
