# Schleifen (Musik und Orte) als Ogg Vorbis ins Spiel: ein Drittel der Groesse, auf den Sample genau gleich lang.   python werkzeug/ogg.py
# Nach musik.py oder klang.py laufen lassen: neue Schleifen in klang/*.wav wandern nach klang/roh (das Godot nicht ansieht), daneben entsteht klang/NAME.ogg
import glob, os, re, subprocess, wave
from concurrent.futures import ThreadPoolExecutor
os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")); os.makedirs("klang/roh", exist_ok=True); open("klang/roh/.gdignore", "a").close()
K = open("scripts/klang.gd", encoding="utf8").read(); E = set(re.findall(r'"(\w+)"', re.search(r"const EFFEKTE := \[(.*?)\]", K, re.S)[1]))
def eins(p):
    n = os.path.basename(p)[:-4]; ziel = f"klang/roh/{n}.wav"; os.replace(p, ziel)
    if os.path.exists(p + ".import"): os.remove(p + ".import")
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", ziel, "-c:a", "libvorbis", "-q:a", "3", "-map_metadata", "-1", f"klang/{n}.ogg"], check=True)
    with wave.open(ziel) as w: soll = w.getnframes()
    ist = len(subprocess.run(["ffmpeg", "-v", "error", "-i", f"klang/{n}.ogg", "-f", "s16le", "-ac", "1", "-"], capture_output=True, check=True).stdout) // 2
    assert ist == soll, (n, ist, soll); return os.path.getsize(ziel), os.path.getsize(f"klang/{n}.ogg")
L = [p for p in sorted(glob.glob("klang/*.wav")) if not re.match(r"(schritt|st|jp)_", os.path.basename(p)) and os.path.basename(p)[:-4] not in E]
with ThreadPoolExecutor(6) as P: A = list(P.map(eins, L))
print(len(A), "Schleifen,", round(sum(a for a, _ in A) / 1e6, 1), "MB ->", round(sum(b for _, b in A) / 1e6, 1), "MB")
