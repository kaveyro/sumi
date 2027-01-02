# Japanische Stimmen, gesprochen von Voice Studio (muss laufen, Port 3900). Alle Stimmen sind kuenstlich entworfen, keine gehoert einem echten Menschen.
#   python -X utf8 werkzeug/japanisch.py            spricht alles, was fehlt oder sich geaendert hat, und loescht Verwaistes
#   python -X utf8 werkzeug/japanisch.py --vorlagen nur die Stimmvorlagen (web/zwischen/stimmen/ref_*.wav), mit gemessener Tonhoehe
#   python -X utf8 werkzeug/japanisch.py --liste    was fehlt noch, was wurde schlecht verstanden
# Gespraeche: texte/ja_*.txt liegen Zeile fuer Zeile neben dem englischen Original -> sprache/HASH.oga, HASH = md5("wer|englisch"), siehe scripts/stimme.gd
#   .oga, damit Godot sie nicht einliest: Windows nimmt sie so ins Paket, der Browser holt sie einzeln, wenn jemand spricht
# Kampfrufe (RUFE unten) -> klang/jp_FIGUR_WAS.wav
# Jede Aufnahme wird zurueck in Text gewandelt; weicht sie ab, gibt es einen neuen Versuch mit anderem Startwert
import json, subprocess, sys, os, re, difflib, hashlib, threading, wave, array
from concurrent.futures import ThreadPoolExecutor
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); os.chdir(ROOT); Z = "web/zwischen/stimmen"; API = "http://127.0.0.1:3900"; BUCH = "sprache/buch.json"
HALL = "aecho=0.85:0.5:47|83|131:0.14|0.09|0.05"; NAH = "aecho=0.9:0.4:23|41:0.06|0.04"
tiefer = lambda k: f"asetrate=24000*{k},aresample=44100,"
# wer: [Beschreibung, Startwert der Vorlage, Tempo, Klang, Vorlagensatz]
LEUTE = {
    "inkstone": ["female, elderly, low pitch", 42, .98, NAH, "墨はまだ乾いていないよ。もう一度、お前を描いてあげようね。"],
    "seller": ["male, middle-aged, moderate pitch", 42, 1.06, NAH, "いらっしゃい、いらっしゃい!いい品がそろってるよ。見ていっておくれ。"],
    "heron": ["female, young adult, moderate pitch", 42, .96, NAH, "月が水に映っています。静かに、足を動かさないでください。"],
    "gate": ["male, middle-aged, very low pitch", 42, .95, tiefer(.92) + HALL, "この門は誰も通さぬ。百年の間、私はここに立っている。"],
    "ferry": ["male, elderly, low pitch", 11, .92, "aecho=0.85:0.5:70|140|210:0.16|0.1|0.05", "お乗りなさい。水は静かです。向こう岸まで、ゆっくりと漕ぎましょう。"],
    "bell": ["male, elderly, very low pitch", 7, .9, "aecho=0.8:0.6:61|113|190|270:0.25|0.18|0.12|0.07", "水の底で鐘が鳴る。一つ、また一つ。誰も数えてはおらぬ。"],
    "shade": ["male, teenager, moderate pitch", 11, 1.0, NAH, "僕はずっと戸棚の裏にいたんだ。誰も、探しには来なかったよ。"],
    "twin": ["female, teenager, moderate pitch", 42, .94, HALL, "雪の上には、まだ誰の足跡もない。ここは、とても静かだよ。"],
    "puppeteer": ["male, middle-aged, moderate pitch", 23, .98, HALL, "皆さま、ようこそお越しくださいました。まもなく幕が上がります。"],
    "archivist": ["male, elderly, moderate pitch", 31, .97, HALL, "本は元の棚にお戻しください。この図書館では、お静かに願います。"],
    "regent": ["male, young adult, low pitch", 1, .94, HALL, "よの前では頭を下げよ。この冠が、そなたには見えぬのか。"],
    "shogun": ["male, middle-aged, low pitch", 42, .96, tiefer(.96) + HALL, "私が止まれと言えば、世界は止まる。刀を納めよ。"],
    "painter": ["male, elderly, low pitch", 42, .92, NAH, "すまないね。もう少しで描き上がるから、そのまま動かないでいておくれ。"],
    "knife": ["male, young adult, moderate pitch", 123, 1.0, NAH, "無駄な線は切り落とす。それだけのことだ。言い訳は無用だ。"],
    "brush": ["female, middle-aged, high pitch", 13, 1.06, NAH, "まあ、素敵じゃない!もっと大きく、もっと自由に動いてちょうだいな。"],
    "stamp": ["male, middle-aged, moderate pitch", 123, 1.02, NAH, "書類に不備がございます。恐れ入りますが、もう一度ご記入ください。"],
    "cinnabar": ["female, middle-aged, low pitch", 19, .92, NAH, "こっちへいらっしゃい。その赤い色、とてもよく似合っているわ。"],
    "paper": ["female, young adult, low pitch", 37, .9, NAH, "ゆっくり休んでいってね。ここは静かで、とても柔らかいから。"],
    "needle": ["female, child, high pitch", 42, 1.08, NAH, "ねえねえ、ここも縫っていい?すぐに終わるから、じっとしててね。"],
    "wolf": ["male, middle-aged, very low pitch", 71, .95, tiefer(.86) + NAH, "風のにおいが変わった。誰かが、こちらへ来る。"],
    "kind": ["female, child, high pitch", 42, 1.0, NAH, "ねえ、一緒に遊ぼうよ。紙の鳥、もう一つ作ってあげる。"],
    "schirm": ["male, elderly, moderate pitch", 1, .98, NAH, "傘はいかがですか。今日はきっと、雨になりますよ。"],
    "puppe": ["female, teenager, high pitch", 47, 1.0, NAH, "見て見て、一人で歩けるの!糸がなくても、ちゃんと立てるのよ。"],
    "falter": ["male, young adult, moderate pitch", 42, 1.02, NAH, "札を一枚お引きください。種も仕掛けもございません、ご覧のとおり。"],
    "laeufer": ["male, elderly, low pitch", 77, .95, NAH, "舟はもうすぐ出るよ。向こう岸まで、のんびり行こうじゃないか。"],
    # vor allem im Kampf
    "mann": ["male, young adult, moderate pitch", 42, 1.05, NAH, "そこの忍び、止まれ。ここから先は通さんぞ。"],
    "raufer": ["male, middle-aged, low pitch", 1, 1.05, NAH, "逃がすな、囲め!相手はたった一人だぞ。"],
    "frau": ["female, young adult, high pitch", 123, 1.02, NAH, "おうぎを開けば、花びらが散ります。さあ、一緒に踊りましょう。"],
    "ertrunken": ["male, young adult, low pitch", 1, .9, "aecho=0.8:0.6:61|113|190:0.3|0.2|0.12", "水が冷たい。誰か、ここから引き上げてくれ。"],
    "moench": ["male, middle-aged, low pitch", 1, .95, HALL, "心を静めよ。すべては墨、すべては紙の上のことだ。"]}
LEUTE["ronin"] = LEUTE["schirm"]
# a = Schlag, w = getroffen, r = Auftritt, t = Fall
RUFE = {
    "gate": {"a0": "はああっ!", "a1": "砕けろ!", "a2": "退け!", "w0": "ぐうっ!", "w1": "ぬうっ!", "r": "この門は、通さぬ!", "t": "見事だ…"},
    "heron": {"a0": "はあっ!", "a1": "散りなさい!", "a2": "遅い!", "w0": "ううっ!", "w1": "ああっ!", "r": "参ります。", "t": "美しい…"},
    "ferry": {"a0": "そうれっ!", "a1": "波よ!", "a2": "お静かに!", "w0": "おっと…", "w1": "ううっ!", "r": "お乗りなさい。", "t": "灯が、消える…"},
    "bell": {"a0": "ぬうん!", "a1": "沈め!", "a2": "聞け!", "w0": "ぐおっ!", "w1": "ううむ…", "r": "お前に、一つ。", "t": "静かだ…"},
    "shade": {"a0": "やあっ!", "a1": "そこだ!", "a2": "遅いよ!", "w0": "うわっ!", "w1": "くそっ!", "r": "抜けよ。", "t": "また、僕か…"},
    "twin": {"a0": "はあっ!", "a1": "こうかな。", "a2": "見えたよ。", "w0": "ああっ!", "w1": "痛い…", "r": "遊ぼうよ。", "t": "あったかい…"},
    "puppeteer": {"a0": "それっ!", "a1": "踊りなさい!", "a2": "お見事!", "w0": "おやっ!", "w1": "これは失礼…", "r": "幕を上げよ!", "t": "これにて、幕…"},
    "archivist": {"a0": "ふんっ!", "a1": "燃えなさい!", "a2": "お静かに!", "w0": "ううっ!", "w1": "なんと…", "r": "返却の時間です。", "t": "本が、燃える…"},
    "regent": {"a0": "はっはあ!", "a1": "ひざまずけ!", "a2": "無礼者!", "w0": "おのれ!", "w1": "ぐうっ!", "r": "頭を下げよ!", "t": "顔が、ない…"},
    "shogun": {"a0": "せいやっ!", "a1": "斬る!", "a2": "止まれ!", "w0": "ぬうっ!", "w1": "やるな…", "r": "いざ、勝負!", "t": "無念…"},
    "painter": {"a0": "それっ!", "a1": "やり直しだ!", "a2": "動かないで!", "w0": "ああっ!", "w1": "ううっ…", "r": "あと少しなんだ。", "t": "ああ、止まった…"},
    "mann": {"a0": "やああっ!", "a1": "もらった!", "a2": "くらえ!", "w0": "ぐわあっ!", "w1": "うわっ!", "r": "いたぞ!", "t": "そんな…"},
    "raufer": {"a0": "おりゃあ!", "a1": "そこだ!", "a2": "死ね!", "w0": "ぐおっ!", "w1": "なにっ!", "r": "逃がすな!", "t": "ばかな…"},
    "frau": {"a0": "はあっ!", "a1": "舞え!", "a2": "そこね!", "w0": "きゃあっ!", "w1": "ああっ!", "r": "踊りましょう。", "t": "花が、散る…"},
    "ertrunken": {"a0": "ああ…", "a1": "おいで…", "a2": "沈め…", "w0": "ううう…", "w1": "冷たい…", "r": "水が、来る…", "t": "やっと、眠れる…"},
    "moench": {"a0": "ふんっ!", "a1": "喝!", "a2": "散れ!", "w0": "ぬうっ!", "w1": "ううむ…", "r": "心を静めよ。", "t": "南無…"}}
# Was sonst falsch gelesen wird. Nur fuer den Sprecher, der Text bleibt
LESUNG = [("辰砂", "しんしゃ"), ("狼", "おおかみ"), ("鐘の間", "かねのま"), ("余", "よ", "regent"), ("余白", "よはく"), ("夕餉", "ゆうげ"), ("朝議", "ちょうぎ"), ("冠羽", "かんむりばね"), ("紙切り刀", "かみきりがたな"), ("三太刀目", "みたちめ"), ("裸火", "はだかび"), ("十一言", "じゅういちげん"), ("二言", "ふたこと"), ("七筆", "ななふで"), ("一筆", "ひとふで"), ("二筆", "ふたふで"), ("三筆", "さんぴつ"),
    ("開く人", "ひらくひと"), ("根元まで開く", "ねもとまでひらく"), ("試した。開く", "ためした。あく"), ("何尺", "なんじゃく"), ("湯のみ", "ゆのみ"), ("面を割", "めんを割"), ("面に、だ", "めんに、だ"), ("面は置", "めんは置"), ("頁", "ページ"), ("毛が広", "けが広"), ("端", "はし"), ("挿し", "さし"), ("挿します", "さします"), ("喝", "かーつ"), ("下描き", "したがき"), ("副署", "ふくしょ"), ("南無", "なむ"), ("筆遣", "ふでづか"), ("中庭", "なかにわ"), ("衣が", "ころもが"), ("城", "しろ"), ("何百", "なんびゃく")]
def lies(w, s):
    for x in LESUNG:
        if len(x) < 3 or x[2] == w: s = s.replace(x[0], x[1]) if x[0] != "余" else re.sub("余(?!分|白)", "よ", s)
    return s
def hash_(w, en): return hashlib.md5(f"{w}|{en}".encode()).hexdigest()[:12]
def zeilen():      # alle Gespraechszeilen: {hash: [wer, englisch, japanisch]}
    R = {}
    for f in ["stimmen", "alltag"]:
        A = open(f"texte/{f}.txt", encoding="utf8").read().split("\n"); B = open(f"texte/ja_{f}.txt", encoding="utf8").read().split("\n"); assert len(A) == len(B), (f, len(A), len(B)); wer = ""
        for a, b in zip(A, B):
            a = a.strip(); b = b.strip()
            if not a or a[0] == "#": continue
            if a[:2] in ("= ", "+ "): assert a == b, (a, b); T = [x.strip() for x in a[2:].split("|")]; wer = T[1] if a[0] == "=" and f == "stimmen" else T[0]; continue
            if f == "alltag": wer, a = [x.strip() for x in a.split(":", 1)]; b = b.split(":", 1)[1].strip()
            elif a[0] == "[": a = a.split("] ", 1)[1]; b = b.split("] ", 1)[1]
            if re.search(r"\w", b): R[hash_(wer, a)] = [wer, a, b]
    if os.path.exists("texte/ja_worte.txt"):      # Saetze, die im Code stehen: wer TAB englisch TAB japanisch
        for l in open("texte/ja_worte.txt", encoding="utf8"):
            if l.strip() and l[0] != "#": w, a, b = l.rstrip("\n").split("\t"); R[hash_(w, a)] = [w, a, b]
    return R
def curl(url, out, *a):
    r = subprocess.run(["curl", "-s", "-m", "300", "-o", out, "-w", "%{http_code}", API + url, *a], capture_output=True, text=True)
    if r.stdout != "200": raise RuntimeError(url + " " + r.stdout + " " + (open(out, encoding="utf-8", errors="replace").read()[:300] if os.path.exists(out) else ""))
def sprich(w, text, out, seed, ref):
    a = []; F = LEUTE[w]
    for k, v in {"engine": "omnivoice", "language": "ja", "seed": seed, "num_step": 32, "effect_preset": "raw", "speed": F[2], "text": text}.items(): a += ["--form-string", f"{k}={v}"]
    curl("/generate", out, *a, *(["-F", "ref_audio=@" + ref, "--form-string", "ref_text=" + F[4]] if ref else ["--form-string", "instruct=" + F[0]]))
rein = lambda s: re.sub(r"[^\w]|ー|っ|ッ", "", s)
def gehoert(f, text):
    curl("/v1/audio/transcriptions", f + ".json", "-F", "file=@" + f, "--form-string", "model=whisper-1", "--form-string", "language=ja"); s = json.load(open(f + ".json", encoding="utf-8"))["text"]; return difflib.SequenceMatcher(None, rein(text), rein(s)).ratio(), s
def dauer(f): return float(subprocess.run(["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "csv=p=0", f], capture_output=True, text=True).stdout or 0)
def tonhoehe(f):      # Median der Grundfrequenz, grob
    x = array.array("h", subprocess.run(["ffmpeg", "-v", "error", "-i", f, "-ar", "4000", "-ac", "1", "-af", "lowpass=900", "-f", "s16le", "-"], capture_output=True).stdout); R = []
    for i in range(0, len(x) - 400, 400):
        y = x[i:i + 400]; e = sum(v * v for v in y)
        if e < 400 * 250000: continue
        c = {k: sum(y[j] * y[j + k] for j in range(300)) for k in range(9, 64)}; m = max(c, key=c.get); R.append(4000 / m)
    return sorted(R)[len(R) // 2] if R else 0
def vorlage(w):
    F = LEUTE[w]; k = hashlib.md5(json.dumps([F[0], F[1], F[4]]).encode()).hexdigest()[:6]; ref = f"{Z}/ref_{w}_{k}.wav"
    if not os.path.exists(ref): sprich(w, F[4], ref + ".neu", F[1], None); os.replace(ref + ".neu", ref)
    return ref
SCHNITT = "silenceremove=start_periods=1:start_threshold=-42dB:start_silence=0.01,areverse,silenceremove=start_periods=1:start_threshold=-46dB:start_silence=0.05,areverse,apad=pad_dur=0.25,"
def main():
    os.makedirs(Z, exist_ok=True); os.makedirs("sprache", exist_ok=True); schloss = threading.Lock(); B = json.load(open(BUCH, encoding="utf8")) if os.path.exists(BUCH) else {}
    if "--vorlagen" in sys.argv:
        def eine(w): r = vorlage(w); q, s = gehoert(r, LEUTE[w][4]); return w, round(tonhoehe(r)), round(dauer(r), 1), round(q, 2), s
        with ThreadPoolExecutor(3) as ex: [print(*x, flush=True) for x in ex.map(eine, LEUTE)]
        return
    A = [(f"sprache/{h}.oga", w, t) for h, (w, _, t) in zeilen().items()] + [(f"klang/jp_{w}_{k}.wav", w, t) for w, R in RUFE.items() for k, t in R.items()]; stand = lambda w, t: hashlib.md5(json.dumps([LEUTE[w], lies(w, t)]).encode()).hexdigest()[:8]
    offen = [x for x in A if B.get(x[0], [""])[0] != stand(x[1], x[2]) or not os.path.exists(x[0])]; soll = {x[0] for x in A}
    if "--liste" in sys.argv: print(len(A), "gesamt,", len(offen), "offen"); [print(v[1], k, v[2], "|", v[3]) for k, v in sorted(B.items(), key=lambda x: x[1][1]) if v[1] < .75 and k in soll]; return
    for k in [k for k in B if k not in soll]: B.pop(k); os.path.exists(k) and os.remove(k)
    for w in {x[1] for x in offen}: vorlage(w)
    fertig = [0]
    def eine(x):
        ziel, w, text = x; ruf = ziel.startswith("klang"); best = (-1, None, ""); roh = []; n = os.path.basename(ziel)[:-4]; sag = lies(w, text); zl = len(rein(sag))
        try:
            for k in range(3):
                r = f"{Z}/roh_{n}_{k}.wav"; roh.append(r); sprich(w, sag, r, 42 + 101 * k, vorlage(w)); q, s = gehoert(r, text); q = max(q, gehoert_gleich(sag, s)); d = dauer(r); mehr = .5 * max(0., d - (3. if ruf else 2.2 + zl * .3)) + .5 * max(0., zl * .07 - d); q -= mehr      # viel zu lang oder kurz: etwas dazuerfunden oder verschluckt
                if q > best[0]: best = (q, r, s)
                if q >= (.8 if ruf or zl < 12 else .88): break
            subprocess.run(["ffmpeg", "-y", "-v", "error", "-i", best[1], "-af", SCHNITT + LEUTE[w][3] + ",loudnorm=I=-18:TP=-2:LRA=9", "-ac", "1", *(["-ar", "32000"] if ruf else ["-ar", "32000", "-c:a", "libvorbis", "-q:a", "2", "-map_metadata", "-1", "-f", "ogg"]), ziel], check=True)
            with schloss:
                B[ziel] = [stand(w, text), round(best[0], 2), text, best[2]]; fertig[0] += 1
                if fertig[0] % 10 == 0 or fertig[0] == len(offen): json.dump(B, open(BUCH, "w", encoding="utf8", newline="\n"), ensure_ascii=False, indent=0, sort_keys=True); print(fertig[0], "/", len(offen), flush=True)
        except Exception as e: print("FEHLT", ziel, w, text, str(e)[:200], flush=True)
        for r in roh:
            for e in [r, r + ".json"]: os.path.exists(e) and os.remove(e)
    with ThreadPoolExecutor(3) as ex: list(ex.map(eine, offen))
    json.dump(B, open(BUCH, "w", encoding="utf8", newline="\n"), ensure_ascii=False, indent=0, sort_keys=True); print("fertig", len(B), "Aufnahmen")
def gehoert_gleich(a, s): return difflib.SequenceMatcher(None, rein(a), rein(s)).ratio()
if __name__ == "__main__": main()
