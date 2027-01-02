class_name Zweit extends RefCounted
# Die Zweitwaffe im Aermel: Nadeln, Wurfstern oder kurzer Bogen, neben jeder Klinge zu tragen. Der rechte Stick zielt und schiesst, wohin auch immer der Ninja laeuft.
# Mit der Taste allein sucht sie den naechsten Gegner, mit der Maus geht sie zum Zeiger. Nachschub bringt die Klinge: jeder Treffer, jede Parade, jeder Finisher
const ARTEN := {
	"nadel": {"name": "Needles", "zeile": "Three at a time, and they stay in. Your next cut sets them all off.", "netz": "wurfnadel", "zahl": 4, "takt": .19, "weit": 11., "v": 30.,
		"rat": [["Pin Cushion", "Needles stick. A cut or a deflect bursts every one of them."], ["Open Hand", "Thrown out of a dash, five leave the sleeve instead of three."], ["Nine is enough", "With nine in one foe they burst on their own."]]},
	"stern": {"name": "Throwing Star", "zeile": "Leaps from foe to foe and comes home. Catch it, and your next cut bites deeper.", "netz": "wurfstern", "zahl": 2, "takt": .24, "weit": 10., "v": 23.,
		"rat": [["Three Leaps", "It finds the next foe by itself, three times."], ["The Way Home", "It cuts again on its way back. Stand where that hurts them."], ["Warm Steel", "For two seconds after a catch your next cut deals 40% more."]]},
	"bogen": {"name": "Short Bow", "zeile": "Hold to draw while you keep running, let go to shoot. A full draw goes through everyone.", "netz": "yumi", "zahl": 3, "takt": .22, "weit": 15., "v": 34.,
		"rat": [["Whole Row", "Fully drawn, one arrow goes through everyone in its way."], ["The Flash", "Let go in the moment it flashes and the arrow turns gold."], ["Keep Running", "Drawing never stops your feet, and a dash does not break it."]]}}
const SCHARF := 3.; const ZUG := [.24, .62]; const BLITZ := .22; const KRAFT := [.55, 1.15, 2.5]; const SCHMAL := .5; const HAFTET := 7.; const NEUN := 9
var sp: Spiel; var vorrat := 0.; var ziel := Vector3.FORWARD; var wurfT := 9.; var kalt := 0.; var zug := 0.; var stufe := 0; var fangT := 0.; var finger := Vector2.ZERO; var zielt_ := false; var _leer := false; var tote := 0
var stabTest := Vector2.ZERO; var knopfTest := false
var fliegt: Array[Dictionary] = []; var steck: Array[Dictionary] = []; var haft: Array[Dictionary] = []; var trifft_ := false
var sehne: Array[MeshInstance3D] = []; var pfeilM := MeshInstance3D.new(); var bogenM := MeshInstance3D.new(); var handM := MeshInstance3D.new(); var linie := MeshInstance3D.new(); var spann := 0.; static var _hand := {}
func _init(s: Spiel) -> void: sp = s
func art() -> String: return Werk.zweit
func gilt() -> bool: return sp.ninja.visible and sp.ninja.kostuem.is_empty() and sp.lauf.modus != "erinnerung"
func spiel() -> String: return Ausbau.spielart(sp.lauf, art())
func voll() -> int: return int(ARTEN[art()]["zahl"]) + int({"kupfer": -1, "schnell": 2}.get(spiel(), 0)) + sp.hat("z_mehr") + Koennen.w(sp.lauf, "tasche")
func _daheim() -> float: return maxf(0., voll() - fliegt.filter(func(x: Dictionary) -> bool: return x["art"] == "stern" and not x.has("zwilling")).size())
func fuelle() -> void: vorrat = _daheim()
func flink() -> float: return 1. + .01 * Koennen.w(sp.lauf, "sehne")
func _preis() -> float: return 0. if randf() < .01 * Koennen.w(sp.lauf, "gratis") and art() != "stern" else .5 if sp.blutkunst.form else 1.
# Ein gefangener Stern ist stumpf und wird von selbst wieder scharf (SCHARF Sekunden je Stern), mit Hieben und Paraden schneller. Was noch fliegt, zaehlt nicht
func lade(w: float) -> void: vorrat = maxf(vorrat, minf(_daheim(), vorrat + w * (1. + .01 * Koennen.w(sp.lauf, "griffbereit"))))
func neu() -> void:
	for x in fliegt + steck: _weg(x)
	for x in haft: if is_instance_valid(x["m"]): (x["m"] as Node).queue_free()
	fliegt.clear(); steck.clear(); haft.clear(); zug = 0.; stufe = 0; fangT = 0.; kalt = 0.; zielt_ = false; vorrat = voll()
func _weg(x: Dictionary) -> void: (x["m"] as Node).queue_free(); (x["s"] as Node).queue_free()
# Zielt er gerade woanders hin, als er laeuft?
func zielt() -> bool: return zielt_ or zug > 0. or wurfT < .24
func spannt() -> bool: return zug > 0. or (art() == "bogen" and wurfT < .2)

# ---- Zielen
func stab() -> Vector2:
	if stabTest != Vector2.ZERO: return stabTest
	if finger != Vector2.ZERO: return finger
	if Tasten.ohnePad: return Vector2.ZERO
	if sp.koop.netz and sp.koop.drin: return sp.koop.stab
	var b := Vector2.ZERO; for p in Input.get_connected_joypads().filter(func(p_: int) -> bool: return not sp.koop.an or (p_ == sp.koop.geraet) == sp.koop.drin): var s := Vector2(Input.get_joy_axis(p, JOY_AXIS_RIGHT_X), Input.get_joy_axis(p, JOY_AXIS_RIGHT_Y)); if s.length() > b.length(): b = s
	return b
func _sicht(a: Vector3, b: Vector3) -> bool:
	for k: Array in sp.kreise: if Spiel.streift(a, b, Vector3(float(k[0]), 0, float(k[1])), float(k[2])): return false
	return true
func _richtung(s: Vector2) -> Vector3:
	var n := sp.ninja; var o := n.global_position; var weit := float(ARTEN[art()]["weit"]); var r := Vector3.ZERO; var eng := .2
	if s.length() > .3: r = Vector3(s.x, 0, s.y).normalized()
	elif not sp.stick and not sp.pruefung: r = sp.zeiger(n); eng = .16
	if r == Vector3.ZERO:      # Taste allein: der naechste, am liebsten einer ohne etwas dazwischen
		var best: Samurai = null; var note := weit + 2.; for g in sp.gegner: if is_instance_valid(g) and g.lebt() and g.zustand != Samurai.KOMMT: var l := g.global_position.distance_to(o) + (0. if _sicht(o, g.global_position) else 5.); if l < note: note = l; best = g
		return _vorhalt(best, o) if best != null else Ninja.richt(n.yaw)
	var nah: Samurai = null; var w0 := 9.
	for g in sp.gegner:
		if not is_instance_valid(g) or not g.lebt() or g.zustand == Samurai.KOMMT: continue
		var d := g.global_position - o; d.y = 0.; var l := d.length(); if l > weit or l < .05: continue
		var w := absf(d.signed_angle_to(r, Vector3.UP)); if w < maxf(eng, atan(.7 / l)) and w + l * .02 < w0: w0 = w + l * .02; nah = g
	return _vorhalt(nah, o) if nah != null else r
func _vorhalt(g: Samurai, o: Vector3) -> Vector3: var d := g.global_position - o; d.y = 0.; d += Vector3(g.v.x, 0, g.v.z) * .7 * d.length() / float(ARTEN[art()]["v"]); return d.normalized() if d.length() > .05 else Ninja.richt(sp.ninja.yaw)

# ---- Jeden Augenblick
func takt(dt: float) -> void:
	_flug(dt); _stecken(dt); wurfT += dt; kalt -= dt; fangT -= dt; var n := sp.ninja; if not gilt() or sp.vorbei: zug = 0.; zielt_ = false; return
	if sp.gegner.is_empty(): vorrat = maxf(vorrat, minf(_daheim(), vorrat + dt * 2.))
	elif sp.blutkunst.form: lade(dt * 1.2)
	elif art() == "stern": lade(dt / SCHARF)
	var s := stab(); var steht: bool = sp._steht() or sp.titelbild; var an := s.length() > .5 and not steht; var knopf := (knopfTest or Input.is_action_pressed("zweit" + Tasten.suf)) and not steht; zielt_ = an and n.zustand in [Ninja.FREI, Ninja.SPRUNG]
	if art() == "bogen": _ziehe(n, s, an, an or knopf, dt); return
	zug = 0.; if not (an or knopf): _leer = false; return
	if an: ziel = _richtung(s)
	if kalt > 0. or n.zustand not in [Ninja.FREI, Ninja.SPRUNG, Ninja.HIEB, Ninja.PARADE]: return
	if vorrat < 1.: _nichts(); return
	var d := _richtung(s if an else Vector2.ZERO); vorrat -= _preis(); kalt = float(ARTEN[art()]["takt"]) / flink(); wurfT = 0.; ziel = d; var dash := n.zustand == Ninja.SPRUNG; sp.nach(.045, _wirf.bind(d, dash)); sp.anzeige.gelernt("zweit")
func _nichts() -> void: if not _leer: _leer = true; sp.klang.spiel("leer", sp.ninja.global_position, -9., 1.5)
func _wirf(d: Vector3, dash: bool) -> void:
	var n := sp.ninja; if sp.vorbei: return
	sp.raetsel.hieb(d); var o := n.global_position; if art() == "stern": sp.klang.spiel("wirbel", o, -9., 1.7); _sterne(d); return
	sp.klang.spiel("hieb%d" % (randi() % 3), o, -11., 2.1); var a := spiel(); var m := (5 if dash else 3) + int({"haken": -1, "streu": 2}.get(a, 0)); for i in m: fliege(d.rotated(Vector3.UP, deg_to_rad((i - (m - 1) * .5) * (13. if a == "streu" else 9. if dash else 4.))), .2, 0, false, false, {"weit": 6.5} if a == "streu" else {})
func _sterne(d: Vector3) -> void:
	var s := 3 + 3 * sp.hat("z_stern")
	match spiel():
		"moewe": fliege(d, .62, 0, false, false, {"gerade": true, "weit": 15.})
		"muehle": fliege(d, .62, 0, false, false, {"sprung": 1, "mahlt": 1.05})
		"paar": for i in 2: fliege(d.rotated(Vector3.UP, .2 * (1. if i == 0 else -1.)), .62, 0, false, false, {"sprung": s - 1} if i == 0 else {"sprung": s - 1, "zwilling": true})
		_: fliege(d, .62, 0, false, false, {"sprung": s})
# Er bleibt, wo er getroffen hat, und mahlt. true = noch nicht fertig
func _mahle(x: Dictionary, dt: float) -> bool:
	if not x.get("sitzt", false): return false
	x["mahlt"] = float(x["mahlt"]) - dt; x["t"] += dt; x["takt"] = float(x.get("takt", 0.)) - dt; if float(x["mahlt"]) <= 0.: x.erase("sitzt"); _heim(x); return false
	if float(x["takt"]) <= 0.: x["takt"] = .2; var o: Vector3 = x["o"]; sp.funke(o, .7, Umbau.STAHL); sp.klang.spiel("stich", o, -11., 1.7); for g in sp.platz.nahe(o, 1.5): sp.platz._stoss(g, float(x["sd"]) * .32, g.global_position - o, .2)
	return true

# ---- Der kurze Bogen
func _ziehe(n: Ninja, s: Vector2, an: bool, will: bool, dt: float) -> void:
	if not will: _leer = false
	if zug <= 0.:
		if not will or kalt > 0. or n.zustand not in [Ninja.FREI, Ninja.SPRUNG, Ninja.PARADE]: return
		if vorrat < 1.: _nichts(); return
		zug = .001; stufe = 0; sp.klang.spiel("zieh", n.global_position, -15., 1.7)
	if n.zustand not in [Ninja.FREI, Ninja.SPRUNG, Ninja.PARADE]: zug = 0.; return
	if will:
		ziel = _richtung(s if an else Vector2.ZERO); zug += dt * flink() * (1.8 if spiel() == "schnell" else 1.)
		for i in 2: if stufe == i and zug >= float(ZUG[i]): stufe = i + 1; var o := n.global_position + Vector3(0, 1.25, 0) + ziel * .8; sp.klang.spiel("ting" if i == 1 else "blink", o, -8. if i == 1 else -16., 1.6 if i == 1 else 1.2); if i == 1: sp.funke(o, 1.3, Spiel.GOLD)
		return
	if zug < .07: zug += dt; return
	var ganz := stufe == 2; var gold := ganz and zug - float(ZUG[1]) < BLITZ; zug = 0.; kalt = float(ARTEN["bogen"]["takt"]) / flink(); wurfT = 0.; vorrat -= _preis(); sp.anzeige.gelernt("zweit"); sp.raetsel.hieb(ziel); var p := n.global_position
	sp.klang.spiel("hieb1", p, -5. if ganz else -9., 1.6 if ganz else 1.9); sp.klang.spiel("stich", p, -10. if ganz else -15., 1.4); sp.ruck -= ziel * (.4 if ganz else .12)
	if ganz: sp.ruettel = minf(sp.ruettel + .15, .8); sp.druckwelle(p + Vector3(0, 1.1, 0) + ziel * .7, 1., Spiel.GOLD if gold else Umbau.STAHL, .25)
	for w: float in ([0., -9., 9.] if ganz and sp.hat("z_bogen") > 0 else [0.]): fliege(ziel.rotated(Vector3.UP, deg_to_rad(w)), float(KRAFT[stufe]) * (1.3 if gold else 1.) * (1. if w == 0. else .6) * (.7 if spiel() == "schnell" else 1.), 0 if spiel() == "regen" else 99 if ganz else 0, ganz, gold)

# ---- Was fliegt. Von der Koerpermitte aus: auch wer direkt vor ihm steht, wird getroffen
func kraft() -> float: return (1. + .3 * sp.hat("schaerfe")) * sp.macht() * (1. + .01 * Koennen.w(sp.lauf, "wurfarm"))
func fliege(d: Vector3, schaden: float, durch: int, ganz: bool, gold: bool, mit := {}) -> void:
	var w := art(); var A: Dictionary = ARTEN[w]; var x := _ding(w); var o := sp.ninja.global_position * Vector3(1, 0, 1) + Vector3(0, 1.22, 0); var rot := sp.blutkunst.form; if rot: (x["m"] as MeshInstance3D).set_instance_shader_parameter("akzent", Blutkunst.ROT); (x["m"] as MeshInstance3D).set_instance_shader_parameter("blut", .95)
	x.merge({"art": w, "o": o + d * .5, "vor": o - d * .2, "d": d.normalized(), "v": float(A["v"]) * (1.4 if ganz else 1.), "t": 0., "sd": schaden * kraft(), "durch": durch, "voll": ganz, "gold": gold, "g": [], "weg": 0., "weit": A["weit"], "heim": false, "blut": rot, "jagt": null, "sprung": 0}); x.merge(mit, true); fliegt.append(x); _lege(x)
func _ding(w: String) -> Dictionary:
	var k: String = "pfeil" if w == "bogen" else ARTEN[w]["netz"]; var m := MeshInstance3D.new(); m.mesh = Modell.netz(k, Modell.lade(k)); m.material_override = Koerper.material(); sp.add_child(m); m.set_instance_shader_parameter("akzent", Werk.SCHALE[Werk.schal][1])
	var s := MeshInstance3D.new(); s.mesh = Samurai._kq; s.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; s.extra_cull_margin = 3.; sp.add_child(s); s.visible = Samurai._kq != null; return {"m": m, "s": s}
# Pfeil und Nadel zeigen entlang +y des Netzes, der Stern liegt flach und dreht sich
func _lage(w: String, d: Vector3, o: Vector3, ganz: bool, t: float) -> Transform3D:
	var q := d.cross(Vector3.UP).normalized(); if w == "stern": return Transform3D((Basis(Vector3.UP, t * 34.) * Basis(Vector3.RIGHT, .22)).scaled(Vector3.ONE * 1.5), o)
	var gr := (1.35 if ganz else 1.1) if w == "bogen" else 1.25; return Transform3D(Basis(q, d, q.cross(d)).scaled_local(Vector3.ONE * gr), o - d * (.6 if w == "bogen" else .3) * gr)
func _lege(x: Dictionary) -> void:
	var d: Vector3 = x["d"]; var o: Vector3 = x["o"]; var w: String = x["art"]; var q := d.cross(Vector3.UP).normalized(); (x["m"] as Node3D).global_transform = _lage(w, d, o, x["voll"], x["t"])
	var y := d * minf(5.5 if x["voll"] else 1.5 if w == "nadel" else 2.4, .3 + float(x["weg"])); var st: MeshInstance3D = x["s"]; st.global_transform = Transform3D(Basis(q, y, q.cross(d)), o - y * .5); st.set_instance_shader_parameter("t", 1.); st.set_instance_shader_parameter("breite", .24 if x["voll"] else .34 if w == "stern" else .09); st.set_instance_shader_parameter("ton", sp.blutkunst.ton() if x["blut"] else Spiel.GOLD if x["gold"] else Spiel.JADE if x["heim"] else Umbau.STAHL)
func _flug(dt: float) -> void:
	for i in range(fliegt.size() - 1, -1, -1):
		if i >= fliegt.size(): continue      # ein Treffer kann den Raum beenden
		var x := fliegt[i]; if x.has("mahlt") and _mahle(x, dt): _lege(x); continue
		var d: Vector3 = x["d"]; var vor: Vector3 = x["vor"]; var n := sp.ninja; var stern: bool = x["art"] == "stern"
		if x["heim"]: d = n.global_position + Vector3(0, 1.1, 0) - (x["o"] as Vector3)
		elif is_instance_valid(x["jagt"]) and (x["jagt"] as Samurai).lebt(): d = (x["jagt"] as Samurai).global_position - (x["o"] as Vector3)
		d.y = 0.; d = d.normalized() if d.length() > .05 else x["d"]; x["d"] = d
		var o: Vector3 = (x["o"] as Vector3) + d * float(x["v"]) * dt; x["o"] = o; x["vor"] = o; x["t"] += dt; x["weg"] += float(x["v"]) * dt; var fort: bool = float(x["weg"]) > float(x["weit"]) and not x["heim"]; var boden := fort
		sp.welt.bahn(vor, o, .35, 2 if x["voll"] else 1); if not x["blut"] and sp.blutkunst.geht() and not sp.blutkunst.naechste(o * Vector3(1, 0, 1), .05).is_empty(): _traenke(x)
		var L := sp.gegner.filter(func(g: Variant) -> bool: return is_instance_valid(g) and (g as Samurai).lebt() and not g in (x["g"] as Array) and Spiel.streift(vor, o, (g as Samurai).global_position, SCHMAL + (g as Samurai).dick * .6) and ((g as Samurai).global_position - vor).dot(d) > -.35)
		L.sort_custom(func(a: Samurai, b: Samurai) -> bool: return (a.global_position - vor).dot(d) < (b.global_position - vor).dot(d))
		for g: Samurai in L:
			(x["g"] as Array).append(g); var weiter := treffe(g, x); if fliegt.size() <= i or fliegt[i] != x: break
			if stern and x.get("gerade", false): continue
			if stern: if not x["heim"]: _springe(x, g)
			if stern: break
			if not weiter or (x["g"] as Array).size() > int(x["durch"]): fort = true; x["o"] = g.global_position * Vector3(1, 0, 1) + Vector3(0, 1.2, 0); boden = false; if weiter and is_instance_valid(g) and g.lebt(): _haengt(g, x)
			if fort: break
		if fliegt.size() <= i or fliegt[i] != x: continue
		if x["heim"]:
			if Vector2(o.x - n.global_position.x, o.z - n.global_position.z).length() < float(x["v"]) * dt + .55: _weg(x); fliegt.remove_at(i); _fange()
			else: _lege(x)
			continue
		if not fort:
			if sp.draussen(o, 1.): fort = true; boden = true
			for k: Array in sp.kreise: if Vector2(o.x - float(k[0]), o.z - float(k[1])).length() < float(k[2]) - .05: fort = true; boden = true; sp.klang.spiel("schritt2", o, -6., 1.6); break
		if fort and stern: _heim(x); _lege(x)
		elif fort: fliegt.remove_at(i); _stecke(x, boden)
		else: _lege(x)
# Ueber Blut geflogen: nimmt etwas davon mit
func _traenke(x: Dictionary) -> void:
	x["blut"] = true; x["sd"] = float(x["sd"]) * 1.45; var o: Vector3 = x["o"]; (x["m"] as MeshInstance3D).set_instance_shader_parameter("blut", .95); sp.klang.spiel("platsch", o, -17., 2.); for i in 6: sp.blut.tropfen(o - Vector3(0, .7, 0), (x["d"] as Vector3) * randf_range(3., 8.) + Vector3.UP * randf_range(1., 3.), randf_range(.02, .05))
# Der Stern sucht den naechsten, den er noch nicht hatte
func _springe(x: Dictionary, g: Samurai) -> void:
	if x.has("mahlt") and is_instance_valid(g): x["sitzt"] = true; x["o"] = g.global_position * Vector3(1, 0, 1) + Vector3(0, 1.15, 0); return
	var o: Vector3 = x["o"]; var best: Samurai = null; var l := 7.; for z in sp.gegner: if is_instance_valid(z) and z.lebt() and z.zustand != Samurai.KOMMT and not z in (x["g"] as Array) and z.global_position.distance_to(o) < l: l = z.global_position.distance_to(o); best = z
	if int(x["sprung"]) <= 1 or best == null:
		if int(x["sprung"]) > 1 and is_instance_valid(g) and g.lebt(): sp.nach(.1, func() -> void: if g.lebt(): sp.trifft(g, float(x["sd"]) * .35, x["d"], .5), g)      # allein mit ihm: er dreht sich noch einmal in ihm
		_heim(x); return
	x["sprung"] = int(x["sprung"]) - 1; x["jagt"] = best; x["weg"] = 0.; x["weit"] = l + 4.; sp.klang.spiel("ting", o, -13., 1.9)
func _heim(x: Dictionary) -> void: x["heim"] = true; x["g"] = []; x["v"] = 27.; x["weg"] = 1.; x["sd"] = float(x["sd"]) * .8
func _fange() -> void:
	var o := sp.ninja.global_position + Vector3(0, 1.1, 0); fangT = 2.; sp.klang.spiel("einzug", o, -12., 1.7); sp.klang.spiel("ting", o, -12., 1.3); sp.funke(o, .8, Spiel.JADE)
# Naechster Hieb nach dem Fangen
func hieb() -> float:
	if fangT <= 0.: return 1.
	fangT = 0.; return 1.4
func _stecken(dt: float) -> void:
	for i in range(steck.size() - 1, -1, -1):
		var x := steck[i]; x["t"] += dt; (x["m"] as MeshInstance3D).set_instance_shader_parameter("da", 1. - smoothstep(1., 1.5, float(x["t"]))); if float(x["t"]) > 1.5: _weg(x); steck.remove_at(i)
	for i in range(haft.size() - 1, -1, -1):
		var x := haft[i]; x["t"] += dt; var g: Variant = x["g"]; if is_instance_valid(x["m"]) and is_instance_valid(g) and (g as Samurai).lebt() and float(x["t"]) < float(x["bis"]): continue
		if is_instance_valid(x["m"]): (x["m"] as Node).queue_free()
		haft.remove_at(i)
# Bleibt im Getroffenen stecken und geht mit ihm mit
func _haengt(g: Samurai, x: Dictionary) -> void:
	var na: bool = x["art"] == "nadel"; var d := ((x["d"] as Vector3).rotated(Vector3.UP, randf_range(-.5, .5) if na else 0.) + Vector3(randf_range(-.15, .15), randf_range(-.3, .05), 0)).normalized(); var q := d.cross(Vector3.UP).normalized(); var m := (x["m"] as MeshInstance3D).duplicate() as MeshInstance3D; g.add_child(m); m.set_instance_shader_parameter("akzent", Blutkunst.ROT if x["blut"] else Werk.SCHALE[Werk.schal][1])
	m.global_transform = Transform3D(Basis(q, d, q.cross(d)).scaled_local(Vector3.ONE * (1.35 if na else 1.)), g.global_position * Vector3(1, 0, 1) + Vector3(randf_range(-.1, .1), randf_range(.9, 1.45), 0) - d * (.5 if na else .8)); haft.append({"g": g, "m": m, "t": 0., "bis": HAFTET if na else 1.8, "nadel": na})
	if na and nadeln(g) >= NEUN: platze(g)
func nadeln(g: Samurai) -> int: return haft.filter(func(x: Dictionary) -> bool: return x["g"] == g and x["nadel"]).size()
# Alle Nadeln in ihm springen auf einmal heraus
func platze(g: Samurai) -> void:
	var M := haft.filter(func(x: Dictionary) -> bool: return x["g"] == g and x["nadel"]); var z := M.size(); if z == 0 or not is_instance_valid(g): return
	for x: Dictionary in M: haft.erase(x); var m: MeshInstance3D = x["m"]; if is_instance_valid(m): sp.funke(m.global_position, .5, Umbau.STAHL); m.queue_free()
	var o := g.global_position; var sd := .15 * z * kraft() * (1. + .01 * Koennen.w(sp.lauf, "nadelkissen")); sp.klang.spiel("laut_glas", o, -9., 1.5); sp.druckwelle(o + Vector3(0, 1.1, 0), .7 + .12 * z, Umbau.STAHL, .25); sp.blut.stoss(o + Vector3(0, 1.1, 0), Vector3.UP, .5 + .14 * z, true, .3)
	sp.nach(.05, func() -> void:
		if not g.lebt(): return
		g.riss = maxf(g.riss, .05); sp.trifft(g, sd, g.global_position - sp.ninja.global_position, .5 + .1 * z); if g.lebt(): _wanke(g, .3 * z); if spiel() == "haken": sp.platz.wund(g, 1), g)
	if spiel() == "kupfer": for x in sp.platz.nahe(o, 5., g).slice(0, 2): sp.platz._strich(o, x.global_position, Platz.ton("seller") if Stimmen.LEUTE.has("seller") else Umbau.STAHL, .25); sp.nach(.09, _leite.bind(x, x.global_position - o, mini(z, 3)), x)
	if sp.hat("z_nadel") > 0: for x in sp.platz.nahe(o, 3.4, g): sp.platz._strich(o, x.global_position, Umbau.STAHL, .25); sp.nach(.09, func() -> void: x.riss = maxf(x.riss, .05); sp.trifft(x, sd * .6, x.global_position - o, .5), x)
# Kupfer: was aus einem herausspringt, steckt gleich im naechsten
func _leite(g: Samurai, d: Vector3, zahl: int) -> void:
	if not g.lebt(): return
	d.y = 0.; d = d.normalized() if d.length() > .05 else Vector3.FORWARD
	for i in zahl: var x := _ding("nadel"); x.merge({"art": "nadel", "d": d, "blut": false}); _haengt(g, x); _weg(x)
# Ein Schauer um den Getroffenen
func _regen(o: Vector3, sd: float) -> void:
	for i in 7: sp.nach(.12 + .09 * i, func() -> void:
		if sp.vorbei: return
		var w := randf() * TAU; var p := sp.halte(o + Vector3(cos(w), 0, sin(w)) * 1.9 * sqrt(randf()), .2); var x := _ding("bogen"); x.merge({"art": "bogen", "d": Vector3(.25, 0, .1).normalized(), "o": p + Vector3(0, .6, 0), "t": 0.}); _stecke(x, true); sp.druckwelle(p + Vector3(0, .1, 0), .9, Umbau.STAHL, .2, true); for g in sp.platz.nahe(p, 1.15): sp.platz._stoss(g, sd * .3, g.global_position - p, .4))
func _wanke(g: Samurai, w: float) -> void: g.haltung -= w; g.haltungT = 2.2; if g.haltung <= 0. and g.zustand not in [Samurai.PRALL, Samurai.OFFEN, Samurai.FINAL] and g.lebt(): g.brich()
# Die Klinge hat getroffen, oder der Ninja hat ihn abgewehrt
func klinge(g: Samurai) -> void: lade(.34); platze(g)
func parade(g: Samurai) -> void: lade(1.); if is_instance_valid(g): platze(g)
func _stecke(x: Dictionary, boden: bool) -> void:
	if not boden: _weg(x); return
	var d: Vector3 = x["d"]; var o: Vector3 = x["o"]; var y := (d - Vector3(0, .9, 0)).normalized(); var q := y.cross(Vector3.UP).normalized(); (x["s"] as Node3D).visible = false; o = sp.halte(o, .2); (x["m"] as Node3D).global_transform = Transform3D(Basis(q, y, q.cross(y)).scaled_local(Vector3.ONE * 1.2), Vector3(o.x, 0., o.z) - y * (1.15 if x["art"] == "bogen" else .5)); x["t"] = 0.; steck.append(x); sp.klang.spiel("schritt2", o, -13., 2.)
	while steck.size() > 12: _weg(steck.pop_front())
# Ein Treffer. false = an der Deckung abgeprallt
func treffe(g: Samurai, x: Dictionary) -> bool:
	var n := sp.ninja; var d: Vector3 = x["d"]; var om := g.global_position - d * .4 + Vector3(0, 1.25, 0); var sd := float(x["sd"]); var ganz: bool = x["voll"]
	if g.riss <= 0. and not sp.hof.bricht() and not ganz and g.deckt(g.global_position - d * 2.):
		sp.funke(om, 1.); sp.klang.spiel("parade", om, -8., 1.4); g.blockt(sd * (1.4 if x["art"] == "stern" else .8), d, false); return false
	if ganz and g.zustand in [Samurai.BLOCK, Samurai.NAH, Samurai.KREIS] and g.deckt(g.global_position - d * 2.): g.haltung -= 2.; g.haltungT = 2.2; sp.klang.spiel("bruch", om, -4., 1.3)
	var f := (1. + .6 * sp.hat("erster") if g.leben >= g.lebenMax else 1.) * sp.platz.hiebfaktor(g); var weit := g.global_position.distance_to(n.global_position); var wo := g.global_position; var nadel: bool = x["art"] == "nadel"
	if ganz or x["heim"]: f *= 1. + .01 * Koennen.w(sp.lauf, "nadelkissen")
	if weit > 5.: f *= 1. + .01 * Koennen.w(sp.lauf, "fernweh")
	sp.funke(om, 1.5 if ganz else .7, Spiel.GOLD if x["gold"] else Umbau.STAHL); sp.klang.spiel("stich", om, 0. if ganz else -9. if nadel else -4., .85 if ganz else 1.5 if nadel else 1.2); trifft_ = true
	g.treffer(sd * f, d, d.cross(Vector3.UP), Basis(Vector3.UP, Ninja.winkel(d)) * Basis(Vector3.BACK, deg_to_rad(randf_range(-40., 40.))), [1.44, 1.16, 1.02, 1.28].pick_random(), (1.6 if ganz else .2 if nadel else .6) * (1. + .01 * Koennen.w(sp.lauf, "gewicht")))
	var tot := not is_instance_valid(g) or not g.lebt(); trifft_ = false; sp.treffer_gezaehlt(1); if (x["g"] as Array).size() == 3: Waffenprobe.zaehl(sp, "gruppe")
	sp.stopp = maxf(sp.stopp, .09 if ganz else .012 if nadel else .04); sp.ruettel = minf(sp.ruettel + (.28 if ganz else .03 if nadel else .1) + (.15 if tot else 0.), .8); sp.ruck += d * (.3 if ganz else .04); if tot: tote += 1; sp.klang.spiel("wumm", wo, -3.); sp.lahm = .12; sp.lahmF = .55
	if weit > 7.: Waffenprobe.zaehl(sp, "fern")
	if tot: if tote >= 25: sp.tat("fern")
	if ganz and x["art"] == "bogen" and (x["g"] as Array).size() <= 1:
		if spiel() == "regen": _regen(wo, sd)
		elif spiel() == "siegel" and not tot and g.siegel == 0: sp._siegle(g, 1, .7)
	if tot: return true
	if x["blut"]: sp.blutkunst.wirke(g)
	return true

# ---- In der Hand
func binde(n: Ninja) -> void:
	if not sehne.is_empty(): return
	for i in 2: var m := MeshInstance3D.new(); var b := BoxMesh.new(); b.size = Vector3(.011, 1., .011); b.material = Krieger.sehnenstoff(); m.mesh = b; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; n.add_child(m); sehne.append(m)
	for x: Array in [[pfeilM, "pfeil"], [bogenM, "yumi"], [handM, "wurfstern"]]: (x[0] as MeshInstance3D).mesh = Modell.netz(x[1], Modell.lade(x[1])); (x[0] as MeshInstance3D).material_override = Koerper.material(); n.add_child(x[0])
	linie.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; linie.extra_cull_margin = 9.; linie.visible = false; sp.add_child(linie)
const GR := .74      # der kurze Bogen ist der lange, kleiner
func halte(n: Ninja) -> void:
	if sehne.is_empty(): return
	var da := art() == "bogen" and gilt(); var fin_: bool = n.zustand == Ninja.FINAL and n.fin.has("bogen"); var hand := da and (spannt() or fin_); for m in sehne: m.visible = hand
	bogenM.visible = da; pfeilM.visible = false; linie.visible = false; n.links.visible = n.W["zwei"] and not hand; handM.visible = false; _linie(n)
	var ak: Vector3 = Blutkunst.ROT if sp.blutkunst.form else Werk.SCHALE[Werk.schal][1]; for m: MeshInstance3D in [bogenM, pfeilM, handM]: m.set_instance_shader_parameter("akzent", ak); m.set_instance_shader_parameter("blitz", 0.)
	if gilt() and art() == "stern" and vorrat >= 1. and zielt_ and wurfT > .2: handM.visible = true; handM.transform = Transform3D(Basis(Vector3.RIGHT, .4), (n.D[Koerper.HANDL] as Transform3D).origin)
	if not da: return
	if not hand: bogenM.transform = n.D[Koerper.BRUST] * Transform3D((Basis(Vector3.BACK, .62) * Basis(Vector3.UP, PI)).scaled_local(Vector3.ONE * GR), Vector3(.02, -.06, .2)); return
	var l: Vector3 = n.D[Koerper.HANDL].origin; var r: Vector3 = n.D[Koerper.HANDR].origin; var zieh := zug > 0. or (fin_ and n.t < float(n.fin["schnitt"]) and l.distance_to(r) > .35); spann = move_toward(spann, 1. if zieh else 0., .2 if zieh else .4)
	var vor := n.basis.inverse() * ziel if not fin_ else Vector3(0, 0, -1); var z := vor.lerp((l - r).normalized() if zieh else vor, spann).normalized(); var oben := Vector3(-.5, 1., .25).lerp(Vector3(.16, 1., 0), spann); var x := oben.cross(z).normalized(); var B := Transform3D(Basis(x, z.cross(x).normalized(), z).scaled_local(Vector3.ONE * GR), l); bogenM.transform = B
	var legt := zieh and l.distance_to(r) > .2; var mitte := r if legt else B * Vector3(0, .13, -.21)
	for i in 2: var e := B * Vector3(0, .97 if i == 0 else -.71, -.21); var d := mitte - e; var q := d.cross(z); q = q.normalized() if q.length() > .01 else Vector3.RIGHT; sehne[i].transform = Transform3D(Basis(q, d, q.cross(d.normalized())), (e + mitte) * .5)
	if legt: pfeilM.visible = true; var px := z.cross(Vector3.UP).normalized(); pfeilM.transform = Transform3D(Basis(px, z, px.cross(z)).scaled_local(Vector3.ONE * .9), r - z * .03)
# Ziellinie auf dem Boden: solange der Stick zielt, und beim Bogen waechst sie mit dem Zug
func _linie(n: Ninja) -> void:
	if Samurai._kq == null or not gilt() or not (zielt_ or zug > 0.): return
	var b := art() == "bogen"; var u := clampf(zug / float(ZUG[1]), 0., 1.) if b else .45; var gold := b and stufe == 2 and zug - float(ZUG[1]) < BLITZ; var weit := 2. + 8. * u; var q := ziel.cross(Vector3.UP).normalized(); linie.mesh = Samurai._kq; linie.visible = true; linie.global_transform = Transform3D(Basis(q, ziel * weit, Vector3.UP), n.global_position * Vector3(1, 0, 1) + Vector3(0, .12, 0) + ziel * (.9 + weit * .5))
	linie.set_instance_shader_parameter("t", 1.); linie.set_instance_shader_parameter("breite", .1 if b and stufe == 2 else .045); linie.set_instance_shader_parameter("ton", Spiel.GOLD if gold else Vector3(1., .95, .85) if b and stufe == 2 else Umbau.STAHL * (.4 + .6 * u))

# ---- Haltung. Steht oder laeuft er, dreht sich der ganze Koerper zum Ziel und die Beine laufen quer. Im Dash und im Hieb wirft nur der linke Arm
func haltung(n: Ninja, q: PackedFloat32Array, ruhe: PackedFloat32Array) -> PackedFloat32Array:
	if not gilt() or not zielt(): return q
	var P := Posen; var b := spannt(); var u := 1. - smoothstep(.16, .26, wurfT) if not zielt_ and zug <= 0. else 1.
	if n.zustand == Ninja.FREI:
		var z := (zughaltung(clampf(zug / float(ZUG[1]), 0., 1.)) if zug > 0. else Zweit.keys("b_schuss")[0][1] as PackedFloat32Array).duplicate() if b else _arm(n, ruhe.duplicate(), 0.); var te := n.v.length(); if te > .3 and Bewegung.an: z = Bewegung.geh(z, n.phase, (Basis(Vector3.UP, -n.yaw) * n.v).normalized(), smoothstep(.2, 1.4, te))
		if stufe == 2 and zug > 0.: z[P.HW] += sin(sp.uhr * 70.) * .5
		return Bewegung.misch(q, z, u) if Bewegung.an else Posen.misch(q, z, u)
	if n.zustand in [Ninja.SPRUNG, Ninja.HIEB, Ninja.PARADE]: return Posen.misch(q, _arm(n, q.duplicate(), rad_to_deg(wrapf(Ninja.winkel(ziel) - n.yaw, -PI, PI))), u * (1. if wurfT < .26 or zug > 0. else 0.))
	return q
# Der linke Arm: ausholen, werfen, nachschwingen. rel = Winkel zum Ziel, vom Koerper aus
func _arm(_n: Ninja, q: PackedFloat32Array, rel: float) -> PackedFloat32Array:
	var P := Posen; q[P.ZH] = 0.; var dr := clampf(rel - q[P.HW], -80., 80.) * .7; var aus := 1. - smoothstep(0., .045, wurfT); var nach := smoothstep(.07, .2, wurfT); var wirft := wurfT < .26; if rel != 0.: q[P.BW] = lerpf(q[P.BW], q[P.HW] + dr, .8)
	else: q[P.HW] = -6. if not wirft else lerpf(18., -30., aus) ; q[P.BW] = -4. if not wirft else lerpf(28., -42., aus)
	var w := deg_to_rad(clampf(rel - q[P.HW] - q[P.BW], -110., 110.)); var l := .34 if not wirft else lerpf(lerpf(.58, .18, aus), .4, nach); var q2 := deg_to_rad(-34. if art() == "nadel" else 30.) * (aus if wirft else .4) + deg_to_rad(40. if art() == "nadel" else -46.) * nach * float(wirft)
	q[P.LX] = -sin(w + q2) * l - .06; q[P.LZ] = cos(w + q2) * l; q[P.LY] = lerpf(.02, .16, aus) if wirft else -.04; q[P.KW] = clampf(rel, -70., 70.); return q
static func zughaltung(u: float) -> PackedFloat32Array: baue(); return Posen.misch(_hand["leer"], _hand["voll"], 1. - pow(1. - u, 2.2))
static func keys(n: String) -> Array: baue(); return _hand[n]
static func baue() -> void:
	if not _hand.is_empty(): return
	Posen.bereite(); var h := Posen.h; var a: PackedFloat32Array = h.call(Posen.bogen["pfeil"]["aus"], {"HY": -.2, "FLX": -.14, "FLZ": .4, "FRX": .18, "FRZ": -.38}); var ab: PackedFloat32Array = h.call(a, {"GW": -106, "GR": .52, "GH": .12, "BW": -24}); var r: PackedFloat32Array = h.call(a, {"HY": -.17, "HW": -44, "GW": -70, "GR": .4, "GH": -.2, "LX": -.5, "LY": -.1, "LZ": .24})
	_hand["voll"] = a; _hand["leer"] = h.call(a, {"GW": -18, "GR": .62, "GH": .14}); _hand["b_schuss"] = [[.03, ab, .6], [.16, h.call(ab, {"GR": .54, "HN": -3}), 1.], [.44, r, 1.2]]
# Schuss im Finisher: nur das Bild, den Rest macht der Ablauf
func finale(n: Ninja, g: Samurai, teil: String) -> void:
	var z: Vector3 = g.teil_ort(teil); var o := n.global_position + Vector3(0, 1.25, 0); var d := z - o; var w := art(); var x := _ding(w); x.merge({"art": w, "o": z, "d": Vector3(d.x, 0, d.z).normalized(), "voll": true, "gold": false, "heim": false, "blut": sp.blutkunst.form, "weg": Vector2(d.x, d.z).length() - 1., "t": 0.}); _lege(x); (x["m"] as Node).queue_free(); var s: MeshInstance3D = x["s"]; sp.nach(.07, func() -> void: if is_instance_valid(s): s.queue_free())
	sp.blut.spritz(z, x["d"], 1.1); sp.blut.stoss(z, Vector3.UP, 1.6, true, .4); g.ruckeln(x["d"], .7); sp.klang.spiel("stich", o, 1., .9); sp.klang.spiel("hieb1", o, -4., 1.6); sp.stopp = maxf(sp.stopp, .05); sp.ruettel = minf(sp.ruettel + .25, .9)
