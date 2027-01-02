# Sucht in scripts/ nach sichtbaren Saetzen ohne Zeile in texte/de_worte.txt:  python werkzeug/deutsch.py
# Was im Spiel wirklich englisch bleibt, zeigt jeder Testlauf mit sprache=de als "OHNE DEUTSCH: ..."
import glob, re
da = {l.split('\t')[0] for l in open('texte/de_worte.txt', encoding='utf-8').read().split('\n')}; aus = {'klang', 'posen', 'bewegung', 'finisher', 'szenen', 'koerper', 'modell', 'kamera', 'deutsch', 'sicherung'}; seh = set()
for f in sorted(glob.glob('scripts/*.gd')):
    n = f.replace('\\', '/').split('/')[-1][:-3]
    if n in aus: continue
    for z, l in enumerate(open(f, encoding='utf-8'), 1):
        for s in re.findall(r'"((?:[^"\\]|\\.)*)"', l):
            if s in seh or s in da or not re.match(r'^[A-Z][a-z]+ |^[a-z]+ [a-z]+ [a-z]', s) or '://' in s: continue
            seh.add(s); print(f'{n}:{z}\t{s}')
