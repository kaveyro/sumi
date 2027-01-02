# Japanische Stimmen: kurze Rufe und Halbsaetze, gesprochen von Voice Studio (muss laufen, Port 3900). Alle Stimmen sind kuenstlich entworfen, keine gehoert einem echten Menschen.
#   python -X utf8 werkzeug/japanisch.py [figur ...]   -> klang/jp_FIGUR_WAS.wav, danach werkzeug/ogg.py.   --probe schreibt nach web/zwischen/stimmen
# WAS: a0 a1 a2 Schlag, w0 w1 getroffen, r Auftritt, t Fall, g0 g1 Gruss, n0 n1 n2 Aussage, f0 f1 Frage, l Lachen oder Seufzen
# Jede Aufnahme wird zurueck in Text gewandelt; weicht sie ab, gibt es einen neuen Versuch
import json, subprocess, sys, os, re, difflib
from concurrent.futures import ThreadPoolExecutor
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); Z = os.path.join(ROOT, "web", "zwischen", "stimmen"); API = "http://127.0.0.1:3900"
HALL = "aecho=0.85:0.5:47|83|131:0.14|0.09|0.05"; NAH = "aecho=0.9:0.4:23|41:0.06|0.04"
# Beschreibung, Tempo, Klang, Vorlage (damit alle Saetze dieselbe Stimme haben), Saetze
FIGUREN = {
    "tor": ("male, middle-aged, very low pitch", .95, "asetrate=24000*0.92,aresample=44100," + HALL, "この門は誰も通さぬ。百年の間、私はここに立っている。", {"a0": "はあっ!", "a1": "砕けろ!", "a2": "退け!", "w0": "ぐっ…!", "w1": "ぬうっ…", "r": "この門は、通さぬ!", "t": "見事…だ…", "g0": "来たか。", "g1": "また、お前か。", "n0": "門は閉じている。", "n1": "それだけだ。", "n2": "ふむ…", "f0": "何の用だ?", "f1": "まだ立つのか?", "l": "ふん…"}),
    "reiher": ("female, young adult, moderate pitch", .96, NAH, "月が水に映っています。静かに、足を動かさないでください。", {"a0": "はっ!", "a1": "散りなさい!", "a2": "遅い!", "w0": "くっ…!", "w1": "ああっ…", "r": "参ります。", "t": "美しい…", "g0": "ようこそ。", "g1": "お待ちしていました。", "n0": "静かに。", "n1": "水は覚えています。", "n2": "そう…", "f0": "見えますか?", "f1": "なぜ急ぐの?", "l": "ふふっ…"}),
    "stein": ("male, elderly, low pitch", .94, NAH, "墨はまだ乾いておらん。もう一度、お前を描いてやろう。", {"g0": "おかえり。", "g1": "また死んだのか。", "n0": "墨は乾かぬ。", "n1": "やれやれ…", "n2": "ふむ、ふむ。", "f0": "痛むか?", "f1": "もう一度、行くのか?", "l": "ほっほっほ。"}),
    "shogun": ("male, middle-aged, low pitch", .98, "asetrate=24000*0.96,aresample=44100," + HALL, "私が止まれと言えば、世界は止まる。刀を納めよ。", {"a0": "せいっ!", "a1": "斬る!", "a2": "止まれ!", "w0": "ぬっ…!", "w1": "やるな…", "r": "いざ、勝負!", "t": "無念…", "g0": "面を上げよ。", "g1": "よくぞ参った。", "n0": "許さぬ。", "n1": "それが掟だ。", "n2": "よかろう。", "f0": "覚悟はよいか?", "f1": "名は?", "l": "ふははは!"}),
    "kind": ("female, child, high pitch", 1.0, NAH, "ねえ、一緒に遊ぼうよ。紙の鳥、もう一つ作ってあげる。", {"g0": "こんにちは!", "g1": "あっ、帰ってきた!", "n0": "これ、あげる。", "n1": "すごいね!", "n2": "えへへ。", "f0": "遊ぶ?", "f1": "それ、なあに?", "l": "あははっ!"}),
    "samurai": ("male, young adult, moderate pitch", 1.05, NAH, "そこの忍び、止まれ。ここから先は通さんぞ。", {"a0": "やあっ!", "a1": "もらった!", "a2": "死ね!", "w0": "ぐあっ!", "w1": "うっ…!", "r": "いたぞ!", "t": "そんな…", "g0": "誰だ?", "g1": "おう。", "n0": "そうだな。", "n1": "まったくだ。", "n2": "うーん…", "f0": "本当か?", "f1": "どうした?", "l": "ははは!"})}
def curl(url, out, *a):
    r = subprocess.run(["curl", "-s", "-m", "110", "-o", out, "-w", "%{http_code}", API + url, *a], capture_output=True, text=True)
    if r.stdout != "200": raise RuntimeError(url + " " + r.stdout + " " + (open(out, encoding="utf-8", errors="replace").read()[:300] if os.path.exists(out) else ""))
def sprich(f, text, out, seed, ref):
    a = []; F = FIGUREN[f]
    for k, v in {"engine": "omnivoice", "language": "ja", "seed": seed, "num_step": 32, "effect_preset": "raw", "speed": F[1], "text": text}.items(): a += ["--form-string", f"{k}={v}"]
    curl("/generate", out, *a, *(["-F", "ref_audio=@" + ref, "--form-string", "ref_text=" + F[3]] if ref else ["--form-string", "instruct=" + F[0]]))
rein = lambda s: re.sub(r"[^\w]|ー|っ|ッ", "", s)
def gehoert(f, text):
    curl("/v1/audio/transcriptions", f + ".json", "-F", "file=@" + f, "--form-string", "model=whisper-1", "--form-string", "language=ja"); s = json.load(open(f + ".json", encoding="utf-8"))["text"]; return difflib.SequenceMatcher(None, rein(text), rein(s)).ratio(), s
def dauer(f): return float(subprocess.run(["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "csv=p=0", f], capture_output=True, text=True).stdout or 0)
def main():
    probe = "--probe" in sys.argv; wen = [x for x in sys.argv[1:] if x in FIGUREN] or list(FIGUREN); os.makedirs(Z, exist_ok=True); ziel = Z if probe else os.path.join(ROOT, "klang"); aus = []
    def ganz(f):
        ref = os.path.join(Z, f"ref_{f}.wav")
        if not os.path.exists(ref): sprich(f, FIGUREN[f][3], ref, 42, None)
        for was, text in FIGUREN[f][4].items():
            n = os.path.join(ziel, f"jp_{f}_{was}.wav")
            if os.path.exists(n): continue
            best = (-1, None, "")
            for k in range(3):
                r = os.path.join(Z, f"roh_{f}_{was}_{k}.wav"); sprich(f, text, r, 42 + 101 * k, ref); q, s = gehoert(r, text); d = dauer(r); q -= .5 * max(0., d - 3.2)      # zu lang heisst fast immer: er hat etwas dazuerfunden
                if q > best[0]: best = (q, r, s)
                if q >= .8: break
            subprocess.run(["ffmpeg", "-y", "-v", "error", "-i", best[1], "-af", "silenceremove=start_periods=1:start_threshold=-42dB:start_silence=0.01,areverse,silenceremove=start_periods=1:start_threshold=-46dB:start_silence=0.05,areverse,apad=pad_dur=0.25," + FIGUREN[f][2] + ",loudnorm=I=-17:TP=-2:LRA=9", "-ar", "32000", "-ac", "1", n], check=True); aus.append((round(best[0], 2), f, was, text, best[2]))
    with ThreadPoolExecutor(3) as ex: list(ex.map(ganz, wen))
    for x in sorted(aus): print(*x)
if __name__ == "__main__": main()
