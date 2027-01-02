class_name Statistik
# Was das Logbuch ueber alle Laeufe weiss: wer trifft, wer toetet, in welchem Raum es endet, welche Gaben jemand nimmt und welche liegen bleiben.
# Bleibt auf dem Rechner, nichts davon geht irgendwohin. Die Zahlen sind auch die Grundlage, um Preise und Schwere nachzustellen
static var treffer := {}; static var tode := {}; static var raeume := PackedInt32Array(); static var gaben := {}; static var waffen := {}; static var laeufe := 0; static var siege := 0; static var zeit := 0.; static var lohn := 0
const ARTEN := ["", "tag", "woche", "rolle", "bosse"]; const RAUMZAHL := 20
static func leere() -> void: treffer = {}; tode = {}; raeume = PackedInt32Array(); raeume.resize(RAUMZAHL); gaben = {}; waffen = {}; laeufe = 0; siege = 0; zeit = 0.; lohn = 0
static func zaehlt(sp: Spiel) -> bool: return sp.lauf != null and sp.lauf.modus in ARTEN and not sp.uebung and not sp.titelbild and sp.lauf.phase != Lauf.ENDE and sp.lauf.paar == null
static func _zu(d: Dictionary, k: String, w := 1) -> void: d[k] = int(d.get(k, 0)) + w
static func _name(s: String) -> String:      # Gegner mit Beinamen zaehlen zusammen, sonst stuende jeder nur einmal da
	return s if s.begins_with("The ") or s.begins_with("the ") or s.begins_with("a ") or s.begins_with("an ") or s.begins_with("one ") or s.begins_with("something") else "someone with a name"
static func traf(sp: Spiel, schaden: int) -> void: if schaden > 0 and zaehlt(sp) and not sp.koop.drin: _zu(treffer, _name(sp.taeter), schaden)
static func sah(L: Lauf, k: Array[String]) -> void:
	if zaehlt(L.sp): for id in k: if Lauf.GABEN.has(id) and Lauf.GABEN[id][0] not in [Lauf.UMBAU]: var g: Array = gaben.get(id, [0, 0]); g[0] += 1; gaben[id] = g
static func nahm(L: Lauf, id: String) -> void: if zaehlt(L.sp) and gaben.has(id): gaben[id][1] = mini(int(gaben[id][1]) + 1, int(gaben[id][0]))
static func ende(L: Lauf) -> void:
	if L.modus not in ARTEN or L.sp.uebung or L.paar != null: return
	_lauf(L.sieg, L.stufe if L.modus == "" else 0, "" if L.sieg else L.sp.taeter, L.sp.ninja.waffe, L.zeit); lohn += L.lohn
static func _lauf(sieg: bool, stufe: int, durch: String, waffe: String, dauer: float) -> void:
	laeufe += 1; siege += int(sieg); zeit += dauer; var w: Array = waffen.get(waffe, [0, 0]); w[0] += 1; w[1] += int(sieg); waffen[waffe] = w
	if not sieg: if durch.length() > 3: _zu(tode, _name(durch))
	if not sieg: if stufe > 0: raeume[clampi(stufe, 1, RAUMZAHL) - 1] += 1
# Beim ersten Mal: was das Logbuch von den letzten zwanzig Laeufen noch weiss
static func _nachtrag() -> void: for x in Werk.chronik: if x["modus"] in ARTEN: _lauf(x["sieg"], int(x["stufe"]) if x["modus"] == "" else 0, str(x["durch"]), str(x["waffe"]), float(x["zeit"]))

static func lies(c: ConfigFile) -> void:
	leere(); if c == null: return
	if not c.has_section("statistik"): _nachtrag(); return
	for x: Array in [["treffer", treffer], ["tode", tode]]: var d: Variant = c.get_value("statistik", x[0], {}); if d is Dictionary: for k: Variant in d: if k is String and d[k] is int and int(d[k]) > 0: (x[1] as Dictionary)[k] = int(d[k])
	for x: Array in [["gaben", gaben, Lauf.GABEN], ["waffen", waffen, Werk.WAFFEN]]: var d: Variant = c.get_value("statistik", x[0], {}); if d is Dictionary: for k: Variant in d: if k is String and (x[2] as Dictionary).has(k) and d[k] is Array and (d[k] as Array).size() == 2 and d[k][0] is int and d[k][1] is int: (x[1] as Dictionary)[k] = [maxi(1, d[k][0]), clampi(d[k][1], 0, maxi(1, d[k][0]))]
	var r: Variant = c.get_value("statistik", "raeume", []); if r is Array: for i in mini(RAUMZAHL, (r as Array).size()): raeume[i] = maxi(0, int(r[i]))
	laeufe = maxi(0, int(c.get_value("statistik", "laeufe", 0))); siege = clampi(int(c.get_value("statistik", "siege", 0)), 0, laeufe); zeit = maxf(0., float(c.get_value("statistik", "zeit", 0.))); lohn = maxi(0, int(c.get_value("statistik", "lohn", 0)))
static func schreib(c: ConfigFile) -> void: for x: Array in [["treffer", treffer], ["tode", tode], ["raeume", Array(raeume)], ["gaben", gaben], ["waffen", waffen], ["laeufe", laeufe], ["siege", siege], ["zeit", zeit], ["lohn", lohn]]: c.set_value("statistik", x[0], x[1])

# ---- Auswertung: [Kennung, Zahl], die groessten zuerst
static func reihe(d: Dictionary, n: int) -> Array:
	var a := []; for k: String in d: a.append([k, int(d[k])])
	a.sort_custom(func(x: Array, y: Array) -> bool: return x[1] > y[1] or x[1] == y[1] and x[0] < y[0]); return a.slice(0, n)
# Gaben nach dem Anteil, mit dem sie genommen werden. Erst ab drei Angeboten sagt das etwas
static func lieblinge(n: int, liegen := false) -> Array:
	var a := []; for k: String in gaben: if int(gaben[k][0]) >= 3: a.append([k, float(gaben[k][1]) / float(gaben[k][0]), int(gaben[k][1]), int(gaben[k][0])])
	a = a.filter(func(x: Array) -> bool: return (x[1] < .25) if liegen else (x[1] >= .4))
	a.sort_custom(func(x: Array, y: Array) -> bool: return (x[3] > y[3] if x[1] == y[1] else x[1] < y[1] if liegen else x[1] > y[1]) if x[1] != y[1] or x[3] != y[3] else x[0] < y[0]); return a.slice(0, n)
# Ein Satz, der hilft, statt nur zu zaehlen
static func rat() -> String:
	if laeufe < 3: return "A few more runs and this page has something to say."
	var t := reihe(tode, 1); if t.is_empty(): return "Nobody has stopped you yet. Swear an oath."
	var R := {"Tengu": "The Tengu strikes in quick rows. Do not answer the first one, deflect to the last.", "Oni": "The Oni lifts high and waits. Count with him, then deflect.", "Ronin": "The Ronin feints. Watch his blade, not his feet.", "Archer": "Archers first. Send the arrow back or stand behind somebody.", "Spearman": "Dash past the spear, never away from it.", "fire": "Cut a lane through the fire before you fight in it.", "tide": "When the water draws back, find high ground."}
	for k: String in R: if str(t[0][0]).ends_with(k): return R[k]
	return "%s has ended more of your runs than anyone. The Trials let you practise that duel." % (str(t[0][0]).left(1).to_upper() + str(t[0][0]).substr(1)) if str(t[0][0]).begins_with("The") else "Take the blow you know and deflect it. The rest will wait."
