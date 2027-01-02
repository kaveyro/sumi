class_name Beiname extends RefCounted
# Selten traegt ein gewoehnlicher Gegner einen Namen und eine Eigenheit. Wer den Ninja besiegt, bekommt auch einen: er kommt im naechsten Lauf staerker wieder
# und traegt zwei Gaben bei sich, die der Ninja zuletzt hatte. Sein Stand liegt in rache und wird mit dem Profil gespeichert
const NAMEN := ["Goro", "Tetsu", "Isamu", "Hanzo", "Kuma", "Sadao", "Ryoma", "Kenji", "Shiro", "Benkei", "Jubei", "Masa", "Tora", "Ikki", "Gonpachi", "Rokuro"]
const ART := {
	"geduld": ["the Patient", "Never strikes first. Every block is followed by an answer."],
	"flink": ["the Swift", "Draws faster than anyone here, and walks faster too."],
	"fels": ["the Immovable", "No blow makes this one stagger. Break the stance."],
	"durst": ["the Thirsty", "Every wound you take closes one of theirs."],
	"laut": ["the Loud", "While this one stands, the others draw faster."],
	"zweimal": ["the Twice-Born", "Gets up again after the first finisher."],
	"dieb": ["the Light-Fingered", "Takes your mon with every hit. It is all still there when they fall."],
	"voll": ["the Ink-Filled", "Bursts on falling. Dash through the ring."]}
const SELTEN := .13; const AB := 3; const HOECHST := 5
static var rache := {}      # {name, arten, stufe, typ, wer, gaben}
static func lies(c: ConfigFile) -> void:
	rache = {}; if c == null: return
	var r: Dictionary = c.get_value("werk", "rache", {}); if not r.has_all(["name", "arten", "stufe", "typ", "wer", "gaben"]): return
	if (r["arten"] as Array).is_empty() or not (r["arten"] as Array).all(func(x: Variant) -> bool: return ART.has(x)) or str(r["typ"]).length() > 1: return
	var g := {}; for k: String in r["gaben"]: if Lauf.GABEN.has(k): g[k] = int(r["gaben"][k])
	rache = {"name": str(r["name"]), "arten": (r["arten"] as Array).duplicate(), "stufe": clampi(int(r["stufe"]), 1, HOECHST), "typ": str(r["typ"]), "wer": clampi(int(r["wer"]), 0, 2), "gaben": g}
static func schreib(c: ConfigFile) -> void: c.set_value("werk", "rache", rache)
static func heisst(D: Dictionary) -> String: return "%s %s" % [D["name"], ART[D["arten"][0]][0]]

var sp: Spiel; var will := ""; var kommt := false; var wer: Array[Samurai] = []
func _init(s: Spiel) -> void: sp = s
func _geht() -> bool: return sp.lauf.modus in ["", "rolle"] and not sp.uebung
# Beim Betreten eines Kampfraums: kommt heute jemand mit Namen?
func raum(a: int) -> void:
	will = ""; kommt = false; wer.clear(); var L := sp.lauf; var f: String = sp.argumente.get("beiname", ""); if not _geht() or a not in Lauf.SCHULEN or L.stufe < AB and f == "": return
	if f == "rache": kommt = not rache.is_empty(); return
	if f != "": will = f; return
	if L.modus == "" and not rache.is_empty() and not L.folgen.has("rache") and L.jagd == null and (L.stufe >= 6 or randf() < .4): kommt = true; return
	if not sp.pruefung and L.jagd == null and randf() < SELTEN: will = ART.keys().pick_random()
# Der Erste der ersten Welle ist es. Der Wiedergaenger bringt seine eigene Gestalt mit
func typ(w: String) -> String: return str(rache["typ"]) if kommt and sp.naechsterRang == 0 else w
func spawne(g: Samurai) -> void:
	if g.rang > 0 or g.boss or g is Strohmann or g is Puppe or g is Entwurf: return
	if kommt: kommt = false; sp.lauf.folgen["rache"] = true; _wiedersehen(g)
	elif will != "": var a := will; will = ""; benenne(g, {"name": NAMEN.pick_random(), "arten": [a], "stufe": 1}); sp.anzeige.meldung(heisst(g.bei), ART[a][1])
func benenne(g: Samurai, D: Dictionary) -> void:
	g.bei = D; var s := int(D["stufe"]); g.lebenMax *= 1.25 + .25 * s; g.leben = g.lebenMax; g.innen = 0.; g.helm = true; g.benenne(); wer.append(g)
	if hat(g, "zweimal"): g.punkte = 2; g.punkteMax = 2
	if hat(g, "flink"): g.tempo_ *= 1.3; g.wild = .7
	if hat(g, "fels"): g.lebenMax *= 1.15; g.leben = g.lebenMax; g.scale *= 1.06
	sp.klang.spiel("gong", g.global_position, -7., 1.1)
func _wiedersehen(g: Samurai) -> void:
	benenne(g, rache); g.setze("akzent", Vector3(.8, .015, .03)); sp.klang.spiel("einzug", g.global_position, -4., .8); sp.klang.ziel = 1.
	sp.anzeige.meldung(heisst(rache), "Remembers you, and carries what you lost." if int(rache["stufe"]) < 2 else "Back again, and stronger. Your gifts are still on that belt.")
static func hat(g: Samurai, a: String) -> bool: return not g.bei.is_empty() and a in g.bei["arten"]
static func ist_rache(g: Samurai) -> bool: return not g.bei.is_empty() and g.bei.has("gaben")

# ---- Eigenheiten
func takt(_dt: float) -> void:
	for g in wer:
		if not is_instance_valid(g) or not g.lebt(): continue
		if hat(g, "geduld"): g.blockMax = 1
		if hat(g, "flink"): g.hetze = .2
		if hat(g, "laut"): for x in sp.gegner: if is_instance_valid(x) and x != g: x.hetze = .2
# Der Geduldige wartet, bis man ihn anruehrt. Wer ewig wartet, den holt er sich doch
func darf(g: Samurai) -> bool: return not hat(g, "geduld") or g.get_meta("seit", 0.) > 11. or _altert(g)
func _altert(g: Samurai) -> bool: g.set_meta("seit", float(g.get_meta("seit", 0.)) + .25); return false
func fest(g: Samurai) -> bool: return hat(g, "fels")
func verletzt(von: Vector3) -> void:
	var g := Chronik.wer(sp, von); if g == null or g.bei.is_empty() or not g.lebt(): return
	if hat(g, "durst"): g.leben = minf(g.leben + g.lebenMax * .25, g.lebenMax); g.innen = 0.; sp.platz._strich(sp.ninja.global_position + Vector3(0, 1.1, 0), g.global_position + Vector3(0, 1.1, 0), Vector3(.9, .03, .06), .5); sp.klang.spiel("platsch", g.global_position, -5., 1.3)
	if hat(g, "dieb"): var m := mini(sp.lauf.mon, maxi(8, sp.lauf.mon / 5)); sp.lauf.mon -= m; g.bei["mon"] = int(g.bei.get("mon", 0)) + m; sp.klang.spiel("muenze", g.global_position, -3., 1.3); sp.anzeige.zeile("%d mon are gone. They have them." % m if m > 0 else "Your sleeve was empty already.")
func getoetet(g: Samurai) -> void:
	if g.bei.is_empty(): return
	var L := sp.lauf; var o := g.global_position * Vector3(1, 0, 1); var s := int(g.bei["stufe"]); var m := 12 + 8 * s + int(g.bei.get("mon", 0)); L.mon += m; L.monGesamt += 12 + 8 * s; sp.klang.spiel("muenze", o, -1., .9); wer.erase(g)
	if hat(g, "voll"): sp.nach(.5, func() -> void: if not sp.vorbei: sp.ring(o, 5.4, 7.); sp.druckwelle(o, 2.4, Vector3.ONE * .06, .5, true); sp.klang.spiel("platsch", o, 2., .6); sp.blut.lache(o, 2.))
	if not ist_rache(g): sp.anzeige.meldung("%s has fallen" % heisst(g.bei), "%d mon" % m); return
	var zurueck := PackedStringArray()
	for k: String in g.bei["gaben"]: if Lauf.GABEN.has(k) and L.hat(k) < int(Lauf.GABEN[k][2]): L.gib(k); zurueck.append(Lauf.GABEN[k][1])
	sp.anzeige.meldung("%s has fallen" % heisst(g.bei), "You take back %s." % " + ".join(zurueck) if not zurueck.is_empty() else "%d mon" % m); rache = {}; sp.tat("abgerechnet"); sp.druckwelle(o, 5., Spiel.GOLD, .8, true); Werk.sichere()

# ---- Wer den Ninja besiegt
static func buchstabe(g: Samurai) -> String:
	if g is Krieger and g.get_script() == Krieger: return "SBD"[clampi((g as Krieger).typ, 0, 2)]
	for x: Array in [["E", Ertrunkener], ["M", Moench], ["L", Laeufer], ["W", Wolf], ["A", Traeger], ["T", Taenzerin], ["Q", Leser], ["G", Aschehund], ["I", Hoefling], ["", Samurai]]: if g.get_script() == x[1]: return x[0]
	return "-"
func besiegt_von(g: Samurai) -> void:
	var L := sp.lauf; if g == null or L.modus != "" or sp.uebung or g.boss or g.rang > 0: return
	if ist_rache(g): rache["stufe"] = mini(int(rache["stufe"]) + 1, HOECHST); _lernt(rache); _nimm(L); L.folgen["namen"] = heisst(rache); return
	if not rache.is_empty() or L.stufe < 2: return      # einer genuegt
	var b := buchstabe(g); if b == "-": return
	var D := {"name": g.bei["name"] if not g.bei.is_empty() else NAMEN.pick_random(), "arten": (g.bei["arten"] as Array).duplicate() if not g.bei.is_empty() else [ART.keys().pick_random()], "stufe": 1, "typ": b, "wer": clampi(g.wer, 0, 2) if b == "" else 0, "gaben": {}}
	rache = D; _nimm(L); L.folgen["namen"] = heisst(D)
func _lernt(D: Dictionary) -> void:
	var A: Array = ART.keys().filter(func(x: String) -> bool: return not x in D["arten"]); if (D["arten"] as Array).size() < 3: (D["arten"] as Array).append(A.pick_random())
# Zwei Gaben, am liebsten die hoechsten. Siegelart, Umbauten und Fluechte bleiben beim Ninja
func _nimm(L: Lauf) -> void:
	var K: Array = L.gaben.keys().filter(func(k: String) -> bool: return Lauf.GABEN[k][0] in Lauf.SCHULEN and not (rache["gaben"] as Dictionary).has(k)); K.sort_custom(func(a: String, b: String) -> bool: return int(L.gaben[a]) > int(L.gaben[b]))
	for k: String in K.slice(0, maxi(0, 2 - (rache["gaben"] as Dictionary).size())): rache["gaben"][k] = 1
