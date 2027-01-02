class_name Stimmen
# Wer wann was sagt. Die Texte stehen in texte/stimmen.txt, hier liegen Auswahl und Gedaechtnis.
# Ein Gespraech kommt genau einmal, das mit dem hoechsten Vorrang zuerst. Ist keines offen, folgt ein kurzer Satz, und zwar der am laengsten nicht gehoerte.
const PFAD := "res://texte/stimmen.txt"; const ANLAESSE := ["gabe", "studio", "ankunft", "vor", "nach", "begegnung", "strich", "gemalt", "fund"]
# Name, Bild, Rahmenfarbe, Klang, Tonhoehe, Schriftzeichen
const LEUTE := {
	"inkstone": ["The Inkstone", "tuschstein", Color(.42, .62, .74), "laut_stein", .8, 29], "seller": ["The Ink Seller", "haendler", Color(.95, .66, .3), "laut_papier", 1.1, 32], "heron": ["The Heron", "reiher", Color(.86, .5, .62), "laut_glas", 1., 30],
	"gate": ["The Gatekeeper", "waechter", Color(.93, .6, .16), "laut_tief", .75, 23], "bell": ["The Drowned Bell", "glocke", Color(.35, .74, .8), "laut_tief", .6, 42], "shade": ["The Shade", "schatten", Color(.86, .36, .76), "laut_atem", 1., 33], "twin": ["The Pale Twin", "zwilling", Color(.9, .88, .84), "laut_papier", 1.35, 50],
	"puppeteer": ["The Puppeteer", "spieler", Color(.95, .72, .3), "laut_stein", .7, 55],
	"archivist": ["The Archivist", "archivar", Color(.98, .6, .22), "laut_papier", .55, 65],
	"regent": ["The Faceless Regent", "regent", Color(.7, .6, .98), "laut_atem", .55, 67], "ferry": ["The Ferryman", "faehrmann", Color(1., .74, .34), "laut_tief", .66, 71],
	"shogun": ["The Shogun", "shogun", Color(.96, .68, .2), "laut_tief", .9, 56], "painter": ["The Painter", "maler", Color(.9, .2, .16), "laut_atem", .7, 58],
	"knife": ["The Paper Knife", "messer", Color(.66, .74, .8), "laut_glas", 1.5, 16], "brush": ["The Brush", "pinselin", Color(.2, .8, .62), "laut_atem", 1.45, 17], "stamp": ["The Seal", "stempel", Color(.9, .28, .2), "laut_stein", 1.25, 18],
	"cinnabar": ["The Cinnabar", "zinnober", Color(.85, .05, .1), "laut_tropf", .9, 19], "paper": ["The Paper", "papierne", Color(.9, .84, .7), "laut_papier", .75, 20], "needle": ["The Binding Needle", "nadel", Color(.96, .76, .2), "laut_glas", 2., 46]}
# Wen man unterwegs trifft, siehe ereignis.gd
const GAESTE := {"wolf": ["The Wounded Wolf", "wolf", Color(.72, .76, .84), "laut_tief", 1.3, 52], "moench": ["The Silent Monk", "moench", Color(.45, .6, .95), "laut_tief", .9, 52], "falter": ["The Card Cheat", "tengu", Color(.7, .5, .95), "laut_papier", 1.5, 52], "laeufer": ["The Ferryman", "laeufer", Color(.45, .75, .95), "laut_atem", .75, 52], "kind": ["The Paper Child", "papierne", Color(.95, .85, .6), "laut_papier", 1.9, 52], "ertrunken": ["The Thread Seller", "ertrunken", Color(.4, .7, .8), "laut_tropf", 1.2, 52], "ronin": ["The Umbrella Maker", "ronin", Color(.5, .65, .95), "laut_stein", 1.1, 52]}
static func mensch(k: String) -> Array: return LEUTE[k] if LEUTE.has(k) else GAESTE[k]
static var G: Array[Dictionary] = []; static var K := {}
static var kennt := {}; static var treffen := {}; static var verloren := {}; static var gewonnen := {}; static var tode := 0; static var enden := 0; static var raum := 0; static var letzter := ""; static var striche: Array[int] = []; static var kommt := false; static var gehoert := {}; static var uhr := 0
static var stumm := false      # Testlaeufe ohne Gespraeche

static func lies() -> void:
	if not G.is_empty(): return
	var x := {}; var kurz := ""
	for z: String in FileAccess.get_file_as_string(PFAD).split("\n"):
		z = z.strip_edges(); if z == "" or z.begins_with("#"): continue
		if z.begins_with("= "):
			var t := z.substr(2).split("|"); x = {"id": t[0].strip_edges(), "wer": t[1].strip_edges(), "anlass": t[2].strip_edges(), "rang": int(t[3]), "wenn": _zerlege(t[4] if t.size() > 4 else ""), "zeilen": PackedStringArray()}; G.append(x); kurz = ""; continue
		if z.begins_with("+ "):
			var t := z.substr(2).split("|"); kurz = t[0].strip_edges() + "|" + t[1].strip_edges(); if not K.has(kurz): K[kurz] = []
			continue
		if kurz == "": var zl: PackedStringArray = x["zeilen"]; zl.append(z); x["zeilen"] = zl; continue
		var w := []; if z.begins_with("["): var e := z.find("]"); w = _zerlege(z.substr(1, e - 1)); z = z.substr(e + 1).strip_edges()
		(K[kurz] as Array).append([w, z])
	G.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a["rang"]) > int(b["rang"]))
# "raum>=10" -> ["raum", ">=", "10"]
static func _zerlege(s: String) -> Array:
	var r := []
	for t in s.split(",", false):
		t = t.strip_edges(); if t.begins_with("kennt:"): r.append(["kennt", ":", t.substr(6)]); continue
		for o: String in [">=", "<=", "="]: if t.contains(o): var p := t.split(o); r.append([p[0], o, p[1]]); break
	return r
static func _gilt(w: Array, f: Dictionary) -> bool:
	for x: Array in w:
		if x[1] == ":":
			if not kennt.has(x[2]): return false
		elif x[0] in ["mit", "zweit", "letzter", "kleid", "hut", "schnitt", "stoff", "geist"]:
			if str(f.get(x[0], "")) != x[2]: return false
		else:
			var a := int(f.get(x[0], 0)); var b := int(x[2])
			if (x[1] == ">=" and a < b) or (x[1] == "<=" and a > b) or (x[1] == "=" and a != b): return false
	return true
# Alles, worauf sich eine Bedingung beziehen kann
static func fakten(sp: Spiel, im_lauf: bool) -> Dictionary:
	var n := sp.ninja; var f := {"tode": tode, "enden": enden, "striche": striche.size(), "funde": Fund.zahl(), "raum": sp.lauf.stufe if im_lauf else raum, "leben": n.leben, "mit": n.waffe, "zweit": Werk.zweit, "schwur": Werk.schwur.size(), "letzter": letzter, "fassung": 1 if sp.fassung != "" or sp.gegner.any(func(g: Variant) -> bool: return is_instance_valid(g) and g.fass != null) else 0, "verflucht": 1 if sp.lauf.verflucht() else 0, "sieg": 1 if not Werk.chronik.is_empty() and Werk.chronik[0]["sieg"] else 0}
	for k: String in Tracht.an: f[k] = Tracht.an[k]
	for k: String in LEUTE: f["treffen_" + k] = treffen.get(k, 0)
	for k: String in ["reiher", "tor", "glocke", "weiss", "spieler", "archivar", "regent", "faehrmann", "schatten", "shogun", "maler", "vollendet", "offen", "weiter"]: f["t_" + k] = verloren.get(k, 0); f["s_" + k] = gewonnen.get(k, 0)
	return f
static func gespraech(wer: String, anlass: String, f: Dictionary) -> Dictionary:
	lies(); for x in G: if x["wer"] == wer and x["anlass"] == anlass and not kennt.has(x["id"]) and _gilt(x["wenn"], f): return x
	return {}
static func satz(wer: String, anlass: String, f: Dictionary) -> String:
	lies(); var best := ""; var alt := 1 << 30
	var L: Array = (K.get(wer + "|" + anlass, []) as Array).filter(func(x: Array) -> bool: return _gilt(x[0], f)); L.shuffle()
	for x: Array in L: var a := int(gehoert.get(x[1], -1)) - (3 if (x[0] as Array).size() > 0 else 0); if a < alt: alt = a; best = x[1]      # Saetze, die zur Lage passen, kommen etwas eher
	if best != "": uhr += 1; gehoert[best] = uhr
	return best
static func merke(x: Dictionary) -> void: kennt[x["id"]] = true; sichere()
static func traf(wer: String) -> void: treffen[wer] = int(treffen.get(wer, 0)) + 1
static func verlor(gegen: String, wo: int) -> void:
	tode += 1; raum = wo; letzter = gegen; kommt = true; if gegen != "": verloren[gegen] = int(verloren.get(gegen, 0)) + 1
	sichere()
static func schlug(wen: String) -> void: if wen != "": gewonnen[wen] = int(gewonnen.get(wen, 0)) + 1; sichere()
static func kam_an(wo: int) -> void: enden += 1; raum = wo; letzter = ""; kommt = true; sichere()
# Jedes Ende bringt einen Strich, jeder Weg, der zum ersten Mal gelingt, noch einen dazu
static func verdient() -> int:
	var w := 0; for k: String in Lauf.ENDMEISTER: w += 1 if int(gewonnen.get(k, 0)) > 0 else 0
	return mini(enden + maxi(0, w - 1), Gesicht.ZUEGE.size())
static func strich_offen() -> bool: return striche.size() < verdient()
static func ganz() -> bool: return striche.size() >= Gesicht.ZUEGE.size()
# Wie viele der sechs Werkzeuge haben dem Ninja schon genug erzaehlt?  Nur wer alle kennt, darf den Pinsel nehmen
const WERKZEUGE := ["knife", "brush", "stamp", "cinnabar", "paper", "needle"]
static func vertraut() -> int:
	lies(); var z := 0
	for w: String in WERKZEUGE: if G.filter(func(x: Dictionary) -> bool: return x["wer"] == w and x["anlass"] == "gabe" and kennt.has(x["id"])).size() >= 4: z += 1
	return z
static func male(welcher: int) -> void: striche.append(welcher); sichere()

static func leere() -> void: kennt = {}; treffen = {}; verloren = {}; gewonnen = {}; tode = 0; enden = 0; raum = 0; letzter = ""; striche = []; kommt = false; gehoert = {}; uhr = 0
static func lade(pruefung: bool) -> void:
	leere(); stumm = pruefung; if Werk.fest: return
	var c := ConfigFile.new(); if c.load(Werk.DATEI) != OK: return
	if not c.has_section("stimmen"):      # Spielstand aus 2.0: was schon geschah, zaehlt mit
		enden = int(c.get_value("rekord", "siege", 0)); tode = maxi(0, int(c.get_value("rekord", "laeufe", 0)) - enden); raum = int(c.get_value("rekord", "raum", 0))
		for k: String in ["reiher", "tor", "glocke", "weiss"]: if Werk.taten.has(k): gewonnen[k] = maxi(1, enden)
		return
	tode = int(c.get_value("stimmen", "tode", 0)); enden = int(c.get_value("stimmen", "enden", 0)); raum = int(c.get_value("stimmen", "raum", 0)); letzter = str(c.get_value("stimmen", "letzter", "")); kommt = bool(c.get_value("stimmen", "kommt", false))
	treffen = c.get_value("stimmen", "treffen", {}); verloren = c.get_value("stimmen", "verloren", {}); gewonnen = c.get_value("stimmen", "gewonnen", {}); striche.assign(c.get_value("stimmen", "striche", []))
	for k: String in c.get_value("stimmen", "kennt", []): kennt[k] = true
static func sichere() -> void:
	if Werk.fest: return
	var c := ConfigFile.new(); c.load(Werk.DATEI)
	for x: Array in [["tode", tode], ["enden", enden], ["raum", raum], ["letzter", letzter], ["kommt", kommt], ["treffen", treffen], ["verloren", verloren], ["gewonnen", gewonnen], ["striche", striche], ["kennt", kennt.keys()]]: c.set_value("stimmen", x[0], x[1])
	Sicherung.schreibe(c, Werk.DATEI)
