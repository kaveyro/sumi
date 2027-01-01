class_name Zwilling extends Schatten
# The Pale Twin, der Meister des White Pass: die andere Haelfte von The Shade, nie mit Tusche gefuellt. Sie steht auf leerem Papier, und sie traegt die Gaben deines letzten Laufs
const ABLAUF_Z := [
	[[["quer", .5], ["quer", .36], ["hoch", .5]], [["zug", .84], ["quer", .44]], [["federn", .74]], [["sturz", 1.2]], [["quer", .46], ["zug", .6]], [["tanz", .8]], [["stich", .98]]],
	[[["zug", .7], ["zug", .44], ["zug", .44]], [["federn", .6], ["federn", .44], ["zug", .56]], [["quer", .42], ["quer", .3], ["quer", .3], ["stich", .9]], [["sturz", 1.05], ["tanz", .6]], [["sturm", .85]], [["tanz", .66], ["zug", .6]]],
	[[["zug", .6], ["zug", .38], ["zug", .38], ["stich", .8]], [["sturm", .75], ["sturz", .95]], [["quer", .38], ["quer", .27], ["quer", .27], ["quer", .27], ["hoch", .46]], [["federn", .5], ["zug", .44], ["federn", .44]], [["tanz", .58], ["sturz", .9]]]]
const KURZ := {Lauf.KLINGE: "Blade", Lauf.WIND: "Wind", Lauf.LICHT: "Seal", Lauf.BLUT: "Blood", Lauf.HERZ: "Heart", Lauf.NADEL: "Needle"}
var schulen: Array[int] = []; var tarn := 0.; var papier := 0; var traegt := ""
# Die zwei staerksten Schulen des letzten Laufs. Ohne letzten Lauf: Klinge und Nadel
static func erbe() -> Array[int]:
	var S: Array[int] = []; var K: Array = Werk.letzte.keys(); K.sort_custom(func(a: int, b: int) -> bool: return int(Werk.letzte[a]) > int(Werk.letzte[b]) if int(Werk.letzte[a]) != int(Werk.letzte[b]) else a < b)
	for k: int in K: if KURZ.has(k) and S.size() < 2: S.append(k)
	for k: int in [Lauf.KLINGE, Lauf.NADEL]: if S.size() < 2 and not k in S: S.append(k)
	return S
func _ketten() -> Array: return ABLAUF_Z[abschnitt]
func _gestalt() -> void:
	super(); rang = 6; wer = 19; titel = "THE PALE TWIN"; leben_ = [90., 102., 74.]; punkte = 3; punkteMax = 3; musik_ = "zwilling"; ton_ = Vector3(1., .12, .1); schulen = erbe(); papier = 4 if Lauf.HERZ in schulen else 0
	lebenMax = _kraft(0); leben = lebenMax; tausche("samurai_zwilling", "kopf_zwilling", "kodachi"); setze("akzent", Vector3(.8, .03, .05)); setze("glut", Vector3(1., .16, .12)); setze("da", 0.); scale = Vector3.ONE * 1.1; traegt = "%s and %s" % [KURZ[schulen[0]], KURZ[schulen[1]]]
func auftritt() -> void: super(); sp.blicke(Vector3(0, 0, -3.), 3., -24., 10.); sp.ninja.unverwundbar = 3.2
func _szene(dt: float) -> Vector3:
	if szene == "maske": return super(dt)
	var n := sp.ninja; var o := global_position; o.y = 0.; n.unverwundbar = maxf(n.unverwundbar, .3); luft = 0.; yaw = lerp_angle(yaw, Ninja.winkel(n.global_position - o), 1. - exp(-dt * 6.))
	setze("da", smoothstep(.0, .2, t)); setze("tarn", 1. - smoothstep(.5, 1.5, t)); zeigt = t > 1.5      # erst nur ein Schatten auf dem Papier, dann sie selbst
	if _bei(.5): sp.klang.spiel("einzug", o, -1., .7)
	if _bei(1.5): sp.anzeige.boss("THE PALE TWIN", "It kept your last gifts:  %s." % traegt); sp.anzeige.einbl.zeige(20, false, true); sp.klang.spiel("gong", o, 0., 1.3); sp.klang.ziel = 1.; _stiebe(o + Vector3(0, 1., 0), 24, 1.5)
	if t > 3.1: _los(); sp.vor("twin")
	altT = t; return Vector3.ZERO
func steht_auf(d: Vector3) -> void: super(d); papier = 5 if Lauf.HERZ in schulen else 0
func _waehle_kette() -> void:
	super(); if probe != "": return
	if Lauf.NADEL in schulen and kette[0][0] != "federn" and global_position.distance_to(sp.ninja.global_position) > 4. and randf() < .6: kette.push_front(["federn", .55])
	if Lauf.WIND in schulen and kette[-1][0] in ["quer", "hoch"] and randf() < .7: kette.append(["zug", .5])
func _schlaegt(ab: float) -> void:
	var o := global_position; o.y = 0.; super(ab)
	if schlagart == "zug" and Lauf.WIND in schulen: sp.nach(.35, func() -> void: if lebt(): falle(o, .5, 1.5, ""), self)      # wo sie losstuermt, schlaegt ein Schatten nach
func _schneide() -> void:      # Sichel aus Papier, laesst sich zurueckschlagen
	var d := Ninja.richt(yaw); var o := global_position + Vector3(0, 1.05, 0); schiesse(o + d * .8, d, 13., "kunai"); (geschosse.back()["m"] as Node3D).visible = false; var h := Hieb.neu(sp, self, Basis(Vector3.UP, yaw), 1.05, -56, 56, 1.5, .7, .8); h.wer = null; h.flug = d * 13.; h.faerbe(ton_)
func _trifft(n: Ninja) -> void:
	var l0 := n.erlitten; super(n); if n.erlitten == l0: return
	if Lauf.BLUT in schulen: leben = minf(lebenMax, leben + lebenMax * .07); sp.zeichen(global_position + Vector3(0, 2.4, 0), Lauf.BLUT, .7, .8, false); sp.klang.spiel("platsch", global_position, -5., .8)
func treffer(schaden: float, richtung: Vector3, hiebdir: Vector3, ebene: Basis, hoehe: float, wucht: float) -> void:
	if papier > 0: papier -= 1; schaden *= .25; sp.druckwelle(global_position + Vector3(0, 1.1, 0), 1.2, Vector3(1., .9, .7), .35); sp.klang.spiel("splitter" if papier == 0 else "laut_papier", global_position, -2.)
	super(schaden, richtung, hiebdir, ebene, hoehe, wucht)
var hiebI := -1
func _process(dt: float) -> void:
	super(dt); if zustand == EIGEN or zustand == TOT: return
	var heimlich := abschnitt >= 1 and zustand in [NAH, KREIS] and not marke and bann <= 0. and siegel == 0; tarn = move_toward(tarn, .9 if heimlich else 0., dt * (1.6 if heimlich else 8.)); setze("tarn", tarn)
	if zustand == SCHLAG and getan and hiebI != angriffe and schlagart in ["quer", "hoch"] and kettenI + 1 >= kette.size():
		hiebI = angriffe; if Lauf.KLINGE in schulen: _schneide()
		if Lauf.LICHT in schulen: for i in 2 + abschnitt: falle(sp.ninja.global_position + Vector3(randf_range(-1.6, 1.6), 0, randf_range(-1.6, 1.6)) * minf(i, 1), .95 + .22 * i, 1.5, "")
