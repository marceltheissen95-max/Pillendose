"""Pillendose E2: Drehmoment am Treiberring gegen Motorkraft, für 1-3 Ringe über den ganzen Vorrat (Monte Carlo).
Moment je gefülltem Fach: aus e15_konzept.py (23 Sektoren; ganze oder geteilte Tagesdosis), übrige Anteile aus Geometrie und Reibwert.
Motor: Messung 28BYJ-48 + ULN2003 an 5 V, Halbschritt, 3 ms/Schritt = 29 mN·m; Übersetzung 90:10, Zahnrad-Wirkungsgrad 0,85."""
import numpy as np
rng = np.random.default_rng(1); M = 20000
MOTOR = 29*9*0.85
def zug(ringe, voll):
    mu = rng.uniform(.2, .5, M)                                   # Tablette/Kunststoff
    fach = np.interp(mu, [.25, .35, .45], [1.1, 1.6, 2.6] if voll else [0.6, 0.9, 1.3])*rng.uniform(.8, 1.25, M)      # mN·m je Fach
    mup = rng.uniform(.2, .45, M)                                 # Kunststoff/Kunststoff
    ring = 1.2*mup*50 + 21*(0.0065 if voll else 0.003)*9.81*mup*50*.3                    # Eigengewicht 117 g; 30 % der Tabletten hängen an den Rippen
    E, d = rng.uniform(1500, 2300, M), rng.uniform(1.05, 1.45, M)
    clip = E*8*1.0**3*d/(4*13.4**3)*mup*46                          # Mitnehmer schleift in der Schürze
    rast = E*8*1.29**3*rng.uniform(.1, .5, M)/(4*18**3)*mup*73      # Rastnase schleift am Ring
    treib = 0.3*mup*49
    best = np.zeros(M)
    for phase in range(1, ringe + 1):                               # Ring 'phase' wird gerade geleert, die darunter sind leer und drehen mit
        best = np.maximum(best, treib + phase*(ring + rast) + 21*fach + (clip if phase < ringe else 0))
    return best, clip, rast, ring
for n, voll in ((1, True), (2, True), (2, False), (3, True), (3, False)):
    b, clip, rast, ring = zug(n, voll)
    print(f'{n} Ring(e), {"ganze Tagesdosis" if voll else "geteilte Dosis"} je Fach: Bedarf Median {np.median(b):.0f}, 95 % {np.percentile(b,95):.0f}, höchstens {b.max():.0f} mN·m; Motor {MOTOR:.0f}; zu schwach in {np.mean(b>MOTOR)*100:.2f} % der Fälle')
print(f'Mitnehmer schleift mit {np.median(clip):.0f}, Ring {np.median(ring):.0f}, Rastnase {np.median(rast):.0f} mN·m (Median)')
