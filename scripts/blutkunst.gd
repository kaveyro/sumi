class_name Blutkunst extends Node3D
# Blut ist hier Tinte. Lachen haben Ort und Menge: wer hindurchspringt, traenkt die Klinge, ein Siegel saugt sie zusammen und laesst sie als Dornen losbrechen, und auf jedem Weg tun sie etwas anderes.
# Alles, was fliesst, fuellt ausserdem die Leiste des Daemons. Ist sie voll, laesst der Ninja ihn heraus.
const MAX := 14; const KLEIN := .42; const GROSS := 2.3; const HAELT := 7.; const DORNEN := 90; const DAUER := 12.; const WANDEL := 1.05; const ROT := Vector3(.86, .02, .04)
const ART := {"": ROT, "frost": Vector3(.62, .86, 1.15), "glut": Vector3(1.2, .4, .04), "blitz": Vector3(.3, .85, 1.2)}
var sp: Spiel; var L: Array[Dictionary] = []; var hiebe := 0; var hiebeT := 0.; var getraenkt := 0; var D: Array[Dictionary] = []; var mm := MultiMesh.new(); var mi := MultiMeshInstance3D.new(); var trinkt := 0.; var nebenher := 0.
var form := false; var rest := 0.; var gewandelt := 0; var opfer := 0; var formT := 0.; var _tropf := 0.; var _stein := 0
var wut: float:
	get: return float(sp.lauf.folgen.get("wut", 0.)) if sp.lauf != null else 0.
	set(w): if sp.lauf != null: sp.lauf.folgen["wut"] = clampf(w, 0., 1.)
func _init(s: Spiel) -> void: sp = s
func _ready() -> void:
	mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = Modell.netz("blutdorn", Modell.lade("blutdorn")); mm.instance_count = DORNEN; mm.visible_instance_count = 0; mi.multimesh = mm; mi.material_override = Koerper.material(); mi.custom_aabb = AABB(Vector3(-30, -3, -30), Vector3(60, 12, 60)); add_child(mi); sp.blut.auf_lache = lache
	Modell.netz("leib_daemon+hut_daemon", Modell.misch("leib_daemon", "hut_daemon"), true)      # schon geladen, wenn er ihn zum ersten Mal ruft
func geht() -> bool: return sp.lauf != null and sp.lauf.modus not in ["lehre", "erinnerung", "werk", "duo"] and sp.ninja.kostuem.is_empty()
func raum() -> void: L.clear(); D.clear(); mm.visible_instance_count = 0; hiebe = 0; hiebeT = 0.; _ende(false); faerbe_boden()
func neu() -> void: getraenkt = 0; gewandelt = 0; opfer = 0; raum()
# Was das Blut auf diesem Weg tut
func wegart() -> String:
	if Brand.drin(sp): return "glut"
	if sp.klang.ort in Klang.KALT: return "frost"
	return "blitz" if sp.klang.ort in Klang.NASS else ""
func ton() -> Vector3: return ART[wegart()]
func faerbe_boden() -> void: if not sp.verdeck.is_empty(): sp.verdeck[0].set_shader_parameter("blut_art", float(["", "frost", "glut", "blitz"].find(wegart())))

# ---- Lachen
func lache(o: Vector3, g: float) -> void:
	o.y = 0.; g *= .62 * (1. + .01 * Koennen.w(sp.lauf, "teich")) * (1. + .3 * sp.hat("t_flut"))
	for x in L:
		var l := o.distance_to(x["o"]); if l > (g + float(x["g"])) * .85: continue      # nah genug: sie laufen zusammen
		var g0: float = x["g"]; x["g"] = minf(sqrt(g0 * g0 + g * g * .8), GROSS * (1. + .15 * sp.hat("t_flut"))); var m := o.lerp(x["o"], .5)
		if l > .5: sp.blut.bruecke(o, x["o"], minf(g, g0) * .9)
		x["o"] = (x["o"] as Vector3).lerp(o, g * g / (g * g + g0 * g0) * .6); x["t"] = 0.; if float(x["g"]) - g0 > .12: sp.blut.lachen.append({"o": m, "g": float(x["g"]) * 1.45, "t": 0., "n": 6, "w": randf() * TAU, "a": randi() % 4})
		return
	if g < KLEIN * .8: return
	if L.size() >= MAX: L.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["g"] < b["g"]); L.pop_front()
	L.append({"o": o, "g": g, "t": 0.})
func menge(o: Vector3, weit: float) -> float:
	var s := 0.; for x in L: if o.distance_to(x["o"]) < weit: s += float(x["g"]) * float(x["g"])
	return s
func naechste(o: Vector3, weit: float) -> Dictionary:
	var b := {}; for x in L: var l := o.distance_to(x["o"]) - float(x["g"]); if l < weit: weit = l; b = x
	return b
# Nimmt einer Lache Blut. Was fehlt, verschwindet auch vom Papier
func nimm(x: Dictionary, anteil: float) -> void:
	var g: float = x["g"]; var g2 := g * sqrt(1. - anteil); x["g"] = g2; sp.blut.sauge(x["o"], g * 1.75, 0. if g2 < KLEIN else g2 * 1.3); if g2 < KLEIN: L.erase(x)
# Blut fliegt in Faeden von a nach b
func faden(a: Vector3, b: Vector3, zahl: int, dauer := .34) -> void:
	for i in zahl:
		var w := randf() * TAU; var o := a + Vector3(cos(w), 0, sin(w)) * randf() * .8 + Vector3(0, .1, 0); var T := dauer * randf_range(.75, 1.2); var v := (b + Blut.zufall() * .12 - o) / T * (1. + .45 * T); v.y += 8.5 * T; sp.blut.tropfen(o, v, randf_range(.035, .085))

# ---- Die Klinge trinkt
func dash(n: Ninja) -> void:
	if not geht() or sp.lauf.phase != Lauf.KAMPF: return
	for x: Dictionary in L.duplicate():
		if n.global_position.distance_to(x["o"]) > float(x["g"]) + .3 or x.get("nr", -1) == _stein: continue
		x["nr"] = _stein; traenke(n, x); if sp.hat("t_dorn") > 0: dornen(x["o"], float(x["g"]) * .9 + .35, 5 + 2 * sp.hat("t_dorn"), .9 * sp.hat("t_dorn"))
		nimm(x, .4 if sp.hat("t_flut") == 0 else .2)
	if form: for g: Samurai in sp.gegner.duplicate(): if is_instance_valid(g) and not g in n.dashHit and g.lebt() and g.global_position.distance_to(n.global_position) < 1.35: n.dashHit.append(g); sp.klang.spiel("schnitt1", g.global_position, -3.); sp.trifft(g, 1.1, n.ziel)
func dash_beginn(n: Ninja) -> void:
	_stein += 1; if not form: return
	# Blutschritt: er zerfliesst, laesst eine Lache da und setzt sich am Ende mit einem Schlag wieder zusammen
	var o := n.global_position; lache(o, 1.15); sp.blut.lache(o, 1.1); sp.blut.stoss(o + Vector3(0, 1., 0), n.ziel, 2.2, true, .35); sp.klang.spiel("platsch", o, -3., .8)
	for i in 5: sp.nach(.035 * i, func() -> void: if n.zustand == Ninja.SPRUNG: var p := n.global_position; sp.blut.fleck(p, Vector2(1.7, .8), 4 + randi() % 4, atan2(-n.ziel.z, -n.ziel.x), .5, 1., false); for j in 8: sp.blut.tropfen(p + Vector3(randf_range(-.3, .3), randf_range(.2, 1.5), randf_range(-.3, .3)), -n.ziel * randf_range(0., 4.) + Vector3.UP * randf_range(.5, 2.5), randf_range(.03, .09)))
	sp.nach(.22, func() -> void:
		if not form or n.zustand not in [Ninja.SPRUNG, Ninja.FREI, Ninja.HIEB]: return
		var p := n.global_position; sp.blut.stoss(p + Vector3(0, 1., 0), Vector3.ZERO, 1.8, true, .3); sp.druckwelle(p, 1.7, ROT, .3, true); for g: Samurai in sp.platz.nahe(p, 1.9): var d := g.global_position - p; _trifft(g, .5, d, 1.3))
# Drei Risse nebeneinander statt eines Hiebs. 2 = ueber Kreuz, 3 = von oben
func krallen(n: Ninja, s: Dictionary, rw: float) -> void:
	var art := int(s["krallen"]); if is_instance_valid(sp.strich): sp.strich.faerbe(ROT * 1.3)
	for k: float in ([-1., 1.] if art != 2 else [-1., 1., 2.]):
		var kipp := float(s["kipp"]) if k < 2. else 180. - float(s["kipp"]); var b := Basis(Vector3.UP, n.yaw if art != 3 else Ninja.winkel(n.ziel.rotated(Vector3.UP, .2 * k))) * Basis(Vector3.BACK, deg_to_rad(kipp)); var h := Hieb.neu(sp, n, b, float(s["hoehe"]) + (.24 * k if art != 3 and k < 2. else 0.), float(s["w0"]), float(s["w1"]), float(s["radius"]) * rw * (1. - .07 * absf(k)), float(s["breite"]) * .34, .3); h.faerbe(ROT * 1.3)
# Haltung: geduckt, der Kopf voraus, Klauen gespreizt. Im Lauf haengen die Arme hinterher
func haltung(n: Ninja, q: PackedFloat32Array) -> void:
	var P := Posen; var l := n.lauf; var a := sin(sp.uhr * 5.2); q[P.HY] -= .1 + .012 * a; q[P.HN] += lerpf(14., 16., l); q[P.BN] += 12. + a * 2.5; q[P.KN] -= 20.; q[P.KW] += sin(sp.uhr * 1.7) * 9. * (1. - l) + (randf_range(-3., 3.) if fmod(sp.uhr, 1.3) < .12 else 0.)
	q[P.ZH] = 0.; q[P.LX] = lerpf(-.56, -.4, l); q[P.LY] = lerpf(-.2 + .03 * a, .06, l); q[P.LZ] = lerpf(.16, -.5, l); q[P.GW] = lerpf(-86., -150., l); q[P.GR] = lerpf(.54, .56, l); q[P.GH] = lerpf(-.24 - .03 * a, .04, l); q[P.FLX] -= .07; q[P.FRX] += .07
# Was er im Finisher in der Klaue haelt
var herzM := MeshInstance3D.new()
func halte(n: Ninja) -> void:
	var da: bool = n.zustand == Ninja.FINAL and n.fin.has("herz") and n.t > float(n.fin["herz"][0]) and n.t < float(n.fin["herz"][1]); herzM.visible = da; if not da: return
	if herzM.mesh == null: herzM.mesh = Modell.netz("herz", Modell.lade("herz")); herzM.material_override = Koerper.material(); n.add_child(herzM); herzM.set_instance_shader_parameter("akzent", ROT * .8); herzM.set_instance_shader_parameter("blut", .6)
	var H := n.D[Koerper.HANDL] as Transform3D; var s := 1.9 + .22 * maxf(0., sin(n.t * 17.)); herzM.transform = Transform3D(Basis().scaled(Vector3.ONE * s), H.origin + Vector3(0, .09, -.05)); if randf() < .5: sp.blut.tropfen(herzM.global_position, Vector3(randf_range(-.4, .4), -.4, randf_range(-.4, .4)), randf_range(.02, .05))
func traenke(n: Ninja, x: Dictionary) -> void:
	var erst := hiebe == 0; hiebe = 1 + sp.hat("t_tief"); hiebeT = HAELT; getraenkt += 1; lade(.035); faden(x["o"], n.global_position + Vector3(0, 1., 0) + n.ziel * 1.6, 26, .2); sp.blut.stoss((x["o"] as Vector3) + Vector3(0, .35, 0), n.ziel, 1.5, true, .3); sp.klang.spiel("platsch", n.global_position, -4., 1.35)
	if erst: sp.klang.spiel("zieh", n.global_position, -7., .75); sp.funke(n.global_position + Vector3(0, 1.1, 0), 1.1, ton())
	sp.anzeige.gelernt("traenk"); if sp.hat("t_trank") > 0 and getraenkt % 10 == 0 and n.leben > 0 and n.leben < n.maxLeben: n.leben += 1; sp.klang.spiel("ting", n.global_position, -4., .8); sp.blut.stoss(n.global_position + Vector3(0, 1.1, 0), Vector3.UP, 1.6, true, .4)
# Vor jedem Hieb: wieviel staerker, und was fliegt mit
func hieb(n: Ninja, f: float, letzt: bool) -> float:
	var m := 1.
	if form and letzt and not n.ausDash: var vorn := n.global_position + n.ziel * 1.9; sp.nach(.03, func() -> void: dornen(vorn, 1.9, 12, .8 * f); sp.stopp = maxf(sp.stopp, .07); sp.ruettel = minf(sp.ruettel + .4, 1.); sp.druckwelle(vorn, 2.6, ROT, .4, true))
	elif form and letzt: sp._sichel(n.global_position, n.ziel, 1.1 * f, 1.35, .6); (sp.sicheln[-1]["h"] as Hieb).blutig()
	if form and spiel() == "stachel" and not (letzt and not n.ausDash): var wo := n.global_position + n.ziel * 1.7; sp.nach(.04, func() -> void: if not sp.vorbei: dornen(wo, .8, 5, .45 * f))
	if hiebe <= 0: return m
	hiebe -= 1; m = 1.45 + .01 * Koennen.w(sp.lauf, "rotklinge"); jetzt = true; sp._sichel(n.global_position, n.ziel, .7 * f, 1.15, .42); sp.sicheln[-1]["blut"] = true; var h: Hieb = sp.sicheln[-1]["h"]; if wegart() == "": h.blutig()
	else: h.faerbe(ton())
	sp.klang.spiel("wirbel", n.global_position, -6., .8); for i in 14: sp.blut.tropfen(n.global_position + Vector3(0, 1., 0) + n.ziel * .8, n.ziel.rotated(Vector3.UP, randf_range(-.9, .9)) * randf_range(5., 12.) + Vector3.UP * randf_range(.5, 3.), randf_range(.03, .08))
	return m
var jetzt := false      # dieser Hieb traegt Blut
func getroffen(g: Samurai) -> void: if jetzt: wirke(g)
func wirke(g: Samurai, tief := true) -> void:
	if not is_instance_valid(g) or not g.lebt(): return
	match wegart():
		"frost": if g.rang == 0: g.banne(.85)
		"glut": sp.wucht.zuende(g)
		"blitz":
			if not tief: return
			for x: Samurai in sp.platz.nahe(g.global_position, 4.2, g).slice(0, 2):
				var a := g.global_position; var d := x.global_position - a; d.y = 0.; var h := Hieb.neu(sp, sp.ninja, Basis(Vector3.UP, Ninja.winkel(d)), 1.1, 0, 0, 1, .28, .32, maxf(d.length(), .2)); h.wer = null; h.faerbe(ton()); h.global_position = a + Vector3(0, 1.1, 0); sp.nach(.06, _trifft.bind(x, .6, d), x)
			sp.klang.spiel("ting", g.global_position, -8., 1.6)
		_: sp.platz.wund(g, 1)

# ---- Das Siegel reisst alles Blut an sich
func siegel(g: Samurai) -> void:
	if not geht() or g.geerbt: return
	var o := g.global_position; o.y = 0.; var M := L.filter(func(x: Dictionary) -> bool: return o.distance_to(x["o"]) < 7.5); if M.is_empty(): return
	var s := 0.; for x: Dictionary in M: s += float(x["g"]) * float(x["g"]); faden(x["o"], o + Vector3(0, .9, 0), 10 + int(14. * float(x["g"])), .2); nimm(x, 1.)
	var r := clampf(1.3 + .42 * sqrt(s), 1.3, 3.4); sp.klang.spiel("sprung", o, -2., .55); sp.anzeige.gelernt("dornen"); lade(.03 + .02 * minf(s, 3.))
	sp.nach(.2, func() -> void: dornen(o, r, 9 + int(4. * s), 1.1 + .55 * minf(s, 5.)); sp.stopp = maxf(sp.stopp, .07); sp.ruettel = minf(sp.ruettel + .4, 1.); sp.druckwelle(o, r + .5, ton(), .5, true))
# Dornen brechen im Umkreis r aus dem Boden
func dornen(o: Vector3, r: float, zahl: int, schaden: float) -> void:
	o.y = 0.; var t_ := ton(); mi.set_instance_shader_parameter("akzent", t_ * .8); mi.set_instance_shader_parameter("glut", t_ * 1.25)
	for i in zahl:
		var w := i * 2.4 + randf() * .5; var l := r * sqrt((i + .5) / zahl); var p := o + Vector3(cos(w), 0, sin(w)) * l; D.append({"o": p, "t": -.1 * l / r - randf() * .03, "h": randf_range(.75, 1.2) * lerpf(.98, .6, l / r), "w": randf() * TAU, "k": Vector3(cos(w), 0, sin(w)) * lerpf(.06, .38, l / r)})
	while D.size() > DORNEN: D.pop_front()
	sp.klang.spiel("spalt", o, -2., .8); sp.klang.spiel("bruch", o, -7., 1.3); sp.blut.stoss(o + Vector3(0, .5, 0), Vector3.ZERO, r * .9, false, .22); sp.welt.rund(o, r, 2)
	for i in 30: var w := randf() * TAU; sp.blut.tropfen(o + Vector3(cos(w), .1, sin(w)) * r * randf(), Vector3(cos(w) * 1.5, randf_range(3., 8.), sin(w) * 1.5), randf_range(.025, .07))
	sp.nach(.05, func() -> void: for g: Samurai in sp.platz.nahe(o, r + .35): _trifft(g, schaden, g.global_position - o, 1.2); wirke(g, false); lade(.015))

# Was von unten kommt oder durch das Blut springt, haelt keine Deckung auf
var durch := false
func _trifft(g: Samurai, schaden: float, d: Vector3, wucht := 1.) -> void: durch = true; sp.trifft(g, schaden, d, wucht); durch = false

# ---- Gegner und Blut
# Spaetere Wellen steigen aus den Lachen, statt aus dem Nichts zu kommen
func entsteige(o: Vector3) -> Vector3:
	if not geht() or sp.lauf.stufe < 4 or randf() < .4: return o
	for x: Dictionary in L:
		var z: Vector3 = x["o"]; var l := sp.ninja.global_position.distance_to(z); if l < 4.2 or l > 9.: continue
		nimm(x, .5); sp.blut.stoss(z + Vector3(0, .8, 0), Vector3.UP, 2.4, true, .55); sp.klang.spiel("platsch", z, 0., .6); for i in 40: var w := randf() * TAU; sp.blut.tropfen(z + Vector3(cos(w), .1, sin(w)) * .5, Vector3(cos(w), randf_range(3., 8.), sin(w)), randf_range(.03, .08))
		return sp.halte(z, .6)
	return o
# Ein angeschlagener Gegner trinkt, wenn er in einer Lache steht und man ihn laesst
func _trinker() -> void:
	if sp.lauf.stufe < 5 or form: return
	for g in sp.gegner:
		if not is_instance_valid(g) or g.rang > 0 or g.zustand not in [Samurai.NAH, Samurai.KREIS] or g.leben > g.lebenMax * .65: continue
		var x := naechste(g.global_position, .2); if x.is_empty() or randf() > .35: continue
		g.leben = minf(g.leben + g.lebenMax * .3, g.lebenMax); g.innen = 0.; faden(x["o"], g.global_position + Vector3(0, 1.2, 0), 24, .4); nimm(x, .55); sp.klang.spiel("einzug", g.global_position, -7., 1.3); sp.funke(g.global_position + Vector3(0, 1.3, 0), 1.3, ROT); trinkt = 3.; return

# ---- Der Daemon
func lade(w: float) -> void:
	if form or not geht(): return
	var vor := wut; wut = vor + w * (1. + .01 * Koennen.w(sp.lauf, "rotdurst") + .25 * sp.hat("t_daemon")); if vor < 1. and wut >= 1.: sp.klang.spiel("gong", sp.ninja.global_position, -5., .5); sp.klang.spiel("laut_atem", sp.ninja.global_position, -3., .6); sp.druckwelle(sp.ninja.global_position, 2., ROT, .6, true)
func bereit() -> bool: return wut >= 1. and not form and geht() and not sp.gegner.is_empty() and sp.lauf.phase == Lauf.KAMPF
func ruf() -> bool:
	var n := sp.ninja
	if form: if formT > 1.2 and n.zustand not in [Ninja.FINAL, Ninja.SZENE, Ninja.IAI, Ninja.WANDEL]: flut(); return true
	if form: return false
	if not bereit() or n.zustand in [Ninja.TOT, Ninja.FINAL, Ninja.SZENE, Ninja.IAI, Ninja.WANDEL]: sp.klang.spiel("leer", n.global_position, -10.); return false
	n._merke(); n.zustand = Ninja.WANDEL; n.wandelArt = ""; n.t = 0.; n.puffer = ""; n.v = Vector3.ZERO; n.kombo = 0; n.unverwundbar = WANDEL + .5; n.innen = 0.; sp.zoom = 1.7; sp.klang.spiel("einzug", n.global_position, 1., .6); sp.anzeige.gelernt("daemon"); sp.lahm = .25; sp.lahmF = .35
	for g in sp.gegner:
		if not is_instance_valid(g): continue
		if g.boss: g.warte = maxf(g.warte, 1.4)
		else: g.banne(1.5)
	for x: Dictionary in L.duplicate(): if n.global_position.distance_to(x["o"]) < 9.: faden(x["o"], n.global_position + Vector3(0, 1., 0), 24, .5); nimm(x, .7)
	return true
# Der Augenblick, in dem es aus ihm herausbricht
func bricht_aus() -> void:
	var n := sp.ninja; var o := n.global_position; form = true; formT = 0.; gewandelt += 1; opfer = 0; rest = dauer(); Tracht.daemon = true; n.farbe(); sp.umkehr = .14; sp.umkehrTon = Vector3(1., .5, .45); sp.stopp = .14; sp.ruettel = 1.; sp.zoom = 1.9; sp.anzeige.einbl.form()
	sp.druckwelle(o, 6., ROT, .7, true); sp.druckwelle(o + Vector3(0, 1.1, 0), 2.6, ROT, .5); sp.klang.spiel("wumm", o, 4., .7); sp.klang.spiel("spalt", o, 1., .6); sp.klang.spiel("laut_tief", o, 4., .8); sp.klang.spiel("gong", o, -1., .45); sp.tat("daemon")
	for i in 7: var w := TAU * i / 7.; sp.blut.spritz(o + Vector3(0, 1.1, 0), Vector3(cos(w), .25, sin(w)), .9)
	sp.welt.rund(o, 3.4, 2); for g: Samurai in sp.platz.nahe(o, 5.5): var d := g.global_position - o; d.y = 0.; _trifft(g, 1., d, 1.5); if is_instance_valid(g) and g.lebt(): g.umgeworfen(d.normalized(), 8., 1., true)
func spiel() -> String: return Ausbau.spielart(sp.lauf, "daemon")
func dauer() -> float: return DAUER + float({"hunger": -4., "stachel": -2.}.get(spiel(), 0.)) + 3. * sp.hat("t_daemon") + Koennen.w(sp.lauf, "lange")
func macht() -> float: return 1.5 * (1. + .01 * Koennen.w(sp.lauf, "hoerner")) if form else 1.
func labt() -> void: if form: rest = minf(rest + Koennen.w(sp.lauf, "fest"), dauer())
func eile() -> float: return 1.18 if form else 1.
func weit() -> float: return 1.25 if form else 1.
# Wer ihn trifft, nimmt ihm Zeit statt Leben
func faengt(schaden: int) -> bool:
	if not form: return false
	var n := sp.ninja; rest -= 2.2 * schaden; n.unverwundbar = .45; sp.blut.stoss(n.global_position + Vector3(0, 1.1, 0), Vector3.ZERO, 1.8, true, .3); sp.klang.spiel("bruch", n.global_position, -3., .8); sp.ruettel = minf(sp.ruettel + .3, 1.); return true
func getoetet(_g: Samurai) -> void:
	lade(.05); if not form: return
	opfer += 1; rest = minf(rest + (2.7 if spiel() == "hunger" else .7), maxf(dauer(), DAUER)); faden(_g.global_position, sp.ninja.global_position + Vector3(0, 1., 0), 20, .3); if opfer % 4 == 0 and sp.ninja.leben > 0 and sp.ninja.leben < sp.ninja.maxLeben: sp.ninja.leben += 1; sp.klang.spiel("ting", sp.ninja.global_position, -5., .7)
# Der letzte Ausbruch: alles auf einmal. Je mehr Zeit uebrig war, desto schwerer
func flut() -> void:
	var n := sp.ninja; rest = maxf(rest, 1.); n._merke(); n.zustand = Ninja.WANDEL; n.wandelArt = "flut"; n.t = 0.; n.puffer = ""; n.v = Vector3.ZERO; n.kombo = 0; n.unverwundbar = 1.6; sp.zoom = 1.2; sp.klang.spiel("laut_tief", n.global_position, 2., 1.1); sp.klang.spiel("einzug", n.global_position, -1., .7); for i in 3: var w := TAU * i / 3.; faden(n.global_position + Vector3(cos(w), 0, sin(w)) * 3.5, n.global_position + Vector3(0, 1., 0), 10, .3)
# Er schlaegt auf
func flute() -> void:
	if not form: return
	var n := sp.ninja; var o := n.global_position; o.y = 0.; var s := 2. + .32 * rest; sp.stopp = .12; sp.umkehr = .08; sp.umkehrTon = Vector3(1., .5, .45); sp.zoom = 1.4; sp.klang.spiel("wumm", o, 4., .6); sp.klang.spiel("wirbel", o, 0., .6); n.unverwundbar = 1.1; if n.leben > 0: n.leben = mini(n.leben + Koennen.w(sp.lauf, "ebbe") + int(spiel() == "wort"), n.maxLeben)
	dornen(o, 2.2, 14, s); for i in 2: sp.nach(.12 + .13 * i, func() -> void: _kranz(o, 3.5 + 1.5 * i, 16 + 8 * i, s * (.8 - .2 * i)))
	_ende(true)
func _kranz(o: Vector3, r: float, zahl: int, schaden: float) -> void:
	for i in zahl: var w := TAU * i / zahl + randf() * .2; D.append({"o": o + Vector3(cos(w), 0, sin(w)) * (r + randf_range(-.4, .4)), "t": -randf() * .05, "h": randf_range(.75, 1.05), "w": randf() * TAU, "k": Vector3(cos(w), 0, sin(w)) * .4})
	while D.size() > DORNEN: D.pop_front()
	sp.druckwelle(o, r + .6, ROT, .5, true); sp.klang.spiel("spalt", o, -1., .9); sp.ruettel = minf(sp.ruettel + .35, 1.); sp.welt.rund(o, r + .5, 2); for g: Samurai in sp.platz.nahe(o, r + .9): if g.global_position.distance_to(o) > r - 1.: _trifft(g, schaden, g.global_position - o, 1.4)
func _ende(laut: bool) -> void:
	if not form: return
	form = false; wut = 0.; rest = 0.; Tracht.daemon = false; var n := sp.ninja; n.farbe(); n.setze("blut", .55 * (1. - float(n.leben) / n.maxLeben)); n.schwert.set_instance_shader_parameter("blut", 0.)
	if laut: var o := n.global_position + Vector3(0, 1.1, 0); sp.blut.stoss(o, Vector3.ZERO, 2.8, true, .5); sp.blut.stoss(o, Vector3.ZERO, 2.2, false, .45); for i in 60: sp.blut.tropfen(o + Blut.zufall() * .25, Blut.zufall() * 2.4 + Vector3.UP * 2., randf_range(.03, .09), i % 3 != 0)
	if laut: sp.klang.spiel("platsch", n.global_position, 1., .7); sp.klang.spiel("laut_atem", n.global_position, -2., .8)

func takt(dt: float) -> void:
	var n := sp.ninja; jetzt = false
	for x in L: x["t"] += dt
	if hiebe > 0:
		hiebeT -= dt; if hiebeT <= 0. or sp.vorbei: hiebe = 0
		n.schwert.set_instance_shader_parameter("blut", .95 if hiebe > 0 else 0.); _tropf -= dt; if _tropf <= 0. and hiebe > 0: _tropf = .05; sp.blut.tropfen(n.schwert.global_transform * Vector3(0, randf_range(.3, .8), 0), Vector3(0, -.5, 0) + n.v * .2, randf_range(.02, .045))
		n.links.set_instance_shader_parameter("blut", .95 if hiebe > 0 else 0.)
	nebenher -= dt; if nebenher <= 0.: nebenher = .6; if sp.lauf.phase == Lauf.KAMPF and not sp.vorbei and geht(): _trinker()
	if form:
		formT += dt; if sp.lauf.phase == Lauf.KAMPF and n.zustand != Ninja.FINAL and sp.fahrtK.is_empty(): rest -= dt
		elif sp.lauf.phase != Lauf.KAMPF: rest -= dt * 4.
		_tropf -= dt; n.schwert.set_instance_shader_parameter("blut", .95); n.links.set_instance_shader_parameter("blut", .95); sp.nassF[n.get_instance_id()] = 9
		if _tropf <= 0. and n.visible: _tropf = .03; var w := randf() * TAU; var o := n.global_position + Vector3(cos(w) * .45, randf_range(.1, 1.5), sin(w) * .45); sp.blut.tropfen(o, Vector3(-sin(w) * 1.6, randf_range(1.6, 3.6), cos(w) * 1.6) + n.v * .6, randf_range(.025, .06), randf() < .75)
		n.setze("blitz", .16 if rest < 2.5 and fmod(rest, .4) < .12 else 0.)
		if rest <= 0. and spiel() == "wort" and sp.lauf.phase == Lauf.KAMPF and n.zustand not in [Ninja.TOT, Ninja.WANDEL]:
			rest = .01; if n.zustand not in [Ninja.FINAL, Ninja.SZENE, Ninja.IAI]: flut()
		elif rest <= 0. or n.zustand == Ninja.TOT: n.setze("blitz", 0.); _ende(true)
	var k := 0
	for i in range(D.size() - 1, -1, -1): D[i]["t"] += dt; if float(D[i]["t"]) > 1.15: D.remove_at(i)
	for d in D:
		var t: float = d["t"]; if t < 0.: continue
		var u := minf(t / .07, 1.); var hoch := (1.15 - .15 * minf(t / .16, 1.)) * u * (1. - smoothstep(.8, 1.15, t)); var h: float = float(d["h"]) * maxf(hoch, .01); var k_: Vector3 = d["k"]; var y := (Vector3.UP + k_).normalized(); var x := y.cross(Vector3(sin(float(d["w"])), 0, cos(float(d["w"])))).normalized(); var br := float(d["h"]) * (1. - .5 * smoothstep(.8, 1.15, t))
		mm.set_instance_transform(k, Transform3D(Basis(x * br, y * h, x.cross(y) * br), d["o"])); k += 1
	mm.visible_instance_count = k
