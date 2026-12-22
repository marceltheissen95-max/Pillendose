# Auswertung: python3 e1_massentest_auswertung.py <Ordner mit den Ausgaben von e1_massentest.py, Dateiname Szenario_Seed.txt>
import json,glob,collections,sys
D=collections.defaultdict(list)
for f in sorted(glob.glob(sys.argv[1]+'/*.txt')): D[f.split('/')[-1].rsplit('_',1)[0]]+=[json.loads(l)['r'] for l in open(f) if l[0]=='{']
T=0
for k,r in sorted(D.items()):
    g=[x for x in r if x and 'rest' in x]; T+=len(g)
    if g: print(f"{k:14s} n={len(g):4d} ungültig={sum(x is None for x in r):3d} voll={sum(1 for x in r if x and 'voll' in x):3d} Rest={sum(x['rest']>0 for x in g):3d} ({100*sum(x['rest']>0 for x in g)/len(g):4.1f}%) früh={sum(x['frueh']>0 for x in g)} neben={sum(x['neben']>0 for x in g)} jig={[sum(x['jig']==j for x in g) for j in range(0,6)]}")
print('Summe',T)
