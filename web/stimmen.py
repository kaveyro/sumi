"""Packt sprache/*.oga fuer den Browser in Buendel von rund 700 kB, je Figur und in der Reihenfolge des Textes, dazu sprache/karte.json: HASH -> [Buendel, Anfang, Laenge].
python -X utf8 web/stimmen.py ZIELORDNER"""
import json, os, sys
sys.path.insert(0, 'werkzeug'); import japanisch as J
ziel = sys.argv[1]; GROSS = 700_000; os.makedirs(ziel, exist_ok=True)
Z = J.zeilen(); da = {n[:-4] for n in os.listdir('sprache') if n.endswith('.oga')}
reihe = sorted((k for k in Z if k in da), key=lambda k: Z[k][0]); reihe += sorted(da - set(reihe))      # sorted ist stabil: je Figur bleibt die Reihenfolge des Textes
karte, teil, nr = {}, bytearray(), 0
def raus():
    global teil, nr
    if teil: open(f'{ziel}/{nr:02d}.bin', 'wb').write(teil); teil = bytearray(); nr += 1
for k in reihe:
    b = open(f'sprache/{k}.oga', 'rb').read()
    if teil and len(teil) + len(b) > GROSS: raus()
    karte[k] = [nr, len(teil), len(b)]; teil += b
raus(); json.dump(karte, open(f'{ziel}/karte.json', 'w'), separators=(',', ':')); print(len(karte), 'Stimmen in', nr, 'Buendeln')
