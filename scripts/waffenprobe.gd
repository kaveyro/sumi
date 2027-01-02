class_name Waffenprobe
# Drei Aufgaben je Waffe, jede bringt einen neuen Schlag. Kein neuer Knopf: er kommt aus dem Augenblick heraus.
# pause = kurz warten nach dem zweiten Hieb, antwort = Hieb gleich nach einer Parade, siegel = Hieb gleich nach dem Siegelsprung
const WANN := {"pause": "after your second blow, wait a breath, then strike", "antwort": "right after a deflect, strike", "siegel": "right after a seal dash, strike"}
const RUHE := {"pause": 1.6, "antwort": 3.5, "siegel": 1.5}
# [Name, was er tut, wann, gezaehlte Groesse, wie oft, Aufgabe]
const ALLE := {
	"katana": [["Long Breath", "A drawn cut that leaves the blade and flies on.", "pause", "tote", 60, "Fell 60 foes"], ["Turned Blade", "You vault over them and cut on the way.", "antwort", "parade", 80, "Deflect 80 blows"], ["Nine Petals", "Three turns on one foot, all around you.", "siegel", "rein", 4, "Clear 4 rooms without a wound"]],
	"nodachi": [["Felled Temple", "The ground splits wide, far ahead of you.", "pause", "gruppe", 12, "Hit three foes with one swing, 12 times"], ["Iron Gate", "The pommel first. Everyone in front is stunned.", "antwort", "bruch", 20, "Break 20 stances"], ["Mountain Wheel", "Pulls the whole crowd in, then goes round once.", "siegel", "meister", 2, "Bring 2 masters to their last breath"]],
	"kodachi": [["Swallow Pair", "Both blades fly out and cross.", "pause", "finisher", 25, "Perform 25 finishers"], ["Between the Ribs", "Over their shoulder, three cuts on the way down.", "antwort", "dash", 40, "Land 40 strikes out of a dash"], ["Rain of Cuts", "Six cuts before the first one is felt.", "siegel", "rein", 4, "Clear 4 rooms without a wound"]],
	"kusarigama": [["Undertow", "The chain sweeps round and drags everyone to you.", "pause", "fern", 50, "Hit 50 foes from three steps away"], ["Caught Wrist", "The weight flies straight and shatters a stance.", "antwort", "parade", 60, "Deflect 60 blows"], ["Black Orbit", "Sickle and weight, two wide circles.", "siegel", "gruppe", 12, "Hit three foes with one swing, 12 times"]],
	"faecher": [["Great Gust", "A wall of wind. Whoever is light goes down.", "pause", "pfeile", 20, "Send 20 arrows back"], ["Sent Home", "The fan shuts in their face and the air goes still.", "antwort", "parade", 80, "Deflect 80 blows"], ["Falling Leaves", "You leap back and let three cuts fly.", "siegel", "tote", 70, "Fell 70 foes"]],
	"pinsel": [["Full Page", "One ring of ink, and everyone in it is signed.", "pause", "tote", 60, "Fell 60 foes"], ["Correction", "A long thrust that crosses someone out.", "antwort", "siegel", 30, "Cut 30 foes with a seal dash"], ["Signature", "The name splits the ground, sealed at the end.", "siegel", "meister", 2, "Bring 2 masters to their last breath"]],
	"bogen": [["Black Rain", "Seven arrows go up. A breath later they come down on everyone ahead.", "pause", "fern", 40, "Hit 40 foes from seven steps away"], ["Parting Gift", "You leap back and leave five arrows in their face.", "antwort", "parade", 60, "Deflect 60 blows"], ["Straight Through", "One arrow through everyone, and nobody moves after it.", "siegel", "siegel", 30, "Cut 30 foes with a seal dash"]]}
static var stand := {}      # Waffe -> {Groesse: wie oft}
static var _bereit := {}; static var _nr := ""
static func lies(c: ConfigFile) -> void:
	stand = {}; _bereit = {}; if c == null: return
	var s: Dictionary = c.get_value("werk", "proben", {})
	for w: String in s: if ALLE.has(w) and s[w] is Dictionary: stand[w] = (s[w] as Dictionary).duplicate()
static func schreib(c: ConfigFile) -> void: c.set_value("werk", "proben", stand)
static func zahl(w: String, i: int) -> int: return mini(int((stand.get(w, {}) as Dictionary).get(ALLE[w][i][3], 0)), int(ALLE[w][i][4]))
static func frei(w: String, i: int) -> bool: return zahl(w, i) >= int(ALLE[w][i][4])
static func zaehl(sp: Spiel, was: String, n := 1) -> void:
	if sp.uebung or sp.lauf.ring != null or sp.lauf.modus in ["werk", "lehre", "erinnerung"]: return
	var w := sp.ninja.waffe; var vor := [frei(w, 0), frei(w, 1), frei(w, 2)]; if not stand.has(w): stand[w] = {}
	stand[w][was] = mini(int(stand[w].get(was, 0)) + n, 999)
	for i in 3: if not vor[i] and frei(w, i): sp.anzeige.meldung(ALLE[w][i][0], "New strike: %s." % WANN[ALLE[w][i][2]], true); sp.klang.spiel("gong", sp.ninja.global_position, -6., 1.3); Werk.sichere()
# Welcher besondere Schlag liegt gerade bereit? -1 keiner
static func bereit(n: Ninja, wann: String) -> int:
	if n.sp.lauf.modus in ["tag", "woche", "erinnerung"] or n.sp.uhr < float(_bereit.get(wann, -9.)) or (n.sp.lauf.modus == "lehre" and not n.sp.argumente.has("technik")): return -1
	for i in 3: if ALLE[n.waffe][i][2] == wann and (frei(n.waffe, i) or n.sp.argumente.has("technik")): return i
	return -1
# Aus dem Zustand vor dem Hieb: Name des Schlags oder leer
static func waehle(n: Ninja, war: int) -> String:
	var wann := ""
	if war == Ninja.IAI: wann = "siegel"
	elif n.sp.uhr - n.paradeU < .5: wann = "antwort"
	elif war == Ninja.FREI and n.sperre > 0. and n.kombo >= 2 and n.kombo < (n.W["folge"] as Array).size(): wann = "pause"
	if wann == "": return ""
	var i := bereit(n, wann); if i < 0: return ""
	_bereit[wann] = n.sp.uhr + float(RUHE[wann]); _nr = ALLE[n.waffe][i][0]; n.paradeU = -9.; return "t_%s%d" % [n.waffe, i]
# Ein Blinken der Klinge sagt: jetzt
static func blinke(n: Ninja, wann: String) -> void:
	if bereit(n, wann) < 0 or (wann == "pause" and (n.kombo < 2 or n.kombo >= (n.W["folge"] as Array).size())): return
	n.sp.funke(n.global_transform * (n.griff + n.klinge * .9), .7, Spiel.GOLD); n.sp.klang.spiel("blink", n.global_position, -15., 1.5)

# ---- Was die Schlaege ausser dem Treffer tun
static func wirke(n: Ninja, s: Dictionary, f: float) -> void:
	var sp := n.sp; var o := n.global_position * Vector3(1, 0, 1); var d := n.ziel; var sd := float(s["schaden"]) * f
	if s.has("sog"):
		sp.druckwelle(o, float(s["sog"]), Umbau.STAHL, .45, true); for g in sp.platz.nahe(o, float(s["sog"])):
			if g.boss or g.luft > 0.: continue
			var r := o - g.global_position; r.y = 0.; var l := r.length(); if l > 1.5: g.v = r / l * (l - 1.3) * (6. if g.rang == 0 else 3.); sp.platz._strich(g.global_position + Vector3(0, 1., 0), o + Vector3(0, 1., 0), Umbau.STAHL, .3)
	if s.has("fern"):      # [Anzahl, Winkel dazwischen, Weite, Anteil am Schaden]
		var F: Array = s["fern"]; for i in int(F[0]): fliege(sp, o, d.rotated(Vector3.UP, deg_to_rad((i - (float(F[0]) - 1.) / 2.) * float(F[1]))), float(F[2]), sd * float(F[3]), float(s["radius"]) * .8)
	if s.has("nach"):      # [Anzahl, Abstand, Weite, Anteil]: weitere Drehungen
		var N: Array = s["nach"]; for i in int(N[0]): sp.nach(float(N[1]) * (i + 1), func() -> void: if not sp.vorbei and n.zustand == Ninja.HIEB: sp.rundhieb(n.global_position * Vector3(1, 0, 1), float(N[2]), sd * float(N[3])))
	if s.has("regen"): for i in int(s["regen"]): sp.nach(.055 * (i + 1), sp._nachhieb.bind(o, d, i, sd * .34))
	if s.has("boe"): sp.umbau.boe(n)
	if s.has("sturm"): Formen.fange(sp, o, 7.)
	for g in sp.platz.nahe(o, float(s["radius"]) * sp.reichweite() + .5):
		var r := g.global_position - o; r.y = 0.; var vorn := r.length() < .7 or d.dot(r.normalized()) > .3 or s.has("ganz"); if not vorn: continue
		if s.has("banne") and not g.boss: g.banne(float(s["banne"]))
		if s.has("bruch"): g.haltung -= float(s["bruch"]); g.haltungT = 2.4; if g.haltung <= 0. and g.zustand not in [Samurai.PRALL, Samurai.OFFEN] and g.lebt(): g.brich()
		if s.has("signiert") and g.siegel == 0 and g.lebt(): sp._siegle(g, 1, .6)
# Ein Bogen, der die Klinge verlaesst und durch alles geht
static func fliege(sp: Spiel, o: Vector3, d: Vector3, weit: float, schaden: float, br: float) -> void:
	var tempo := 24.; var h := Hieb.neu(sp, sp.ninja, Basis(Vector3.UP, Ninja.winkel(d)) * Basis(Vector3.BACK, randf_range(-.2, .2)), 1.05, -62., 62., br, .75, weit / tempo + .12); h.wer = null; h.global_position = o + Vector3(0, 1.05, 0) - d * br * .5; h.flug = d * tempo; h.faerbe(Umbau.STAHL); sp.klang.spiel("iai", o, -5., 1.2); sp.welt.bahn(o, o + d * weit, .5, 2)
	for g in sp.platz.nahe(o, weit + .6):
		var r := g.global_position - o; r.y = 0.; var u := r.dot(d); if u < .8 or (r - d * u).length() > br * .75 + g.dick * .3: continue
		sp.nach(u / tempo, func() -> void:
			if is_instance_valid(h): h.blutig()
			g.riss = maxf(g.riss, .05); sp.trifft(g, schaden, d, 1.3), g)
