class_name Meer extends Node3D
# The Ink Sea. Das Wasser steigt und faellt. Bei Ebbe liegt der Grund offen, bei Flut steht man bis zum Knie darin und wird langsam, nur die Planken bleiben trocken.
# Jede Flut kommt mit einer Welle: wer unten steht, muss durch sie hindurch springen. Sie reisst auch die Gegner mit.
const RAEUME := ["kai", "flotte", "wrack", "faehre"]; const TIEF := .2; const EBBE := 12.; const KOMMT := 2.4; const FLUT := 9.5; const GEHT := 2.6; const TEMPO := 8.5; const TON := Vector3(.3, .8, 1.15)
const NASSE := ["E", "J", "N"]
static var _wn: ArrayMesh
var sp: Spiel; var an := false; var hoch: Array = []; var stand := 0.; var t := 0.; var phase := 0; var wasser := MeshInstance3D.new(); var wellen: Array[Dictionary] = []; var traf := -9.; var halten := false; var gezaehlt := 0; var _s := 0.; var _wisch := 0.
func _init(s: Spiel) -> void: sp = s
func _ready() -> void: wasser.visible = false; wasser.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(wasser)
static func drin(s: Spiel) -> bool: return s.schauplatz in RAEUME
func raum(name: String) -> void:
	leere(); if an: sp.ninja.position.y = 0.
	an = name in RAEUME; wasser.visible = an; stand = 0.; phase = 0; t = EBBE * .45; halten = false; gezaehlt = 0; if not an: hoch = []; return
	var k := name + "_flut"; wasser.mesh = Modell.netz(k, Modell.lade(k)); wasser.material_override = sp.arenaM.material_override; hoch = Modell.lade(k)["kopf"]["hoch"]; _lege()
# High Tide: einmal je Raum wirft eine Welle alle ringsum um
var ringsumDa := ""
func ringsum() -> void:
	var k := "%d%s" % [sp.lauf.stufe, sp.schauplatz]; if ringsumDa == k: return
	ringsumDa = k; var o := sp.ninja.global_position; sp.klang.spiel("welle", o, 2., .8); sp.fontaene(o, 1.6); sp.druckwelle(o, 4.6, TON, .7, true)
	for g: Samurai in sp.gegner.duplicate():
		if is_instance_valid(g) and g.lebt() and not g.boss and g.global_position.distance_to(o) < 4.6: var d := g.global_position - o; d.y = 0.; reisse(g, d.normalized() if d.length() > .05 else Vector3.BACK)
func leere() -> void:
	for w in wellen: (w["m"] as Node).queue_free()
	wellen.clear()
# Wie weit ist o vom Rand der naechsten Planke entfernt? Unter null steht man darauf
func rand(o: Vector3) -> float:
	var b := 99.
	for h: Array in hoch:
		var x := o.x - float(h[0]); var y := -(o.z - float(h[1])); var w: float = h[4]; var u := x * cos(w) + y * sin(w); var v := -x * sin(w) + y * cos(w)
		b = minf(b, Vector2(u, v).length() - float(h[2]) if float(h[5]) > .5 else maxf(absf(u) - float(h[2]), absf(v) - float(h[3])))
	return b
func trocken(o: Vector3) -> bool: return not an or rand(o) < .12
func hoehe(o: Vector3) -> float: return 0. if not an else -TIEF * smoothstep(-.05, .22, rand(o))
func nass(o: Vector3) -> bool: return an and stand > .55 and not trocken(o)
func bremse(o: Vector3) -> float: return .76 if nass(o) else 1.
func flut() -> bool: return an and stand > .55
# Die Flut rufen oder halten, etwa durch den Faehrmann
func ruf(ohne_welle := false) -> void:
	if not an or phase in [1, 2]: return
	phase = 1; t = 0.; sp.klang.spiel("gong", Vector3.ZERO, -3., .6); sp.klang.spiel("glocke", Vector3.ZERO, -6., 1.3); gezaehlt += 1
	if not ohne_welle: var w := randi() % 3; welle([Vector3(0, 0, 1), Vector3(1, 0, .25), Vector3(-1, 0, .25)][w], Vector3.INF, 1.3)
	if int(sp.anzeige.kann.get("flut", 0)) < 2: sp.anzeige.gelernt("flut"); sp.anzeige.meldung("THE TIDE", "Stand on the planks, or dash through the wave.", false)
# Eine Welle laeuft in Richtung d. Ohne Ort beginnt sie am Rand, sonst waechst sie bei o aus dem Boden
func welle(d: Vector3, o := Vector3.INF, warte := 1., tempo := TEMPO, gross := 1.) -> Dictionary:
	if _wn == null: _wn = Modell.netz("woge", Modell.lade("woge"))
	d.y = 0.; d = d.normalized(); if o == Vector3.INF: o = -d * 12.5
	var m := MeshInstance3D.new(); m.mesh = _wn; m.material_override = Koerper.material(); m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.extra_cull_margin = 4.; add_child(m); m.set_instance_shader_parameter("akzent", Vector3(.1, .42, .62)); m.set_instance_shader_parameter("glut", TON)
	var x := {"m": m, "o": Vector3(o.x, 0, o.z), "d": d, "w": warte, "w0": warte, "v": tempo, "weg": 0., "da": [], "g": gross, "s": 0.}; wellen.append(x); _stelle(x); return x
func _stelle(x: Dictionary) -> void:
	var d: Vector3 = x["d"]; var auf := 1. - clampf(float(x["w"]) / maxf(float(x["w0"]), .01), 0., 1.); var ende := 1. - smoothstep(19., 24., float(x["weg"])); var h := (.12 + .88 * smoothstep(.1, 1., auf)) * ende * float(x["g"]); var q := d.cross(Vector3.UP)
	(x["m"] as Node3D).global_transform = Transform3D(Basis(q, Vector3.UP * maxf(h, .02) * (1. + .05 * sin(sp.zeit * 9.)), -d), (x["o"] as Vector3) + Vector3(0, -TIEF, 0))
# Wie bald ist sie beim Ninja?
func rest() -> float:
	var b := 9.; for x in wellen: var l := ((sp.ninja.global_position - (x["o"] as Vector3)) * Vector3(1, 0, 1)).dot(x["d"]); if l > 0. and not trocken(sp.ninja.global_position): b = minf(b, float(x["w"]) + l / float(x["v"]))
	return b
func _lege() -> void: wasser.global_position = Vector3(0, lerpf(-.33, -.07, stand) + .012 * sin(sp.zeit * 1.1), 0)
func _mit(g: Samurai) -> bool: return g is Taucher or g is Harpunier or g is Ertrunkener
func takt(dt: float) -> void:
	if not an: return
	var n := sp.ninja; var ruht := sp.vorbei or sp.lauf.phase != Lauf.KAMPF or not sp.fahrtK.is_empty() or n.zustand in [Ninja.FINAL, Ninja.SZENE]
	if not ruht or phase in [1, 3]: t += dt
	match phase:
		0: stand = move_toward(stand, 0., dt / GEHT); if t > EBBE and not ruht: ruf()
		1: stand = smoothstep(.5, 1., t / (KOMMT + 1.2)); if t > KOMMT + 1.2: phase = 2; t = 0.
		2: stand = 1.; if t > FLUT and not halten: phase = 3; t = 0.; sp.klang.spiel("glocke", Vector3.ZERO, -10., .8)
		3: stand = 1. - smoothstep(0., 1., t / GEHT); if t > GEHT: phase = 0; t = 0.
	_lege()
	for i in range(wellen.size() - 1, -1, -1):
		var x := wellen[i]; var d: Vector3 = x["d"]
		if float(x["w"]) > 0.:
			x["w"] -= dt; if x["w"] <= 0.: sp.klang.spiel("welle", (x["o"] as Vector3) * .4, 3., .7); sp.ruettel = maxf(sp.ruettel, .5)
		else:
			var s: float = float(x["v"]) * dt; x["o"] += d * s; x["weg"] += s; x["s"] += s; _trifft(x)
			if x["s"] > 1.1:
				x["s"] = 0.; var q := Vector3.UP.cross(d)
				for j in 3: var p := (x["o"] as Vector3) + q * randf_range(-9., 9.); if p.length() < Spiel.RAND: sp.blut.stoss(p + Vector3(0, .7, 0), d * 2. + Vector3.UP, 1.5, false, .45); if rand(p) > .4: sp.blut.sauge(p, 1.5, 0.)      # Salzwasser waescht den Grund
		_stelle(x); if x["weg"] > 24. or sp.vorbei: (x["m"] as Node).queue_free(); wellen.remove_at(i)
	# Wer im Wasser geht, zieht Kreise
	if stand > .5 and not trocken(n.global_position):
		_s += n.v.length() * dt; if _s > 1.3: _s = 0.; sp.druckwelle(n.global_position, .9, TON * .7, .6, true); sp.klang.spiel("platsch", n.global_position, -17., randf_range(1.3, 1.7))
func _trifft(x: Dictionary) -> void:
	for n in sp.koop.beide(): var war := sp.koop.als(n); _spuelt(x, n); sp.koop.als(war)
	_spuelt_gegner(x)
func _spuelt(x: Dictionary, n: Ninja) -> void:
	var d: Vector3 = x["d"]; var o: Vector3 = x["o"]; var l := ((n.global_position - o) * Vector3(1, 0, 1)).dot(d)
	if absf(l) < .42 and not n in x["da"] and n.zustand not in [Ninja.FINAL, Ninja.TOT, Ninja.SZENE]:
		if trocken(n.global_position): x["da"].append(n); sp.fontaene(n.global_position - d * .8, .5)
		elif n.zustand == Ninja.SPRUNG or n.zustand == Ninja.IAI: x["da"].append(n); sp.knapp()
		elif n.unverwundbar <= 0.: x["da"].append(n); traf = sp.uhr; n.treffer(n.global_position - d * 3.2, 1); n.v = d * 11.
func _spuelt_gegner(x: Dictionary) -> void:
	var d: Vector3 = x["d"]; var o: Vector3 = x["o"]
	for g: Samurai in sp.gegner.duplicate():
		if not is_instance_valid(g) or not g.lebt() or g in x["da"] or g.boss or _mit(g) or trocken(g.global_position): continue
		if absf(((g.global_position - o) * Vector3(1, 0, 1)).dot(d)) < .5: x["da"].append(g); reisse(g, d)
# Ein Gegner verliert den Stand
func reisse(g: Samurai, d: Vector3) -> void:
	sp.fontaene(g.global_position, .7); g.haltung -= 2.2; g.haltungT = 2.; sp.klang.spiel("platsch", g.global_position, -3., .8); if g.haltung <= 0.: g.brich(); return
	if g.rang > 0 or g.zustand in [Samurai.EIGEN, Samurai.FINAL, Samurai.TOT, Samurai.OFFEN, Samurai.KOMMT]: return
	g.zustand = Samurai.WEH; g.t = -.45; g.marke = false; g.eigen = false; g.direkt = false; g.luft = 0.; g.kette = []; g.start = g.p.duplicate(); g.v = d * 10.; g.ruckeln(d, 1.)
