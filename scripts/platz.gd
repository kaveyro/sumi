class_name Platz extends RefCounted
# Die fuenf Plaetze: Schlag, Parade, Dash, Siegel, Nadel. Jeder Meister hat fuer jeden genau eine Gabe, jeder Platz fasst nur eine.
# Dazu die Zustaende, die jeder Meister an Gegnern hinterlaesst, und die Paar-Gaben, die darauf bauen
const NAMEN := ["STRIKE", "DEFLECT", "DASH", "SEAL", "NEEDLE"]
const WO := {"wucht": 0, "w_hieb": 0, "l_hieb": 0, "opfer": 0, "h_hieb": 0, "n_hieb": 0,
	"konter": 1, "w_parade": 1, "l_parade": 1, "b_parade": 1, "geduld": 1, "n_parade": 1,
	"k_dash": 2, "schatten": 2, "l_dash": 2, "b_dash": 2, "h_dash": 2, "n_dash": 2,
	"k_siegel": 3, "w_siegel": 3, "l_siegel": 3, "b_siegel": 3, "h_siegel": 3, "n_siegel": 3,
	"k_nadel": 4, "w_nadel": 4, "l_nadel": 4, "b_nadel": 4, "h_nadel": 4, "splitter": 4}
# Zustand: [Schriftzeichen, wessen Farbe]
const LEID := {"riss": [Lauf.KLINGE, "knife"], "wisch": [Lauf.WIND, "brush"], "tusch": [Lauf.LICHT, "stamp"], "wund": [Lauf.BLUT, "cinnabar"], "falt": [Lauf.HERZ, "paper"], "fest": [Lauf.NADEL, "needle"]}
# Was die Woerter auf den Karten bedeuten
const WORTE := {"Torn": ["riss", "guards fail, and they take 15% more from your blade"], "Smudged": ["wisch", "walks and draws slower"], "Mark": ["tusch", "a mark goes off when a seal bursts nearby"], "Bleeding": ["wund", "loses life with every attack they begin"], "Folded": ["falt", "their next blow only costs internal damage"], "Pin": ["fest", "cannot move for a moment"]}
static func wort(text: String) -> String:
	for w: String in WORTE: if text.contains(w): return w
	return ""
func leiden(g: Samurai) -> Array[String]:
	var r: Array[String] = []
	if g.riss > 0.: r.append("riss")
	if g.wisch > 0.: r.append("wisch")
	if g.tusch > 0: r.append("tusch")
	if g.wund > 0: r.append("wund")
	if g.falt > 0.: r.append("falt")
	if g.bann > 0. and g.zustand == Samurai.WEH: r.append("fest")
	return r
var sp: Spiel; var krallen: Array[Dictionary] = []; var hiebN := 0; var fadenN := 0; var sprengN := 0; var rache := 0.; var kranich := 0.; var naht := 0.; var buch := 0.; var wind := 0.; var ruecken := 0.; var bahn: Array = []
func _init(s: Spiel) -> void: sp = s
func hat(k: String) -> int: return sp.hat(k)
# Was liegt auf diesem Platz?  "" = leer
func auf(nr: int) -> String:
	for k: String in sp.lauf.gaben: if WO.get(k, -1) == nr and hat(k) > 0: return k
	return ""
func neu() -> void: raeume(); hiebN = 0; fadenN = 0; sprengN = 0; rache = 0.; kranich = 0.; naht = 0.; buch = 0.; wind = 0.; ruecken = 0.
func raeume() -> void:
	for x in krallen: (x["m"] as Node).queue_free()
	krallen.clear(); bahn.clear()

# ---- Zustaende. Wer Rang hat, leidet nur halb so lange
func _da(g: Samurai) -> bool: return is_instance_valid(g) and g.lebt() and g.zustand != Samurai.KOMMT
func _lang(g: Samurai) -> float: return .6 if g.rang > 0 else 1.
func riss(g: Samurai, d: float) -> void: if _da(g): g.riss = maxf(g.riss, d * _lang(g))
func wisch(g: Samurai, d: float) -> void: if _da(g): g.wisch = maxf(g.wisch, d * _lang(g))
func falt(g: Samurai, d: float) -> void: if _da(g): g.falt = maxf(g.falt, d * _lang(g))
func wund(g: Samurai, n: int) -> void: if _da(g): g.wund = mini(g.wund + n, 3); g.wundT = 9.
func tusch(g: Samurai, n: int) -> void:
	if not _da(g): return
	if g.tusch == 0: sp.klang.spiel("blink", g.global_position, -12., .8); sp.druckwelle(g.global_position, .7, Spiel.JADE, .25, true)
	g.tusch = maxi(g.tusch, n); g.tuschT = 12.
# Festgenadelt: danach eine Weile sicher davor, sonst kommt niemand mehr zum Zug
func stecke(g: Samurai, d: float) -> bool:
	if not _da(g) or g.festT > 0. or g.zustand in [Samurai.PRALL, Samurai.OFFEN]: return false
	g.banne(d * _lang(g)); g.festT = d + (4. if g.rang > 0 else 2.); sp.klang.spiel("stich", g.global_position, -8., 1.5); return true
# Gesetzte Marke geht hoch. Davor schuetzt keine Deckung
func zuende(g: Samurai) -> void:
	if not _da(g) or g.tusch < 1: return
	var k := g.tusch; g.tusch = 0; _stoss(g, 1.8 + .9 * k, g.global_position - sp.ninja.global_position); sp.druckwelle(g.global_position + Vector3(0, 1.1, 0), 1.2, Spiel.JADE, .32); sp.klang.spiel("wumm", g.global_position, -4., 1.35); sp.stopp = maxf(sp.stopp, .05)
# Schaden an der Deckung vorbei
func _stoss(g: Samurai, s: float, d: Vector3, wucht := .8) -> void:
	if not _da(g): return
	d.y = 0.; d = d.normalized() if d.length() > .01 else Vector3.FORWARD; sp.treffer_gezaehlt(1); g.treffer(s, d, d.cross(Vector3.UP), Basis(Vector3.UP, Ninja.winkel(d)) * Basis(Vector3.BACK, deg_to_rad(randf_range(-40, 40))), randf_range(.9, 1.4), wucht)
func nahe(o: Vector3, weit: float, ohne: Samurai = null) -> Array[Samurai]:
	var r: Array[Samurai] = []; for g in sp.gegner: if g != ohne and _da(g) and Vector2(g.global_position.x - o.x, g.global_position.z - o.z).length() < weit: r.append(g)
	r.sort_custom(func(a: Samurai, b: Samurai) -> bool: return a.global_position.distance_squared_to(o) < b.global_position.distance_squared_to(o)); return r
func _heile(o: Vector3) -> void:
	var n := sp.ninja; if n.leben > 0 and n.leben < n.maxLeben: n.leben += 1; sp.klang.spiel("ting", o, -6., .8); sp.druckwelle(n.global_position, 1.2, Vector3(.9, .03, .06), .45, true)
# Ein Strich quer durchs Bild: Kreuzschnitt und Faeden
func _strich(a: Vector3, b: Vector3, ton: Vector3, dick := .5) -> void:
	var d := b - a; d.y = 0.; var h := Hieb.neu(sp, sp.ninja, Basis(Vector3.UP, Ninja.winkel(d)), 1.1, 0, 0, 1, .3, dick, maxf(d.length(), .1)); h.wer = null; h.faerbe(ton); h.global_position = Vector3(a.x, 1.1, a.z)
static func ton(wer: String) -> Vector3: var c: Color = (Stimmen.LEUTE[wer][2] as Color).srgb_to_linear(); return Vector3(c.r, c.g, c.b)

func takt(dt: float) -> void:
	rache -= dt; kranich -= dt; naht -= dt; buch -= dt; wind -= dt; ruecken -= dt
	for g: Samurai in sp.gegner.duplicate():
		if not is_instance_valid(g): continue
		g.riss -= dt; g.wisch -= dt; g.falt -= dt; g.festT -= dt; g.nagelT -= dt; g.wundT -= dt; g.tuschT -= dt
		if g.wundT <= 0.: g.wund = 0
		if g.tuschT <= 0.: g.tusch = 0
		# Wer blutet und ausholt, verliert Leben
		if g.zustand == Samurai.AUS: if not g.holte: g.holte = true; if g.wund > 0 and g.lebt(): sp.blut.stoss(g.global_position + Vector3(0, 1.1, 0), Vector3.UP, 1.1, true, .3); _stoss(g, .9 * g.wund, Ninja.richt(g.yaw), .2)
		if is_instance_valid(g) and g.zustand != Samurai.AUS: g.holte = false
	for i in range(krallen.size() - 1, -1, -1):
		var x := krallen[i]; x["t"] += dt; var o: Vector3 = x["o"]; var m: MeshInstance3D = x["m"]; var fort: bool = x["t"] > 7.; m.set_instance_shader_parameter("da", clampf(x["t"] * 8., 0., 1.) * (1. - smoothstep(6.4, 7., x["t"])))
		for g in nahe(o, .75): if g.festT <= 0. and g.luft <= 0.: fort = true; _stoss(g, .5 + .5 * hat("n_dash"), g.global_position - o, .3); stecke(g, .6 + .2 * hat("n_dash")); break
		if fort: m.queue_free(); krallen.remove_at(i)

# ---- Schlag
func hiebfaktor(g: Samurai) -> float:
	var f := 1.15 if g.riss > 0. else 1.
	if g.nagelT > 0. and hat("p_keil") > 0: f *= 2.; g.nagelT = 0.; sp.klang.spiel("stich", g.global_position, -2., .8)
	if ruecken > 0. and hat("w_parade") > 0: f *= 1.15 + .2 * hat("w_parade")
	return f
func hieb(n: Ninja, g: Samurai, letzt: bool) -> void:
	hiebN += 1
	if letzt and hat("wucht") > 0: riss(g, 2. + hat("wucht"))
	if hat("w_hieb") > 0: wisch(g, 1.6 + .5 * hat("w_hieb"))
	if hat("l_hieb") > 0: g.zaehl += 1; if g.zaehl >= 3: g.zaehl = 0; tusch(g, hat("l_hieb"))
	if hat("opfer") > 0 and n.leben <= 2: wund(g, 1)
	if hat("h_hieb") > 0 and not n.wachs: fadenN += 1; if fadenN >= [99, 20, 16, 12][hat("h_hieb")]: fadenN = 0; schild()
	if hat("n_hieb") > 0 and hiebN % (6 - hat("n_hieb")) == 0 and n.nadeln < n.maxNadeln: n.nadeln += 1; sp.klang.spiel("muenze", g.global_position, -9., 1.6)
func schild() -> void: var n := sp.ninja; n.wachs = true; sp.klang.spiel("zieh", n.global_position, -10., 1.5); sp.druckwelle(n.global_position + Vector3(0, 1.1, 0), 1., ton("paper"), .35)
# Je weniger Leben, desto haerter
func opfer() -> float: return 1. + (.06 + .06 * hat("opfer")) * clampi(sp.ninja.maxLeben - sp.ninja.leben, 0, 4) if hat("opfer") > 0 else 1.

# ---- Parade
func parade(n: Ninja, g: Samurai) -> void:
	if hat("konter") > 0: riss(g, 1. + .7 * hat("konter"))
	if hat("l_parade") > 0:
		var L := nahe(n.global_position, 7.).filter(func(x: Samurai) -> bool: return x.tusch > 0); var s := hat("l_parade")
		for x: Samurai in L: x.tusch = maxi(x.tusch, s); zuende(x)
		tusch(g, s)
	if hat("b_parade") > 0: n.innen = maxf(0., n.innen - .5 - .6 * hat("b_parade")); wund(g, 1)
	if hat("geduld") > 0: falt(g, 2. + hat("geduld"))
	if hat("n_parade") > 0: var s := hat("n_parade"); sp.nach(.08, func() -> void: if is_instance_valid(g) and not sp.vorbei: sp.wirf(n, _hin(n.global_position, g.global_position), [[], [0.], [-.12, .12], [-.2, 0., .2]][s], false))
	if hat("w_parade") > 0 and is_instance_valid(g) and g.lebt() and g.global_position.distance_to(n.global_position) < 3.6: _wechsel(n, g)
func _hin(a: Vector3, b: Vector3) -> Vector3: var d := b - a; d.y = 0.; return d.normalized() if d.length() > .01 else Ninja.richt(sp.ninja.yaw)
# Hinter den Gegner: seine Klinge geht ins Leere
func _wechsel(n: Ninja, g: Samurai) -> void:
	var von := n.global_position; var zu := sp.iai_ziel(n, g); for i in 4: n.global_position = von.lerp(zu, i / 4.); n._geist()
	n.position = zu; n.global_position = zu; n.v = Vector3.ZERO; n.ziel = _hin(zu, g.global_position); n.yaw = Ninja.winkel(n.ziel); n.unverwundbar = maxf(n.unverwundbar, .3); ruecken = 1.2; wisch(g, 1.5 + .5 * hat("w_parade")); sp.klang.spiel("sprung", zu, -5., 1.3)
func block(g: Samurai) -> void: if hat("p_buch") > 0 and buch <= 0. and g.global_position.distance_to(sp.ninja.global_position) < 4. and stecke(g, 1.): buch = 4.; _strich(sp.ninja.global_position, g.global_position, ton("needle"))
func knapp() -> void: if hat("p_falter") > 0 and kranich <= 0. and not sp.ninja.wachs: kranich = 10.; schild()

# ---- Dash
func dash_beginn(n: Ninja) -> void:
	bahn.clear(); var o := n.global_position; var s := hat("k_dash")
	if s > 0: sp.nach(.24, func() -> void: if not sp.vorbei: for g in sp.rundhieb(n.global_position, 2.1, .7 * s): riss(g, 1.5))
	if hat("schatten") + hat("m_wind") > 0: var sc := hat("schatten") + hat("m_wind"); sp.nach(.42, func() -> void: if not sp.vorbei: for g in sp.rundhieb(o, 2.1, .9 * sc): if hat("schatten") > 0: wisch(g, 2.5))
	if hat("p_blatt") > 0 and n.zustand == Ninja.HIEB: sp.nach(.02, func() -> void: if not sp.vorbei: for g in sp.rundhieb(o, 2.7, 1.3): riss(g, 2.); wisch(g, 2.))
	if hat("n_dash") > 0: for i in 2 + hat("n_dash"): var w := TAU * i / 5. + randf(); _kralle(o + Vector3(cos(w), 0, sin(w)) * (.35 + .25 * i))
	if hat("p_naht") > 0 and naht <= 0.: var L := nahe(o, 8.); if not L.is_empty(): naht = .9; sp.wirf(n, _hin(o, L[0].global_position), [0.], false)
func dash_bahn(n: Ninja) -> void:
	var l := hat("l_dash"); var b := hat("b_dash"); var h := hat("h_dash"); if l + b + h < 1: return
	for g in nahe(n.global_position, 1.9):
		if g in bahn: continue
		if l > 0: bahn.append(g); tusch(g, l)
		elif g.global_position.distance_to(n.global_position) < 1.4: bahn.append(g); if b > 0: wund(g, b); sp.blut.spritz(g.global_position + Vector3(0, 1.1, 0), n.ziel, .5)
		if h > 0 and g in bahn: falt(g, 1.5 + h)
func dash_schutz() -> float: return .12 + .12 * hat("h_dash") if hat("h_dash") > 0 else 0.
func dash_tempo(n: Ninja) -> float: return 1.15 + .1 * hat("b_dash") if hat("b_dash") > 0 and sp.blut.nass(n.global_position) else 1.
func _kralle(o: Vector3) -> void:
	if krallen.size() > 14: (krallen[0]["m"] as Node).queue_free(); krallen.remove_at(0)
	o = sp.halte(o, .2); o.y = 0.; var m := MeshInstance3D.new(); var na := "kunai" if Modell.gibt("kunai") else "pfeil"; m.mesh = Modell.netz(na, Modell.lade(na)); m.material_override = Koerper.material(); sp.add_child(m); m.set_instance_shader_parameter("akzent", ton("needle")); m.global_transform = Transform3D(Basis(Vector3.UP, randf() * TAU) * Basis(Vector3.RIGHT, PI - .5).scaled_local(Vector3.ONE * 1.5), o + Vector3(0, .22, 0)); krallen.append({"o": o, "m": m, "t": 0.})

# ---- Siegel
func siegel_gesetzt(n: Ninja, opfer_: Samurai) -> void:
	if hat("w_siegel") > 0: wind = 1.5 + hat("w_siegel"); n.dashs = 0; n.dashRuhe = 0.
	if hat("l_siegel") > 0:
		for g in nahe(n.global_position, 12., opfer_): if g.tusch > 0 and g.siegel == 0: g.tusch = 0; _strich(opfer_.global_position if is_instance_valid(opfer_) else n.global_position, g.global_position, Spiel.JADE); sp._siegle(g, mini(hat("l_siegel"), maxi(1, n.ladung)), .7)
func sprengfaktor(g: Samurai) -> float: return 1.5 if hat("p_lack") > 0 and g.wund > 0 else 1.
func gesprengt(g: Samurai, geerbt: bool) -> void:
	var o := g.global_position; var s := hat("k_siegel"); zuende(g); for x in nahe(o, 5., g): zuende(x)
	if s > 0:
		var w := randf() * PI
		for i in 2:
			var d := Vector3(cos(w + i * PI * .5), 0, sin(w + i * PI * .5)); _strich(o - d * 3.4, o + d * 3.4, ton("knife"), .7)
			for x in nahe(o, 3.6): var r := x.global_position - o; if absf(r.dot(d.cross(Vector3.UP))) < .9: riss(x, 2.5); _stoss(x, .9 * s, d, 1.)
		sp.klang.spiel("schnitt1", o, -2., .8)
	if hat("w_siegel") > 0: for x in nahe(o, 3.5): wisch(x, 1.5 + hat("w_siegel"))
	if hat("l_siegel") > 0: for x in nahe(o, 3.8): tusch(x, hat("l_siegel"))
	if hat("b_siegel") > 0 and not geerbt: wund(g, 1); sprengN += 1; if sprengN % (5 - hat("b_siegel")) == 0: _heile(o)
	if hat("h_siegel") > 0: stecke(g, .5 + .3 * hat("h_siegel")); for x in nahe(o, 3.4): falt(x, 2.5 + hat("h_siegel"))
	if hat("n_siegel") > 0 and not geerbt: _naehe(g, o)
	if hat("p_lack") > 0: for x in nahe(o, 4.): wund(x, 1)
# Faeden ziehen alle heran und halten sie fest
func _naehe(g: Samurai, o: Vector3) -> void:
	var s := hat("n_siegel")
	for x in nahe(o, 4.2 + .6 * s, g):
		var d := o - x.global_position; d.y = 0.; _strich(x.global_position, o, ton("needle")); if stecke(x, .5 + .25 * s) and not x.boss: x.v = d.normalized() * maxf(0., d.length() - 1.3) * 5.
	stecke(g, .5 + .25 * s)

# ---- Nadel
func nadel(g: Samurai, x: Dictionary, sitzt: bool) -> void:
	var o := g.global_position; var s := hat("k_nadel")
	if s > 0 and int(x.get("prall", 0)) < s: var L := nahe(o, 7., g).filter(func(y: Samurai) -> bool: return not y in (x["g"] as Array)); if not L.is_empty(): var z: Samurai = L[0]; sp.flug(o + Vector3(0, 1.15, 0), _hin(o, z.global_position), {"prall": int(x.get("prall", 0)) + 1, "g": (x["g"] as Array).duplicate(), "echt": false}); sp.klang.spiel("parade", o, -11., 1.7)
	if not sitzt or not _da(g): return
	if hat("p_keil") > 0: g.nagelT = 5.
	if g.siegel > 0 and hat("p_stempel") > 0: g.siegelF *= 1.5; g.siegelT = 0.
	elif hat("l_nadel") > 0 and g.siegel == 0 and g.zustand != Samurai.FINAL: sp._siegle(g, 1, .8); g.siegelF = .25 + .15 * hat("l_nadel")
	if hat("b_nadel") > 0: wund(g, hat("b_nadel"))
	if hat("h_nadel") > 0: falt(g, 2. + hat("h_nadel"))
# Papierschirm: die Nadel holt Pfeile aus der Luft
func fange(a: Vector3, b: Vector3) -> void:
	if hat("h_nadel") < 1: return
	for g in sp.gegner:
		if g is Krieger and is_instance_valid(g): for x in (g as Krieger).geschosse:
			if not x["zurueck"] and float(x["t"]) < 50. and Spiel.streift(a, b, x["o"], .5 + .35 * hat("h_nadel")): x["t"] = 99.; sp.funke(x["o"], 1.2); sp.klang.spiel("parade", x["o"], -5., 1.4); if hat("h_nadel") > 1: sp.ninja.nadeln = mini(sp.ninja.nadeln + 1, sp.ninja.maxNadeln)

# ---- Folgen
func verletzt() -> void: if hat("p_rache") > 0: rache = 6.
func vollendet(o: Vector3) -> void: if rache > 0.: rache = 0.; _heile(o)
func getoetet(g: Samurai) -> void:
	if hat("p_faden") < 1 or g.wund < 1: return
	var o := g.global_position; for x: Samurai in nahe(o, 9., g).slice(0, 3): sp.flug(o + Vector3(0, 1.15, 0), _hin(o, x.global_position), {"g": [g], "echt": false, "prall": 9})
