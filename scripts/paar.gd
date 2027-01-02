class_name Paar extends RefCounted
# Zwei Meister zugleich. Lesbar bleibt es, weil immer nur einer zuschlaegt: sie wechseln sich ab, und jeder vierte Angriff ist ein gemeinsamer, den ein Zeichen ueber beiden ankuendigt.
# Jeder hat zwei Abschnitte und weniger Kraft als allein. Faellt einer, atmet der Ninja auf, und der andere wird schneller
const ALLE := [
	{"k": "skizzen", "titel": "TWO SKETCHES", "zeile": "He drew one of them on purpose.", "wer": [3, 4], "braucht": ["reiher", "schatten"], "raum": "mond", "zug": [[["zug", 1.], ["zug", .62]], [["zug", .95]]], "nach": .55},
	{"k": "tor", "titel": "THE GATE AND THE BELL", "zeile": "One keeps you in. The other counts how long.", "wer": [2, 5], "braucht": ["tor", "glocke"], "raum": "burg", "zug": [[["sprung", 1.2]], [["laeuten", 1.15]]], "nach": .8},
	{"k": "kopien", "titel": "THE COPY AND THE HAND", "zeile": "Neither of them moves on its own.", "wer": [6, 9], "braucht": ["weiss", "spieler"], "raum": "buehne", "zug": [[["federn", .85], ["zug", .6]], [["sturz", 1.3]]], "nach": .9},
	{"k": "gesichter", "titel": "NO FACE, NO ENDING", "zeile": "One forgets everything. The other writes it down.", "wer": [13, 15], "braucht": ["archivar", "regent"], "raum": "thronsaal", "zug": [[["federn", .9], ["federn", .6]], [["sturz", 1.25]]], "nach": 1.},
	{"k": "bild", "titel": "THE ORDER AND THE BRUSH", "zeile": "Stand still. No. Hold that. No.", "wer": [10, 11], "braucht": ["shogun", "maler"], "raum": "zelt", "zug": [[["halt", 1.15]], [["strich", 1.]]], "nach": 1.35}]
static var wahl := 0
static func offen(i: int) -> bool: return Werk.fest or (ALLE[i]["braucht"] as Array).all(func(k: String) -> bool: return int(Stimmen.gewonnen.get(k, 0)) > 0 or Werk.taten.has(k))
static func zeit(i: int) -> float: return float((Werk.beste["duo"] as Dictionary).get(ALLE[i]["k"], 0.))
static func text(i: int) -> String:
	if offen(i): return ALLE[i]["zeile"]
	return "Beat both of them on the road first."
var sp: Spiel; var g: Array = [null, null]; var dran := 0; var zuege := 0; var ruhe := 0.; var zweiter: Samurai = null; var zweiterT := 0.; var allein_ := false; var gemeinsam := 0
func _init(s: Spiel) -> void: sp = s
func daten() -> Dictionary: return ALLE[wahl]
func bereite(L: Lauf) -> void:
	var D := daten(); var n := sp.ninja; L.gaben = {"bersten": 1, "schaerfe": 1, "herz": 1}; n.maxLeben += 2; n.leben = n.maxLeben; n.maxFlaschen += 1; n.flaschen = n.maxFlaschen; L.raum = D["raum"]; L.stufe = 1; L.art = 0; L.route.append(0); L.wellen.clear(); L.folge = ""; L.phase = Lauf.KAMPF; sp.raum(L.raum); sp.pause = 0.; sp.zuSpawnen = 0; sp.anzeige.hinweis = 0.; L.erlittenVor = n.erlitten
	sp.nach(.5, _komm)
# Erst der zweite, still an seinem Platz, dann der erste mit seinem Auftritt: eine Kamerafahrt reicht
func _komm() -> void:
	if sp.lauf.paar != self: return
	for i: int in [1, 0]: sp.naechsterRang = daten()["wer"][i]; sp._spawne(); var x: Samurai = sp.gegner.back(); g[i] = x; x.punkte = 2; x.punkteMax = 2; if i == 1: x.set("szene", ""); x._los(); x.setze("da", 1.); x.luft = 0.; x.direkt = false; x.global_position = sp.halte(Vector3(3.9, 0, -5.4), .9) * Vector3(1, 0, 1); x.yaw = PI; x.warte = 4.
func lebt(i: int) -> bool: var x: Variant = g[i]; return is_instance_valid(x) and x.zustand != Samurai.TOT and not x.todgeweiht and x in sp.gegner
func takt(dt: float) -> void:
	if g[0] == null: return
	ruhe += dt; var a := lebt(0); var b := lebt(1)
	if a != b:
		if allein_: return
		allein_ = true; zweiter = null; var x: Samurai = g[0 if a else 1]; x.warte = 2.; x.marke = false; var n := sp.ninja; n.leben = mini(n.leben + 2, n.maxLeben); n.flaschen = mini(n.flaschen + 1, n.maxFlaschen); sp.klang.spiel("gong", x.global_position, -2., .7); sp.druckwelle(x.global_position * Vector3(1, 0, 1), 5., Spiel.GOLD, .7, true); sp.anzeige.meldung("One left", "Two wounds closed, one flask filled. The other one saw it."); return
	if not a: return
	# Waehrend einer faellt, aufsteht oder offen steht, sieht der andere zu
	for i in 2: if (g[i] as Samurai).zustand in [Samurai.EIGEN, Samurai.FINAL, Samurai.OFFEN]: var y: Samurai = g[1 - i]; y.warte = maxf(y.warte, .7); y.marke = false; zweiter = null
	for x: Samurai in g: if x.zustand in [Samurai.AUS, Samurai.SCHLAG]: ruhe = 0.
	if zweiter == null: return
	zweiterT -= dt; if zweiterT <= 0. and zweiter.zustand in [Samurai.NAH, Samurai.KREIS, Samurai.WEH, Samurai.BLOCK]: var z := zweiter; zweiter = null; _greif(z, daten()["zug"][g.find(z)])
	elif zweiterT < -1.2: zweiter = null
func darf(x: Samurai) -> bool:
	if allein_ or g[0] == null: return true
	var i := g.find(x); if i < 0: return true
	var y: Samurai = g[1 - i]; if zweiter != null or y.marke or y.zustand in [Samurai.AUS, Samurai.SCHLAG, Samurai.EIGEN, Samurai.FINAL, Samurai.OFFEN]: return false
	if i != dran and ruhe < 2.4: return false
	dran = 1 - i; zuege += 1; if zuege % 4 == 0: _gemeinsam(); return false
	return true
func _gemeinsam() -> void:
	gemeinsam += 1; var D := daten(); var A: Samurai = g[0]; if A.zustand not in [Samurai.NAH, Samurai.KREIS]: return
	for x: Samurai in g: sp.zeichen(x.global_position + Vector3(0, 3.6, 0), 14, 1., 1., false).set_meta("an", x)
	sp.klang.spiel("gong", A.global_position, -3., 1.3); _greif(A, D["zug"][0]); zweiter = g[1]; zweiterT = D["nach"]; zweiter.warte = 3.; zweiter.marke = false
func _greif(x: Samurai, kette: Array) -> void: x.marke = false; x.kettenI = 0; x.kette = kette.duplicate(); x._hole_aus()
