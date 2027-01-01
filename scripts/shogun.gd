class_name Shogun extends Reiherin
# The Shogun, der einzige im Bild, der verstanden hat: Ist es fertig, steht alles still. Sein Halt-Befehl gilt fuer jeden. Wer sich dann bewegt, wird getroffen, wer steht oder blockt, nicht
const TON_S := Vector3(1., .62, .14)
const ABLAUF_S := [
	[[["quer", .6], ["hoch", .6]], [["halt", 1.25]], [["zug", .92]], [["feger", 1.05], ["quer", .5]], [["salve", 1.05]], [["sturz", 1.3]], [["halt", 1.15], ["hoch", .62]]],
	[[["halt", 1.], ["zug", .6]], [["quer", .48], ["quer", .34], ["hoch", .52], ["feger", .95]], [["salve", .85], ["halt", .95]], [["zug", .74], ["zug", .46]], [["sturz", 1.1], ["quer", .46]], [["halt", 1.], ["halt", .8]], [["tanz", .7], ["stich", .9]]],
	[[["halt", .9], ["zug", .5], ["halt", .8]], [["quer", .42], ["quer", .3], ["quer", .3], ["feger", .85]], [["salve", .75], ["sturz", 1.]], [["zug", .6], ["zug", .38], ["zug", .38]], [["halt", .85], ["halt", .7], ["halt", .7]]]]
var halts := 0; var steif := 0.; static var erklaert := false
func _ketten() -> Array: return ABLAUF_S[abschnitt]
var gegen := 0
func _gegenschlag() -> void: kettenI = 0; gegen += 1; kette = ([[["quer", .5], ["hoch", .5]], [["halt", .95]], [["feger", .95]], [["quer", .48], ["zug", .7]]][gegen % 4] as Array).duplicate()
func _weit(k: String) -> float: return 12. if k in ["halt", "salve"] else super(k)
func _gestalt() -> void:
	super(); rang = 10; wer = 24; titel = "THE SHOGUN"; leben_ = [96., 106., 78.]; punkte = 3; punkteMax = 3; musik_ = "shogun"; ton_ = TON_S; fest = FEST + ["halt", "salve"]; satz["halt"] = Posen.reiher["sturm"]; satz["salve"] = Posen.reiher["federn"]
	lebenMax = _kraft(0); leben = lebenMax; tausche("samurai_shogun", "kopf_shogun", "nodachi"); setze("akzent", Vector3(1., .62, .12)); setze("glut", Vector3(1., .7, .2)); setze("da", 0.); scale = Vector3.ONE * 1.3; blockMax = 3; fern = 3.8; tempo_ = 4.7
	Modell.netz("samurai_shogun+kopf_shogun2", Modell.misch("samurai_shogun", "kopf_shogun2"), true)
func _stiebe(o: Vector3, zahl: int, kraft := 1.) -> void: for i in clampi(zahl / 8, 1, 4): sp.blut.stoss(o + Blut.zufall() * .3 * kraft, Vector3.UP, 1.6 * kraft, false, .45)
func auftritt() -> void: super(); sp.blicke(Vector3(0, 0, -4.4), 3.2, -24., 11.); sp.ninja.unverwundbar = 3.4
func _szene(dt: float) -> Vector3:
	var n := sp.ninja; var o := global_position; o.y = 0.; n.unverwundbar = maxf(n.unverwundbar, .3); yaw = lerp_angle(yaw, Ninja.winkel(n.global_position - o), 1. - exp(-dt * 6.)); var hin := o; luft = 0.
	match szene:
		"auftritt":      # er steht schon da, das Zelt malt sich um ihn herum
			setze("da", smoothstep(.2, 1.1, t)); zeigt = t > 1.5; if sp.gemalt.an and t < 1.6: sp.gemalt.male(Vector3(0, 0, -7.), 9. * t, 40.)
			if _bei(1.5): sp.anzeige.boss("THE SHOGUN", "When he says halt, stand still."); sp.anzeige.einbl.zeige(25, false, true); sp.klang.spiel("gong", o, 0., .6); sp.klang.ziel = 1.
			if t > 3.3: _los(); warte = .6; sp.vor("shogun")
		"maske":
			hin = von + ziel * 2. * (1. - exp(-t * 4.))
			if _bei(.5): sp.blicke(Vector3(o.x, 0, o.z + .3), 1.9, -24., 9.5)
			if _bei(1.2): var k := global_transform * D[KOPF].origin; wer = 25; tausche("samurai_shogun", "kopf_shogun2", "nodachi"); sp.funke(k + Vector3(0, .2, 0), 3.4, ton_); sp.klang.spiel("bruch", k, 3., .8); sp.klang.spiel("spalt", k, 0., .9); sp.stopp = .1; sp.umkehr = .08; sp.umkehrTon = Vector3(1., .84, .5); sp.anzeige.einbl.zeige(26, false, true); _stiebe(k, 34, 1.5)
			if _bei(1.9): sp.druckwelle(o, 4.4, ton_, .6, true); sp.klang.spiel("welle", o, 2., .8)
			if t > 2.7: _los(); warte = .5
	altT = t; return (hin - o) / maxf(dt, .001)
# Bewegt sich der Ninja?  Wache und Parade gelten als Stehen
static func ruehrt_sich(n: Ninja) -> bool: return n.zustand not in [Ninja.WACHE, Ninja.PARADE, Ninja.WEH, Ninja.TOT] and (n.zustand in [Ninja.SPRUNG, Ninja.HIEB, Ninja.IAI] or Vector2(n.v.x, n.v.z).length() > 1.3)
func _aus_eigen(dt: float, ab: float, r: Vector3) -> Vector3:
	if schlagart == "halt":
		dreh_ = 4.; if _bei(.05):
			sp.zeichen(global_position + Vector3(0, 3.9, 0), 56, ausT + .8, 1.25, false); sp.druckwelle(global_position * Vector3(1, 0, 1), 11., Vector3(.3, .7, 1.), ausT + .1, true); sp.klang.spiel("laut_tief", global_position, 3., .7)
			if not erklaert: erklaert = true; sp.anzeige.meldung("Halt", "Stand still until it passes. Guarding counts as standing.")
		altT = t; if t > ausT: zustand = SCHLAG; t = 0.; altT = -1.; start = p.duplicate(); getan = false; abgelenkt_ = false; halts += 1; steif = 1.; sp.klang.spiel("gong", global_position, 1., 1.5); sp.umkehr = .05; sp.umkehrTon = Vector3(1., .93, .8)
		return Vector3.ZERO
	if schlagart == "salve":      # die Bogenschuetzen hinter dem Zelt: Reihen von Pfeilen, zwischen den Reihen ist Platz
		dreh_ = 5.; if _bei(ausT * .45):
			var d := (sp.ninja.global_position - global_position); d.y = 0.; d = d.normalized() if d.length() > .1 else Vector3.FORWARD; var q := Vector3(-d.z, 0, d.x); var m := sp.ninja.global_position; m.y = 0.
			for j in 2 + abschnitt: for i in 5: falle(m + d * (j - .5 * (1 + abschnitt)) * 2.9 + q * (i - 2) * 1.75, ausT * .55 + .2 + .42 * j, 1.05, "pfeil" if i % 2 == 0 else "")
			sp.klang.spiel("hieb1", global_position, 0., 1.5)
		altT = t; if t > ausT: zustand = SCHLAG; t = 0.; altT = -1.; start = p.duplicate(); start[Posen.DR] = 0.; getan = true; abgelenkt_ = false
		return Vector3.ZERO
	return super(dt, ab, r)
func _schlag_eigen(dt: float, ab: float, r: Vector3) -> Vector3:
	if schlagart == "halt":
		dreh_ = 0.; var n := sp.ninja; if not getan and t > .14 and ruehrt_sich(n):
			getan = true; n.unverwundbar = 0.; var z := n.global_position; sp.fontaene(z, 1.1); sp.klang.spiel("iai", z, 1., .8); var h := Hieb.neu(sp, self, Basis(Vector3.UP, Ninja.winkel(r)), 1.1, 0, 0, 1, .7, .5, 5.); h.wer = null; h.faerbe(Spiel.GOLD); h.global_position = z + Vector3(0, 1.1, 0) - r * 2.5; n.treffer(global_position, 1)
		altT = t; if zustand != SCHLAG: return Vector3.ZERO
		if t > .8:
			steif = 0.; if not getan: getan = true; haltung -= 2.; haltungT = 2.2; sp.druckwelle(n.global_position, 1.8, Spiel.JADE, .4, true); sp.klang.spiel("parade", n.global_position, -6., .8)      # wer stehen bleibt, bringt ihn aus der Ruhe
			if haltung <= 0.: brich(); return Vector3.ZERO
			if kettenI + 1 < kette.size(): kettenI += 1; _hole_aus()
			else: _los()
		return Vector3.ZERO
	if schlagart == "salve":
		dreh_ = 4.; altT = t; if t > .55:
			if kettenI + 1 < kette.size(): kettenI += 1; _hole_aus()
			else: _los(); warte = .7
		return Vector3.ZERO
	return super(dt, ab, r)
func gefaehrlich() -> bool: return true if schlagart == "salve" and zustand in [AUS, SCHLAG] else super()
func rest() -> float:
	if eigen and schlagart == "halt" and zustand in [AUS, SCHLAG]: return maxf(0., ausT - t + .14) if zustand == AUS else (0. if not getan else 9.)
	return super()
func reicht(o: Vector3) -> bool: return true if eigen and schlagart in ["halt", "salve"] else super(o)
