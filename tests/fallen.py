# Sucht nach "if a: x; if b: y" mit folgendem elif/else: Das haengt Godot an das ZWEITE if.   python tests/fallen.py [ordner]
import sys, re, glob, os
os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')); n = 0
def ohne(z):      # Zeichenketten und Kommentare weg
    z = re.sub(r'"(\\.|[^"\\])*"', '""', z); return z.split('#')[0]
for p in sorted(glob.glob((sys.argv[1] if len(sys.argv) > 1 else '.') + '/scripts/*.gd') + glob.glob('tests/*.gd')):
    L = open(p, encoding='utf-8').read().split('\n')
    for i, z in enumerate(L[:-1]):
        t = len(z) - len(z.lstrip('\t')); w = ohne(z).strip(); f = L[i + 1]; tf = len(f) - len(f.lstrip('\t'))
        if tf != t or not re.match(r'(elif|else)\b', f.strip()) or re.match(r'(func|for|while|static)\b', w): continue
        tief = 0; i2 = 0; erstes = 0 if re.match(r'(if|elif)\b', w) else -1
        for k, c in enumerate(w):
            tief += c in '([{'; tief -= c in ')]}'
            if tief == 0 and k > 3 and re.match(r'[:;]\s*(if|for|while)\b', w[k:]):
                if erstes >= 0: i2 = k; break
                if re.match(r';\s*if\b', w[k:]): erstes = k
        if i2: n += 1; print(f'{p}:{i + 1}: {z.strip()[:150]}\n      -> {f.strip()[:90]}')
print(n, 'Stellen'); sys.exit(n > 0)
