class_name Uebung
# Der Uebungsraum hinter dem Studio: Gegner, Waffe und Gaben frei waehlbar, Zeitlupe, und nach jedem Hieb steht da, wie gut die Parade sass. Zaehlt fuer nichts
const GEGNER := [["Samurai", 0, "."], ["Spearman", 0, "S"], ["Archer", 0, "B"], ["Gate Shield", 0, "D"], ["Drowned", 0, "E"], ["Bell Monk", 0, "M"], ["Snow Runner", 0, "L"], ["Wolf", 0, "W"], ["Avalanche Bearer", 0, "A"], ["Puppet", 0, "P"], ["Fan Dancer", 0, "T"], ["Reader", 0, "Q", "spieler"], ["Ash Hound", 0, "G", "spieler"], ["Oni Captain", 1, ""], ["The Heron", 3, "", "reiher"], ["The Gatekeeper", 2, "", "tor"], ["The Shade", 4, "", "schatten"], ["The Landslide", 7, "", "weiss"], ["The Drowned Bell", 5, "", "glocke"], ["The Pale Twin", 6, "", "weiss"], ["The Understudy", 8, "", "spieler"], ["The Puppeteer", 9, "", "spieler"], ["The Last Reader", 12, "", "archivar"], ["The Archivist", 13, "", "archivar"], ["Courtier", 0, "I", "archivar"], ["Empty Robe", 0, "F", "archivar"], ["The Chamberlain", 14, "", "regent"], ["The Faceless Regent", 15, "", "regent"], ["Harpooner", 0, "J", "regent"], ["Pearl Diver", 0, "N", "regent"], ["The Helmsman", 16, "", "faehrmann"], ["The Ferryman", 17, "", "faehrmann"], ["Draft", 0, "U", "shogun"], ["The Shogun", 10, "", "shogun"], ["The Painter", 11, "", "maler"]]
const HIEBE := [["anything", ""], ["overhead", "hoch"], ["side cut", "quer"], ["sweep", "feger"], ["thrust", "stich"]]
const TEMPO := [["100%", 1.], ["70%", .7], ["50%", .5], ["30%", .3], ["slow before each blow", 1.]]
static var w := {"gegner": 0, "fassung": 0, "zahl": 0, "hieb": 0, "waffe": "", "form": 0, "umbau": 0, "siegel": 0, "p0": 0, "p1": 0, "p2": 0, "p3": 0, "tempo": 0, "wund": 0}
static func siegel() -> Array: return ["", "bersten", "bannen", "faden"]
static func platz(nr: int) -> Array: return [""] + Platz.WO.keys().filter(func(k: String) -> bool: return Platz.WO[k] == nr)
static func umbauten() -> Array: return [""] + Lauf.GABEN.keys().filter(func(k: String) -> bool: return Lauf.GABEN[k][0] == Lauf.UMBAU and Lauf.GABEN[k][5] == waffe())
static func waffe() -> String: return w["waffe"] if Werk.WAFFEN.has(w["waffe"]) else Werk.waffe
# Meister stehen erst zur Wahl, wenn man ihnen begegnet ist
static func darf(i: int) -> bool: return GEGNER[i].size() < 4 or Werk.fest or int(Stimmen.gewonnen.get(GEGNER[i][3], 0)) + int(Stimmen.verloren.get(GEGNER[i][3], 0)) > 0 or Werk.taten.has(GEGNER[i][3])
static func dreh(k: String, d: int) -> void:
	match k:
		"gegner": w[k] = posmod(int(w[k]) + d, GEGNER.size()); while not darf(w[k]): w[k] = posmod(int(w[k]) + d, GEGNER.size())
		"zahl": w[k] = posmod(int(w[k]) + d, 4)
		"hieb": w[k] = posmod(int(w[k]) + d, HIEBE.size())
		"waffe": var K := Werk.WAFFEN.keys(); w[k] = K[posmod(K.find(waffe()) + d, K.size())]; w["umbau"] = 0
		"umbau": w[k] = posmod(int(w[k]) + d, umbauten().size())
		"siegel": w[k] = posmod(int(w[k]) + d, 4)
		"tempo": w[k] = posmod(int(w[k]) + d, TEMPO.size())
		"wund", "fassung": w[k] = 1 - int(w[k])
		"form": w[k] = posmod(int(w[k]) + d, 3)
		_: w[k] = posmod(int(w[k]) + d, platz(int(k.substr(1))).size())
static func _gabe(id: String) -> String: return "none" if id == "" else str(Lauf.GABEN[id][1])
static func wert(k: String) -> String:
	match k:
		"gegner": return GEGNER[w[k]][0]
		"fassung": return "second" if int(w[k]) == 1 else "first"
		"zahl": return "one" if int(GEGNER[w["gegner"]][1]) > 0 else ["one", "two", "three", "four"][w[k]]
		"hieb": return HIEBE[w[k]][0] if str(GEGNER[w["gegner"]][2]) == "." else "anything"
		"waffe": return Werk.WAFFEN[waffe()]["name"]
		"form": return Formen.wie(waffe(), int(w[k]))["haltung"] if int(w[k]) > 0 else "first"
		"umbau": return _gabe(umbauten()[w[k]])
		"siegel": return _gabe(siegel()[w[k]])
		"tempo": return TEMPO[w[k]][0]
		"wund": return "count" if int(w[k]) == 1 else "cost nothing"
	return _gabe(platz(int(k.substr(1)))[w[k]])
static func satz(k: String) -> String:
	match k:
		"gegner": return "Who stands across from you. Masters appear once you have met them."
		"fassung": return "Ten masters come back changed once you have beaten them often enough."
		"zahl": return "How many at once."
		"hieb": return "Samurai can be told to use a single blow, over and over."
		"waffe": return "Any weapon, even one you have not unlocked yet."
		"form": return Formen.wie(waffe(), int(w[k]))["satz"] if int(w[k]) > 0 else "Win a boss duel with a weapon for its second stance. The last masters leave a third."
		"umbau": var u: String = umbauten()[w[k]]; return "How the Inkstone reforged it." if u == "" else str(Lauf.GABEN[u][3])
		"siegel": var s: String = siegel()[w[k]]; return "Which seal you carry." if s == "" else str(Lauf.GABEN[s][3])
		"tempo": return "Slow the whole fight, or only the moment before steel arrives."
		"wund": return "Whether their blows can bring you down."
	var g: String = platz(int(k.substr(1)))[w[k]]; return "The gift on your %s." % str(Platz.NAMEN[int(k.substr(1))]).to_lower() if g == "" else str(Lauf.GABEN[g][3])

var sp: Spiel; var kommtT := .8; var wann := -9.; var marken: Array[Dictionary] = []
func _init(s: Spiel) -> void: sp = s
func bereite(L: Lauf) -> void:
	var n := sp.ninja; n.ruestung(waffe()); L.gaben = {}; for k: String in ["umbau", "siegel", "p0", "p1", "p2", "p3"]: var id := _id(k); if id != "": L.gaben[id] = mini(2, int(Lauf.GABEN[id][2]))
	n.ruestung(n.waffe); n.maxTinte = maxf(n.maxTinte, 3.); n.tinte = n.maxTinte; L.raum = "arena"; L.stufe = 6; L.art = 0; L.route.assign([0, 0, 0, 0, 0, 0]); sp.raum("arena"); n.position = Vector3(0, 0, 3.); sp.kamZiel = n.position; L.phase = Lauf.KAMPF; L.wellen.clear(); L.folge = ""; sp.anzeige.raum(6, "The Empty Court", "Nothing here counts. Try everything.", Color(.5, .85, .7))
func _id(k: String) -> String: return {"umbau": umbauten, "siegel": siegel}.get(k, platz.bind(int(k.substr(1)))).call()[w[k]]
func takt(echt: float) -> void:
	for m in marken: m["t"] += echt
	if marken.size() > 0 and float(marken[0]["t"]) > 1.7: marken.pop_front()
	if wann > 0. and sp.uhr - wann > .45: wann = -9.; _marke("no guard", 2)
	if sp.vorbei or not sp.gegner.is_empty(): return
	kommtT -= echt; if kommtT > 0.: return
	kommtT = 1.6; var n := sp.ninja; n.leben = n.maxLeben; n.innen = 0.; n.tinte = n.maxTinte; n.flaschen = n.maxFlaschen; var G: Array = GEGNER[w["gegner"]]; sp.welle += 1
	for i in (1 if int(G[1]) > 0 else 1 + int(w["zahl"])): sp.naechsterRang = int(G[1]); sp.lauf.folge = str(G[2]); sp._spawne(); if str(G[2]) == ".": (sp.gegner.back() as Samurai).probe = HIEBE[w["hieb"]][1]
func tempo() -> float:
	var x := float(TEMPO[w["tempo"]][1]); if int(w["tempo"]) == 4 and sp.drohend(sp.ninja, .42) != null: x = .28
	return x
# ---- Wie gut sass die Parade?
func _marke(s: String, art: int) -> void: marken.append({"s": s, "art": art, "t": 0.}); if marken.size() > 3: marken.pop_front()
func pariert(nach: float, fenster: float) -> void: var u := nach / maxf(fenster, .01); _marke("perfect" if u < .4 else ("good" if u < .75 else "just in time"), 0)
func geblockt(nach: float, fenster: float) -> void: _marke("too early  by %.2f s" % maxf(nach - fenster, .01) if fenster > 0. else "pressed too often", 1)
func getroffen(gold: bool) -> void:
	if gold: _marke("gold: dash, do not guard", 2)
	else: wann = sp.uhr
func gedrueckt() -> void: if wann > 0.: _marke("too late  by %.2f s" % (sp.uhr - wann), 2); wann = -9.
func male(c: Control) -> void:
	var f := Bilder.schrift("laut"); var p := sp.kam.unproject_position(sp.ninja.global_position + Vector3(0, 2.3, 0))
	for i in marken.size():
		var m := marken[i]; var t: float = m["t"]; var u := clampf(t * 9., 0., 1.) * (1. - smoothstep(1.3, 1.7, t)); if u < .05: continue
		var s := str(m["s"]).to_upper(); var b := f.get_string_size(Deutsch.t(s), HORIZONTAL_ALIGNMENT_LEFT, -1, 27).x + 34.; var o := p + Vector2(-b * .5, -46. * (marken.size() - i) - 20. * t); Bilder.kasten(c, Rect2(o, Vector2(b * u, 38.)), [Color(.02, .4, .27), Color(.03, .03, .03), Color(.8, .02, .04)][m["art"]], 3., Color(.96, .955, .945)); if u > .9: c.draw_string(f, o + Vector2(17., 29.), Deutsch.t(s), HORIZONTAL_ALIGNMENT_LEFT, -1, 27, Color(.96, .955, .945))
