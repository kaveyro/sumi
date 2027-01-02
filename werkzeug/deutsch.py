# Baut texte/de_worte.txt aus web/zwischen/de/ui_*.txt: englisch, Tabulator, deutsch
import re
d='web/zwischen/de/'; P=re.compile(r'%[-+0-9.]*[sdf]|%%|\{[^}]*\}')
def lies(n,k): return {int(z[0]):z[k] for z in (l.split('\t') for l in open(d+n,encoding='utf-8').read().split('\n') if '\t' in l)}
E={**lies('ui_a.txt',2),**lies('ui_b.txt',2)}; D={**lies('ui_a_de.txt',1),**lies('ui_b_de.txt',1)}; W={}
for i,e in E.items():
    t=D.get(i)
    if t is None: print('fehlt',i,e[:60]); continue
    if t.strip()=='-' or t==e: continue
    if P.findall(e)!=P.findall(t): print('Platzhalter',i,e[:70],'|',t[:70]); continue
    W[e]=t
for n in ['extra.txt','extra2.txt','extra3.txt']:
    for l in open(d+n,encoding='utf-8').read().split('\n'):
        if '\t' in l: a,b=l.split('\t'); W[a]=b
open('texte/de_worte.txt','w',encoding='utf-8',newline='\n').write(''.join(f'{a}\t{b}\n' for a,b in W.items())); print(len(W),'Zeilen')
