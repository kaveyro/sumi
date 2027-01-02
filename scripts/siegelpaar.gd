class_name Siegelpaar extends RefCounted
# Zwei verschiedene Siegel auf einem Gegner. Das erste hinterlaesst fuer ein paar Sekunden seinen Abdruck, das zweite zuendet beide.
# Der Ninja traegt erst ein Siegel, ab dem vierten Raum bietet ein Tor des Siegelmeisters ein zweites an. Dann wechseln sie sich ab
const ARTEN := ["bersten", "bannen", "faden", "zehren"]; const HAELT := 6.
const PAARE := {      # [Name, was geschieht]
	"bannen+bersten": ["Whirlpool", "Everyone is pulled in, then it bursts."],
	"bersten+faden": ["Firecrackers", "Small bursts leap from foe to foe."],
	"bannen+faden": ["Shared Breath", "Everyone stands still and shares every wound."],
	"bersten+zehren": ["Red Rain", "It rains blood. Everyone below bleeds."],
	"bannen+zehren": ["Leech", "Holds one foe and drinks. Closes a wound of yours."],
	"faden+zehren": ["Red Thread", "Threads to everyone near. Each one gives you ink."]}
var sp: Spiel; var geteilt: Array = []; var teilT := 0.; var teilt := false; var sogT := 0.; var sogO := Vector3.ZERO; var sogK := 1; var sog: Array = []; var geheilt := false; var zuletzt := ""
func _init(s: Spiel) -> void: sp = s
func raum() -> void: geteilt.clear(); teilT = 0.; sogT = 0.; sog.clear(); geheilt = false; zuletzt = ""
static func heisst(a: String, b: String) -> String: var x := [a, b]; x.sort(); return "%s+%s" % x
# Ein neues Siegel kommt auf ihn. Brennt dort noch ein anderes, gilt es als Abdruck
func setze(g: Samurai, k: String) -> void:
	if g.siegel > 0 and g.kunst != "" and g.kunst != k: g.spur = g.kunst; g.spurT = HAELT
	g.kunst = k
# Nach dem Zuenden: passt der Abdruck, geschieht beides zusammen, sonst bleibt dieser hier stehen
func gezuendet(g: Samurai, kunst: String, k: int, o: Vector3) -> void:
	if kunst == "": return
	var p := heisst(g.spur, kunst) if g.spurT > 0. and g.spur != kunst and g.spur != "" else ""
	if not PAARE.has(p): g.spur = kunst; g.spurT = HAELT; return
	g.spur = ""; g.spurT = 0.; zuletzt = p; sp.anzeige.technik(PAARE[p][0]); sp.anzeige.gelernt("siegelpaar"); sp.tat("zweisiegel"); sp.klang.spiel("gong", o, -3., 1.5); sp.zeichen(o + Vector3(0, 2.6, 0), 28, .7, .9, false); sp.lahm = maxf(sp.lahm, .35); sp.lahmF = .3; sp.druckwelle(o, 3.4, Spiel.GOLD, .55, true)
	var w := (1. + .15 * (sp.hat(p.get_slice("+", 0)) + sp.hat(p.get_slice("+", 1)) - 2)) * (.8 + .2 * k)
	o = o * Vector3(1, 0, 1); match p:
		"bannen+bersten": sogT = .5; sogO = o; sogK = k; sog = sp.platz.nahe(o, 7.5); sp.klang.spiel("einzug", o, 0., 1.3); for x: Samurai in sog: if not sp.konter.fest(x): x.banne(.7)
		"bersten+faden": _kracher(o, 8, w)
		"bannen+faden":
			geteilt = sp.platz.nahe(o, 7.5).map(func(x: Samurai) -> Array: x.banne(1.7 if not x.boss else .9); return [x, x.leben]); teilT = 4.
			for x: Array in geteilt: sp.platz._strich(o + Vector3(0, 1.1, 0), (x[0] as Samurai).global_position + Vector3(0, 1.1, 0), Spiel.JADE, .5)
		"bersten+zehren":
			sp.fontaene(o + Vector3(0, .5, 0), 1.6); for i in 7: var z := o + Vector3.RIGHT.rotated(Vector3.UP, TAU * i / 7.) * randf_range(1.2, 3.6); sp.nach(.1 + .05 * i, func() -> void: sp.blut.lache(sp.halte(z, .4), randf_range(1., 1.7)))
			for x in sp.platz.nahe(o, 5.): sp.platz.wund(x, 2); sp.platz._stoss(x, 1.1 * w, x.global_position - o, .5)
		"bannen+zehren":
			if is_instance_valid(g) and g.lebt(): g.banne(1.6)
			for i in 5: sp.nach(.18 + .2 * i, _sauge.bind(weakref(g), .75 * w, i))
		"faden+zehren":
			for x in sp.platz.nahe(o, 7.5).slice(0, 5): sp.platz._strich(sp.ninja.global_position + Vector3(0, 1.1, 0), x.global_position + Vector3(0, 1.1, 0), Vector3(.9, .03, .06), .6); sp.platz.wund(x, 1); sp.platz._stoss(x, 1.3 * w, sp.ninja.global_position - x.global_position, .7); _tinte(.5)
func _tinte(w: float) -> void: sp.ninja.tinte = minf(sp.ninja.tinte + w, sp.ninja.maxTinte)
func _sauge(w: WeakRef, s: float, i: int) -> void:
	var g: Samurai = w.get_ref(); if sp.vorbei: return
	if g != null and g.lebt(): sp.platz._stoss(g, s, g.global_position - sp.ninja.global_position, .1); sp.platz._strich(g.global_position + Vector3(0, 1.1, 0), sp.ninja.global_position + Vector3(0, 1.1, 0), Vector3(.9, .03, .06), .4)
	_tinte(.2); if i < 4: return
	if not geheilt and sp.ninja.leben < sp.ninja.maxLeben: geheilt = true; sp.platz._heile(sp.ninja.global_position)      # einmal je Raum
	else: _tinte(.5)
func _kracher(o: Vector3, rest: int, w: float) -> void:
	var L := sp.platz.nahe(o, 6.5); if L.is_empty() or sp.vorbei: return
	var x: Samurai = L[randi() % mini(L.size(), 3)]; var z := x.global_position * Vector3(1, 0, 1); sp.platz._strich(o + Vector3(0, .9, 0), z + Vector3(0, 1.1, 0), Spiel.JADE, .35); sp.druckwelle(z, 1.5, Spiel.JADE, .3, true); sp.klang.spiel("wumm", z, -6., 1.6 + .05 * (8 - rest)); sp.funke(z + Vector3(0, 1.1, 0), 1., Spiel.JADE)
	for y in sp.platz.nahe(z, 1.5): sp.platz._stoss(y, .75 * w, y.global_position - o, .4)
	if rest > 1: sp.nach(.1, _kracher.bind(z, rest - 1, w))
func takt(dt: float) -> void:
	if sogT > 0.:
		sogT -= dt; for x: Variant in sog: if is_instance_valid(x) and (x as Samurai).lebt() and not sp.konter.fest(x): var g := x as Samurai; var r := sogO - g.global_position; r.y = 0.; if r.length() > .9: g.global_position = sp.halte(g.global_position + r.normalized() * minf(r.length() - .8, 14. * dt), g.dick)
		if sogT <= 0.: _platzt()
	if teilT > 0.:
		teilT -= dt; var G := geteilt.filter(func(x: Array) -> bool: return is_instance_valid(x[0]) and (x[0] as Samurai).lebt()); var weg := 0.; var von: Samurai = null
		for x: Array in G: var g: Samurai = x[0]; var d: float = float(x[1]) - g.leben; if d > weg: weg = d; von = g
		if weg > .05: for x: Array in G: if x[0] != von: sp.platz._stoss(x[0], weg * .35, (x[0] as Samurai).global_position - sp.ninja.global_position, .2)
		for x: Array in geteilt: if is_instance_valid(x[0]): x[1] = (x[0] as Samurai).leben
func _platzt() -> void:
	sp.druckwelle(sogO, 3.8, Spiel.JADE, .5, true); sp.klang.spiel("wumm", sogO, 3., .7); sp.ruettel = minf(sp.ruettel + .5, 1.); sp.stopp = maxf(sp.stopp, .1); sp.umkehr = .04; sp.blut.stoss(sogO + Vector3(0, .6, 0), Vector3.ZERO, 2.4, false, .4); sog.clear()
	for x in sp.platz.nahe(sogO, 3.6): sp.platz._stoss(x, 1.5 + .7 * sogK, x.global_position - sogO, 1.6)
