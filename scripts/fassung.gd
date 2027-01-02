class_name Fassung extends Node3D
# Die Meister in neuer Fassung: wer einen oft geschlagen hat, trifft ihn veraendert wieder. Haengt am Meister, bringt Wetter, Farben, Begleiter und neue Angriffe mit.
# Was am Boden droht (gef), laeuft hier weiter, auch wenn der Meister gerade etwas anderes tut
const WER := {
	"reiher": {"titel": "THE HERON IN THE STORM", "zeile": "She waited for the weather.", "licht": [Vector3(.66, .76, 1.08), Vector3(.1, .14, .4), Vector3(.34, .42, .86), Vector3(.2, .7, 1.6)], "ton": Vector3(.35, .8, 1.5), "regen": 1.},
	"tor": {"titel": "THE GATEKEEPER, MOUNTED", "zeile": "The gate came to you.", "licht": [Vector3(1.02, .74, .62), Vector3(.34, .16, .3), Vector3(.92, .3, .16), Vector3(1.5, .4, .03)], "ton": Vector3(1.4, .7, .12), "regen": 0.},
	"glocke": {"titel": "THE BELL BELOW", "zeile": "Nobody pulled it up this time.", "licht": [Vector3(.42, .78, .96), Vector3(.02, .1, .34), Vector3(.1, .5, .62), Vector3(.05, 1.1, 1.3)], "ton": Vector3(.15, 1., 1.5), "regen": 9.},
	"weiss": {"titel": "THE TWIN, TWICE", "zeile": "It looked into the ice. The ice looked back.", "licht": [Vector3(.82, .84, .98), Vector3(.3, .3, .46), Vector3(.5, .5, .6), Vector3(1.6, .05, .08)], "ton": Vector3(1.5, .1, .12), "regen": -1.},
	"spieler": {"titel": "THE PUPPETEER'S HAND", "zeile": "There was always a longer string.", "licht": [Vector3(1.04, .78, .58), Vector3(.24, .1, .24), Vector3(.8, .08, .1), Vector3(1.6, .7, .1)], "ton": Vector3(1.4, .9, .3), "regen": 0.},
	"schatten": {"titel": "THE SHADE, UNFOLDED", "zeile": "He sketched you more than once.", "licht": [Vector3(.86, .74, 1.), Vector3(.24, .08, .36), Vector3(.7, .2, .66), Vector3(1.4, .1, 1.2)], "ton": Vector3(1.3, .3, 1.1), "regen": 0.},
	"archivar": {"titel": "THE ARCHIVIST, UNBOUND", "zeile": "Every page he swallowed wants out.", "licht": [Vector3(.6, .62, .98), Vector3(.14, .1, .34), Vector3(.5, .34, .78), Vector3(1.6, .5, .05)], "ton": Vector3(1.6, .62, .14), "regen": 0.}}
# Neue Angriffe: [Haltung des Meisters, golden, ab welcher Entfernung, Dauer]
const NEU := {"blitz": ["sturm", true, 12., 1.3], "wirbel_": ["tanz", true, 12., .9], "boe": ["federn", false, 9., .7], "ritt": ["stoss", false, 14., 1.6], "baeumt": ["spalt", true, 6., 1.1], "pfiff": ["welle", true, 12., 1.2], "echo": ["laeuten", true, 9., 1.5], "sog": ["flut", true, 12., .8], "blasen": ["flut", false, 12., .9],
	"kreuz": ["zug", true, 12., .9], "tausch": ["federn", false, 12., .45], "fang": ["federn", true, 12., .7], "hand": ["sturm", true, 12., 1.5], "dreifach": ["federn", true, 12., .9], "zeilen": ["federn", true, 12., .75], "buecher": ["sturm", true, 12., 1.3]}
const KETTEN := {
	"reiher": [[[["blitz", 1.]], [["wirbel_", .9]], [["boe", .8], ["zug", .6]]], [[["blitz", .8]], [["wirbel_", .8], ["zug", .6]], [["boe", .65], ["boe", .5], ["zug", .5]]]],
	"tor": [[[["ritt", 1.05], ["ritt", .85]], [["ritt", 1.]], [["baeumt", 1.]], [["weit", .84], ["rueck", .58]], [["rueck", .7], ["baeumt", .9]], [["ritt", .95], ["weit", .6]]], [[["pfiff", .95]], [["pfiff", .9], ["sprung", 1.]]], [[["pfiff", .8], ["quer", .5]], [["pfiff", .8]]]],
	"glocke": [[[["echo", 1.]], [["sog", 1.5]], [["blasen", .9]]], [[["echo", .85]], [["sog", 1.3], ["spalt", .7]], [["blasen", .8], ["laeuten", .9]]]],
	"weiss": [[[["kreuz", .95]], [["tausch", .6], ["zug", .6]], [["tausch", .55], ["quer", .5], ["quer", .36]]], [[["kreuz", .8], ["kreuz", .7]], [["tausch", .5], ["tausch", .45], ["zug", .55]], [["kreuz", .8], ["tanz", .6]]]],
	"spieler": [[[["fang", 1.05], ["quer", .6], ["quer", .42]], [["hand", 1.]]], [[["hand", .85]], [["fang", .9], ["quer", .52], ["feger", .95]], [["hand", .8], ["zug", .6]]]],
	"schatten": [[[["dreifach", 1.]], [["dreifach", .9], ["zug", .6]]], [[["dreifach", .8], ["zug", .5], ["quer", .4]], [["dreifach", .75]]]],
	"archivar": [[[["zeilen", 1.3]], [["buecher", 1.]], [["zeilen", 1.25], ["zug", .6]]], [[["wirbel_", .9], ["zug", .6]], [["zeilen", 1.15], ["quer", .46], ["quer", .36]], [["buecher", .9]]], [[["buecher", .85], ["zug", .5]], [["zeilen", 1.05], ["zeilen", 1.]], [["wirbel_", .8], ["federn", .5]]]]}
static func art(g: Samurai) -> String: return "tor" if g is Waechter else "glocke" if g is Glocke else "weiss" if g is Zwilling else "spieler" if g is Puppenspieler else "schatten" if g is Schatten else "archivar" if g is Archivar else "reiher" if g.get_script() == Reiherin else ""
# Kommt er in neuer Fassung?  Immer mit dem Schwur "Old Grudges", sonst nach dem zweiten Sieg jedes zweite Mal
static func wann(sp: Spiel, k: String) -> bool:
	if k == "" or sp.argumente.get("fassung", "") == "0": return false
	if sp.argumente.has("fassung"): return true
	if sp.lauf.modus == "ring": return int(Uebung.w["fassung"]) == 1
	if sp.lauf.modus == "woche": return Woche.schwur(sp.lauf, "groll")      # fuer alle derselbe Lauf
	var s := int(Stimmen.gewonnen.get(k, 0)); if Werk.schwur.has("groll") and s > 0: return true
	return s >= 2 and s % 2 == 0 and not sp.pruefung and not sp.uebung

var b: Samurai; var sp: Spiel; var k := ""; var gef: Array[Dictionary] = []; var altT := -1.; var wind := Vector3.ZERO; var windT := 5.; var striche: Array[Dictionary] = []; var ross: Ross; var sattel := 0.; var doppel: Array[Koerper] = []; var dO: Array[Vector3] = []; var dY: Array[float] = []; var dT: Array[float] = []; var zug: Array[Dictionary] = []; var faden := MeshInstance3D.new(); var gefangen := 0.; var hiebN := -1; var ende_ := false; var vorO := Vector3.ZERO; var vorD := Vector3.ZERO; var L := 8.; static var _blase: QuadMesh
static func neu(g: Samurai, kk: String) -> Fassung:
	var f := Fassung.new(); f.b = g; f.sp = g.sp; f.k = kk; g.fass = f; g.add_child(f); f.richte(); return f
func richte() -> void:
	top_level = true; var W: Dictionary = WER[k]; b.titel = W["titel"]; b.satz = b.satz.duplicate(); var P: Dictionary = Posen.wae if k == "tor" else Posen.glocke if k == "glocke" else Posen.reiher
	for n: String in NEU: if P.has(NEU[n][0]): b.satz[n] = P[NEU[n][0]]
	if b is Reiherin: (b as Reiherin).fest = (b as Reiherin).fest + NEU.keys(); (b as Reiherin).ton_ = W["ton"]
	b.setze("akzent", W["ton"] * .62); b.setze("glut", (W["ton"] as Vector3) * 1.1); b.lebenMax *= 1.12; b.leben = b.lebenMax; farben(W["licht"]); _wetter(W["regen"])
	faden.mesh = Samurai._kq; faden.top_level = true; faden.visible = false; faden.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; faden.extra_cull_margin = 9.; add_child(faden)
	match k:
		"tor": ross = Ross.new(); ross.sp = sp; add_child(ross); ross.global_position = Vector3(0, 0, -7.6); ross.yaw = PI; sattel = .95; b.fern = 5.4; b.tempo_ = 5.6; b.wende = .6
		"weiss": _doppel("samurai_zwilling", "kopf_zwilling", "kodachi")
		"schatten": for i in 2: _doppel("samurai_schatten", "kopf_schatten", "kodachi")
func _doppel(leib: String, kopf: String, waffe: String) -> void:
	var d := Koerper.new(); d.top_level = true; add_child(d); d.bau(leib, kopf, waffe); d.scale = b.scale; d.setze("da", 0.); d.setze("saat", b.saat); d.setze("akzent", (WER[k]["ton"] as Vector3) * .5); d.setze("glut", WER[k]["ton"]); doppel.append(d); dO.append(Vector3.ZERO); dY.append(0.); dT.append(0.)
func farben(Z: Array) -> void:
	var F: Array = Spiel.FARBEN[sp.schauplatz]; var N_ := ["licht_ton", "schatten_ton", "laub_ton", "ader_ton"]; sp.create_tween().tween_method(func(u: float) -> void: for v: ShaderMaterial in sp.verdeck: for i in 4: v.set_shader_parameter(N_[i], (F[i] as Vector3).lerp(Z[i], u)), 0., 1., 1.4)
func _wetter(r: float) -> void:
	if r == 0.: return
	if r > 8.: r = 0.      # unter Wasser regnet es nicht
	sp.regen.visible = r > 0.; sp.flocken.visible = r < 0.; if r < 0.: sp.flocken.multimesh.visible_instance_count = 420
	for v: ShaderMaterial in sp.verdeck: v.set_shader_parameter("regen", maxf(r, 0.))
func macht(n: String) -> bool: return NEU.has(n)
func ketten(i: int) -> Array: return KETTEN[k][mini(i, (KETTEN[k] as Array).size() - 1)]
func weit(n: String) -> float: return NEU[n][2]
func beritten() -> bool: return k == "tor" and (b as Waechter).abschnitt == 0

# ---- Was droht: Kreise, Linien, Wirbel, Blasen, das Pferd
func kreis(o: Vector3, d: float, gr: float, was := "") -> Dictionary:
	if Krieger._dq == null: Krieger._dq = PlaneMesh.new(); Krieger._dq.size = Vector2.ONE * 2.; Krieger._dq.material = Bilder.stoff("drohung", 0)
	o = sp.halte(o, .3); o.y = 0.; var m := _mesh(Krieger._dq); m.global_transform = Transform3D(Basis().scaled(Vector3(gr, 1, gr)), o + Vector3(0, .1, 0)); var x := {"art": "kreis", "o": o, "t": 0., "d": d, "g": gr, "m": m, "was": was}; gef.append(x); sp.klang.spiel("ting", o, -10., 1.3); return x
func linie(o: Vector3, d: Vector3, dauer: float, wer := -1) -> void:
	if Waechter._lq == null: Waechter._lq = PlaneMesh.new(); Waechter._lq.size = Vector2(26., 1.6); Waechter._lq.material = Bilder.stoff("linie", 0)
	o.y = 0.; d = d.normalized(); var m := _mesh(Waechter._lq); m.global_transform = Transform3D(Basis(Vector3.UP, atan2(-d.z, d.x)), o + Vector3(0, .11, 0)); m.set_instance_shader_parameter("riss", Vector3(Abgrund.N.x, Abgrund.N.y, Abgrund.D if sp.abgrund.offen else 99.)); gef.append({"art": "linie", "o": o, "dir": d, "t": 0., "d": dauer, "g": .85, "m": m, "wer": wer, "was": ""})
func _mesh(q: Mesh) -> MeshInstance3D: var m := MeshInstance3D.new(); m.mesh = q; m.top_level = true; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.extra_cull_margin = 6.; add_child(m); return m
func _quer(x: Dictionary, o: Vector3) -> float: var r := o - (x["o"] as Vector3); r.y = 0.; return absf(r.cross(x["dir"]).y)
func _wunde(o: Vector3) -> void: sp.ninja.treffer(o, 1)
# Golden: wer gerade springt, ist knapp vorbei, alle anderen trifft es
func _streift(o: Vector3) -> void:
	if sp.ninja.zustand == Ninja.SPRUNG: sp.knapp()
	else: _wunde(o)
func _gefahren(dt: float) -> void:
	var n := sp.ninja; var N_ := n.global_position; N_.y = 0.
	for i in range(gef.size() - 1, -1, -1):
		var x := gef[i]; x["t"] += dt; var u := float(x["t"]) / float(x["d"]); var fort := false
		match x["art"]:
			"kreis":
				(x["m"] as MeshInstance3D).set_instance_shader_parameter("t", clampf(u, 0., 1.)); if x.has("folgt") and u < .7: var z := sp.halte((x["o"] as Vector3).lerp(N_, 1. - exp(-dt * float(x["folgt"]))), .4); z.y = 0.; x["o"] = z; (x["m"] as Node3D).global_position = z + Vector3(0, .1, 0)
				if x.has("ding"): (x["ding"] as Node3D).global_position = (x["o"] as Vector3) + Vector3(0, maxf(0., (1. - u) * float(x["d"]) * 22.), 0); (x["ding"] as Node3D).visible = u > .5
				if u >= 1.: fort = true; _schlaegt_ein(x, N_)
			"linie":
				(x["m"] as MeshInstance3D).set_instance_shader_parameter("t", clampf(u, 0., 1.))
				if u >= 1.: fort = true; var d: Vector3 = x["dir"]; var h := Hieb.neu(sp, b, Basis(Vector3.UP, Ninja.winkel(d)), .8, 0, 0, 1, .7, .4, 24.); h.wer = null; h.faerbe(Spiel.GOLD); h.global_position = (x["o"] as Vector3) + Vector3(0, .8, 0) - d * 12.; sp.klang.spiel("iai", x["o"], -2., 1.1); sp.ruettel = maxf(sp.ruettel, .35); if _quer(x, N_) < .8: _wunde(x["o"])
				if u >= 1. and x["was"] == "zeile": for j in 3: sp.glut.lege((x["o"] as Vector3) + (x["dir"] as Vector3) * (j * 3.4 - 3.4), .25); sp.funke((x["o"] as Vector3) + (x["dir"] as Vector3) * (j * 3.4 - 3.4) + Vector3(0, .4, 0), 1.5, Vector3(1., .5, .08))
			"wirbel":
				var o: Vector3 = x["o"]; var v: Vector3 = x["v"]; v = v.lerp((N_ - o).normalized() * 2.9, 1. - exp(-dt * .9)); x["v"] = v; o = sp.halte(o + v * dt, .6); o.y = 0.; x["o"] = o; x["pause"] = float(x["pause"]) - dt; var ein := smoothstep(0., .6, x["t"]) * (1. - smoothstep(float(x["d"]) - .5, float(x["d"]), x["t"]))
				for j in (x["p"] as Array).size(): var f: Node3D = x["p"][j]; var h := fposmod(j * .137 + float(x["t"]) * .7, 1.); var w := j * 2.4 + float(x["t"]) * (11. - 4. * h); var r := (.3 + 1.0 * h * h) * ein; f.global_transform = Transform3D(Basis(Vector3.UP, -w) * Basis(Vector3.RIGHT, 1.1) * Basis().scaled(Vector3.ONE * (.45 + .6 * h) * maxf(ein, .01)), o + Vector3(cos(w) * r, .1 + 3.1 * h, sin(w) * r))
				if fmod(float(x["t"]), .16) < dt: sp.blut.stoss(o + Vector3(0, .15, 0), Vector3.ZERO, .9, false, .35)
				if ein > .9 and N_.distance_to(o) < 1.05 and float(x["pause"]) <= 0. and n.zustand not in [Ninja.FINAL, Ninja.TOT]: x["pause"] = .9; _streift(o)
				if u >= 1.: fort = true; for f: Node in x["p"]: f.queue_free()
			"blase":
				var o: Vector3 = x["o"]; var z := N_ + Vector3(0, .95, 0) - o; o += (z.normalized() * 1.7 + Vector3(sin(float(x["t"]) * 2.3 + i), 0, cos(float(x["t"]) * 1.9 + i * 2.)) * .8) * dt; x["o"] = o; (x["m"] as Node3D).global_position = o; (x["m"] as MeshInstance3D).set_instance_shader_parameter("g", minf(float(x["t"]) * 2.4, 1.) * (1. + .06 * sin(float(x["t"]) * 7.)))
				var nah := Vector2(z.x, z.z).length(); if n.zustand == Ninja.HIEB and n.t < .2 and nah < 2.3 and Ninja.richt(n.yaw).dot(-z.normalized()) > .1: fort = true
				elif nah < .75 and n.zustand not in [Ninja.FINAL, Ninja.TOT, Ninja.SPRUNG] and float(x["t"]) > .5: fort = true; _wunde(o)
				elif u >= 1.: fort = true
				if fort: sp.druckwelle(o, .9, WER[k]["ton"], .25); sp.klang.spiel("platsch", o, -5., 1.7)
			"ross":
				if u >= 0.: ross.global_position = (x["o"] as Vector3).lerp(x["z"], minf(u, 1.)); ross.yaw = Ninja.winkel(x["dir"])
				if u > 0. and u < 1. and not x["getan"] and (ross.global_position - (x["dir"] as Vector3) * -.6).distance_to(N_) < 1.45: x["getan"] = true; _streift(ross.global_position)
				if u >= 1.: fort = true; ross.visible = false
		if fort: if x.has("m"): (x["m"] as Node).queue_free()
		if fort: gef.remove_at(i)
func _schlaegt_ein(x: Dictionary, N_: Vector3) -> void:
	var o: Vector3 = x["o"]; var g: float = x["g"]; var nah := N_.distance_to(o) < g + .1; sp.ruettel = maxf(sp.ruettel, .4)
	match x["was"]:
		"blitz": _blitz(o); sp.druckwelle(o, g * 1.2, WER[k]["ton"], .3, true)
		"hand": sp.klang.spiel("wumm", o, 2., .7); sp.klang.spiel("bruch", o, -3., .6); sp.druckwelle(o, g * 1.2, Spiel.GOLD, .4, true); sp.welt.rund(o, g * .8, 3); sp.ruettel = .9; var d: Node = x["ding"]; sp.nach(.55, func() -> void: if is_instance_valid(d): d.queue_free())
		"sog": sp.fontaene(o, 2.2); sp.fontaene(o + Vector3(1.4, 0, .6), 1.4); sp.fontaene(o + Vector3(-1.2, 0, .9), 1.4); sp.klang.spiel("glocke", o, 2., .6); sp.druckwelle(o, g, Spiel.GOLD, .45, true); sp.welt.rund(o, g * .8, 3); sp.ruettel = .9
		"buch": sp.klang.spiel("wumm", o, 0., .9); sp.klang.spiel("zuend", o, -3., .9); sp.druckwelle(o, g * 1.2, Spiel.GOLD, .35, true); sp.funke(o + Vector3(0, .3, 0), 2.4, Vector3(1., .5, .08)); sp.welt.rund(o, g * .7, 2); sp.ruettel = maxf(sp.ruettel, .6); sp.glut.lege(o, .3); var d: Node3D = x["ding"]; d.global_position = o + Vector3(0, .12, 0); sp.nach(1.4, func() -> void: if is_instance_valid(d): d.queue_free())
		"nach": var h := Hieb.neu(sp, b, Basis(Vector3.UP, x["yaw"]), 1.1, -80, 80, g, .6, .26); h.wer = null; h.global_position = o + Vector3(0, 1.1, 0) - Ninja.richt(x["yaw"]) * .6; h.faerbe(Spiel.GOLD); sp.klang.spiel("hieb1", o, -4., .8)
		_: sp.klang.spiel("wumm", o, -4., 1.); sp.druckwelle(o, g, Spiel.GOLD, .35, true); sp.welt.rund(o, g * .8, 2)
	if nah: _wunde(o)
# Ein Blitz: vier Zacken aus dem Himmel, kurz und hell
func _blitz(o: Vector3) -> void:
	var a := o + Vector3(randf_range(-1.6, 1.6), 8.5, randf_range(-2., .5)); sp.klang.spiel("bruch", o, -3., 1.5); sp.klang.spiel("wumm", o, -3., 1.3); sp.funke(o + Vector3(0, .3, 0), 2., WER[k]["ton"])
	for i in 5: var z := o + (a - o) * (1. - (i + 1) / 5.) + (Vector3(randf_range(-.7, .7), 0, randf_range(-.4, .4)) if i < 4 else Vector3.ZERO); var m := _mesh(Samurai._kq); b._stab(m, a, z, .42 - .03 * i, 1., WER[k]["ton"]); striche.append({"m": m, "t": 0., "d": .2, "v": Vector3.ZERO}); a = z
func _strich(o: Vector3, v: Vector3, l: float, dauer: float) -> void: var m := _mesh(Samurai._kq); b._stab(m, o, o - v.normalized() * l, .07, 1., (WER[k]["ton"] as Vector3) * .8); striche.append({"m": m, "t": 0., "d": dauer, "v": v})
func _perle(o: Vector3) -> void:
	if _blase == null: _blase = QuadMesh.new(); _blase.size = Vector2(1.15, 1.15); _blase.material = Bilder.stoff("blase", 6)
	var m := _mesh(_blase); m.global_position = o; m.set_instance_shader_parameter("g", randf_range(.08, .26)); striche.append({"m": m, "t": 0., "d": randf_range(1.2, 2.2), "v": Vector3(randf_range(-.3, .3), randf_range(1.6, 3.), 0)})
func leere() -> void:
	for x in gef:
		for w: String in ["m", "ding"]: if x.has(w) and is_instance_valid(x[w]): (x[w] as Node).queue_free()
		for f: Node in x.get("p", []): f.queue_free()
	gef.clear(); faden.visible = false; gefangen = 0.; zug.clear()

# ---- Angriffe
func bei(x: float) -> bool: return b.t >= x and altT < x
func beginnt() -> void: altT = -1.; vorO = b.global_position; vorO.y = 0.
func _los() -> void: b.zustand = Samurai.SCHLAG; b.t = 0.; altT = -1.; b.start = b.p.duplicate(); b.start[Posen.DR] = 0.; b.getan = false; b.abgelenkt_ = false; vorO = b.global_position; vorO.y = 0.
func _weiter() -> void:
	b.direkt = false; b.luft = 0.; b.getan = true
	if b.kettenI + 1 < b.kette.size(): b.kettenI += 1; b._hole_aus()
	elif b.abgelenkt_: b.zustand = Samurai.PRALL; b.t = 0.; b.start = b.p.duplicate(); b.mische = 0.
	else: b._los()
func aus(dt: float, ab: float, r: Vector3) -> Vector3:
	var s := b.schlagart; var n := sp.ninja; var o := b.global_position; o.y = 0.; var soll := Vector3.ZERO; var ph: int = b.get("abschnitt"); b.dreh_ = 6. if b.t < b.ausT * .78 else 0.
	match s:
		"blitz": b.luft = .6 * smoothstep(.2, 1., b.t / b.ausT)
		"ritt":
			b.dreh_ = 9. if b.t < b.ausT * .82 else 0.; if b.t < b.ausT * .55 and ab < 6.: soll = -r * 3.4
			if bei(.1): sp.klang.spiel("einzug", o, -2., .5)
		"baeumt": ross.steigtZiel = 1.; if bei(.15): sp.klang.spiel("laut_tief", o, 2., 1.7); kreis(o + r * 2., b.ausT + .06, 3.)
		"pfiff": if bei(.12): sp.klang.spiel("ting", o, 3., 2.2); _ross_los(.95)
		"sog":
			if bei(.1): kreis(o, b.ausT + .05, 3.5, "sog"); sp.klang.spiel("einzug", o, 2., .5)
			b.dreh_ = 2.; if b.t > .25: _schiebe(-r * 3.9 * dt); if fmod(b.t, .05) < dt: var w := randf() * TAU; var q := o + Vector3(cos(w), 0, sin(w)) * randf_range(4., 8.) + Vector3(0, randf_range(.2, 1.4), 0); _strich(q, (o - q).normalized() * 9., 1.2, .4)
		"kreuz":
			b.dreh_ = 0.; if bei(.08): var N_ := n.global_position; b.yaw = Ninja.winkel(N_ - o); vorD = Ninja.richt(b.yaw); linie(N_, vorD, b.ausT, -1); var p_ := dO[0]; var q := (N_ - p_) * Vector3(1, 0, 1); dY[0] = Ninja.winkel(q); linie(N_, q, b.ausT + .3, 0); zug.append({"i": 0, "von": p_, "d": q.normalized(), "t": -b.ausT + b.t - .3, "L": q.length() + 3.2})
		"tausch": if bei(b.ausT * .6): _tausche()
		"fang":
			if bei(.05): var x := kreis(n.global_position, b.ausT, 1.25, "fang"); x["folgt"] = 6.
			_faden(n.global_position if b.t < b.ausT * .7 else _letzter_kreis())
		"hand", "buecher": b.luft = .4 * smoothstep(.2, 1., b.t / b.ausT)
		"zeilen":      # er schreibt Zeile um Zeile dorthin, wo man gerade steht
			b.dreh_ = 6.; for i in 3: if bei(b.ausT * (.05 + .3 * i)): var z := n.global_position; linie(z, Vector3.RIGHT.rotated(Vector3.UP, [.35, -.5, 1.57][i] + randf_range(-.2, .2)), b.ausT * .78); gef[-1]["was"] = "zeile"; sp.klang.spiel("laut_papier", z, -1., .8 + .15 * i)
		"dreifach": if bei(.06): _umringe()
		"wirbel_", "boe", "blasen", "echo": pass
	altT = b.t; if b.t > b.ausT: _los(); _anfang(s, ph, ab)
	return soll
func _letzter_kreis() -> Vector3:
	for x in gef: if x["was"] == "fang": return x["o"]
	return sp.ninja.global_position
func _anfang(s: String, ph: int, ab: float) -> void:
	var o := b.global_position; o.y = 0.; var d := Ninja.richt(b.yaw); var n := sp.ninja; var ton: Vector3 = WER[k]["ton"]
	match s:
		"blitz":      # Blitze laufen in Reihen ueber den Hof, in der zweiten Haelfte ueber Kreuz
			for j in 1 + ph: var q := (n.global_position - o).normalized().rotated(Vector3.UP, 1.5 * j); for i in 7: kreis(n.global_position * Vector3(1, 0, 1) + q * (i - 2.5) * 1.9, .62 + .13 * i + .35 * j, 1.05, "blitz")
			b.luft = .6
		"wirbel_": _wirbel_los(ph, o, d)
		"ritt":
			vorD = d; L = clampf(ab + 5.5, 7., 15.); var z := sp.halte(o + d * L, 1.2); z.y = 0.; L = maxf(1., z.distance_to(o)); b.direkt = true; sp.klang.spiel("sprung", o, 2., .5); var h := Hieb.neu(sp, b, Basis(Vector3.UP, b.yaw), 1.4, 0, 0, 1, .7, .5, L); h.wer = null; h.global_position = o + Vector3(0, 1.4, 0) + d * 1.5
		"baeumt": ross.steigtZiel = 0.; b.getan = true; var h := o + d * 1.9; sp.welt.rund(h, 2.6, 3); sp.klang.spiel("wumm", h, 3., .6); sp.ruettel = .9; sp.ring(h, 7.2, 10.)
		"pfiff", "sog", "dreifach", "kreuz", "tausch", "zeilen": b.getan = true; if s == "kreuz": b.direkt = true; L = (n.global_position - o).length() + 3.2; vorO = o
		"echo": sp.klang.spiel("glocke", o, 3., .66); sp.ring(o + d * 1.5, 6.6 + ph, 9.5, Spiel.GOLD, true); b.getan = true
		"blasen": for i in 4 + 2 * ph: _blase_(o + Vector3(cos(i * 1.9), 0, sin(i * 1.9)) * 1.6 + Vector3(0, 1.1, 0), 7.)
		"boe":
			sp.klang.spiel("wirbel", o, 2., .7); sp.druckwelle(o + d, 3.4, ton, .5, true); var za := 5 + 2 * ph; for i in za: (b as Krieger).schiesse(o + Vector3(0, 1.25, 0) + d * .6, d.rotated(Vector3.UP, deg_to_rad((i - (za - 1) * .5) * 15.)), 12., "feder")
			wind = d * 5.5; windT = .55; b.getan = true
		"fang": if gefangen > 0.: sp.klang.spiel("zieh", n.global_position, 2., .7)
		"hand": for i in 3 + ph: var x := kreis(n.global_position + (n.v * .35 if i % 2 == 0 else Vector3(randf_range(-2.4, 2.4), 0, randf_range(-2.4, 2.4))), .85 + .34 * i, 2.15, "hand"); x["folgt"] = 2.6; var m := _mesh(Modell.netz("kreuz", Modell.lade("kreuz"))); m.material_override = Koerper.material(); m.scale = Vector3.ONE * 2.3; m.rotation = Vector3(PI + .16, randf() * TAU, .12); m.visible = false; m.set_instance_shader_parameter("akzent", ton); x["ding"] = m
		"buecher": for i in 4 + ph: _buch(n.global_position + (n.v * .35 if i % 2 == 0 else Vector3(randf_range(-2.8, 2.8), 0, randf_range(-2.8, 2.8))), .8 + .27 * i)
# Ein Folioband faellt von ganz oben und brennt dort weiter, wo er liegt
func _buch(o: Vector3, d: float) -> void:
	var x := kreis(o, d, 1.6, "buch"); x["folgt"] = 2.4; var m := _mesh(Modell.netz("fd_buch", Modell.lade("fd_buch"))); m.material_override = Koerper.material(); m.scale = Vector3.ONE * 3.4; m.rotation = Vector3(randf_range(-.5, .5), randf() * TAU, randf_range(-.4, .4)); m.visible = false; m.set_instance_shader_parameter("akzent", WER[k]["ton"]); x["ding"] = m
func _wirbel_los(ph: int, o: Vector3, d: Vector3) -> void:
	sp.klang.spiel("wirbel", o, 1., .6); b.getan = true
	for j in 1 + ph:
		var P := []; for i in 30: var fn := "brandseite" if k == "archivar" else "feder"; var f := _mesh(Modell.netz(fn, Modell.lade(fn))); f.material_override = Koerper.material(); f.set_instance_shader_parameter("akzent", WER[k]["ton"]); P.append(f)
		gef.append({"art": "wirbel", "o": o + d.rotated(Vector3.UP, (j - ph * .5) * 1.6) * 1.8, "v": d * 2., "t": 0., "d": 6.5, "g": 1.05, "p": P, "pause": 0., "was": ""})
func _blase_(o: Vector3, dauer: float) -> void:
	if _blase == null: _blase = QuadMesh.new(); _blase.size = Vector2(1.15, 1.15); _blase.material = Bilder.stoff("blase", 6)
	var m := _mesh(_blase); m.global_position = o; m.set_instance_shader_parameter("saat", randf() * 9.); m.set_instance_shader_parameter("g", .01); gef.append({"art": "blase", "o": o, "t": -.05 * gef.size(), "d": dauer, "g": .75, "m": m, "was": ""}); sp.klang.spiel("platsch", o, -10., 1.5)
func schlag(dt: float, ab: float, r: Vector3) -> Vector3:
	var s := b.schlagart; var n := sp.ninja; var o := b.global_position; o.y = 0.; var soll := Vector3.ZERO; var ende: float = NEU[s][3]; b.dreh_ = 0.
	match s:
		"ritt":
			var u := clampf(b.t * 17. / L, 0., 1.); soll = (vorO + vorD * L * u - o) / maxf(dt, .001) if u < 1. else Vector3.ZERO; var z := n.global_position - o; z.y = 0.; var pr := z.dot(vorD)
			if not b.getan and pr < 1.7 and pr > -1.2 and (z - vorD * pr).length() < 1.55: b.getan = true; b._trifft(n); sp.klang.spiel("hieb0", o, 0., .6)
			if b.zustand != Samurai.SCHLAG: return Vector3.ZERO
			if u >= 1.: b.direkt = false; b.getan = true; b.dreh_ = 5.; ende = L / 17. + .28
			else: ende = 9.
		"kreuz":
			var u := clampf(b.t / .17, 0., 1.); soll = (sp.halte(vorO + vorD * L * u, .5) * Vector3(1, 0, 1) - o) / maxf(dt, .001) if u < 1. else Vector3.ZERO; if u >= 1.: b.direkt = false; b.dreh_ = 7.
		"fang":
			if gefangen > 0.:
				gefangen -= dt; _faden(n.global_position); ende = 9.; if n.zustand == Ninja.SPRUNG: gefangen = 0.; sp.knapp()
				elif ab > 2.3: _schiebe(-r * minf(13. * dt, ab - 2.2))
				else: gefangen = 0.
				if gefangen <= 0.: ende = 0.
			else: ende = .12 if b.kettenI + 1 < b.kette.size() and ab < 3.4 else ende; faden.visible = false
			b.getan = true
		"blitz": b.luft = maxf(0., .6 - b.t * .7); b.getan = true
		"zeilen": b.getan = true
		"hand", "buecher": b.luft = maxf(0., .4 - b.t * .4); b.getan = true
		"blasen": b.getan = true
	altT = b.t; if b.t > ende: faden.visible = false; _weiter()
	return soll
func _schiebe(d: Vector3) -> void: var n := sp.ninja; if n.zustand not in [Ninja.FINAL, Ninja.TOT, Ninja.IAI] and not sp._steht(): n.global_position = sp.halte(n.global_position + d, .4)
func _faden(z: Vector3) -> void: faden.visible = true; b._stab(faden, b.global_transform * b.griff, Vector3(z.x, .9, z.z), .09, 1., WER[k]["ton"])
func _tausche() -> void:
	var o := b.global_position; var q := sp.halte(dO[0], b.dick); for x: Vector3 in [o, q]: sp.blut.stoss(x + Vector3(0, 1., 0), Vector3.ZERO, 2.2, false, .45)
	b.global_position = Vector3(q.x, 0., q.z); dO[0] = Vector3(o.x, 0., o.z); dT[0] = 1.; b.yaw = Ninja.winkel(sp.ninja.global_position - q); dY[0] = Ninja.winkel(sp.ninja.global_position - o); sp.klang.spiel("sprung", q, 0., 1.3); var d := Ninja.richt(dY[0]); for i in 3: (b as Krieger).schiesse(o + Vector3(0, 1.2, 0) + d * .6, d.rotated(Vector3.UP, (i - 1) * .24), 12., "kunai")
func _umringe() -> void:
	var N_ := sp.ninja.global_position; var w0 := Ninja.winkel(b.global_position - N_)
	for i in 2: var q := N_ + Ninja.richt(w0 + (2.1 if i == 0 else -2.1)) * 4.4; q = sp.halte(q, .5); q.y = 0.; dO[i] = q; dT[i] = b.ausT + .3 * i + .7; var d := (N_ - q) * Vector3(1, 0, 1); dY[i] = Ninja.winkel(d); linie(N_, d, b.ausT + .3 * i); sp.blut.stoss(q + Vector3(0, 1., 0), Vector3.ZERO, 2., false, .45); zug.append({"i": i, "von": q, "d": d.normalized(), "t": -b.ausT - .3 * i, "L": d.length() + 3.2})
	sp.klang.spiel("einzug", N_, -2., 1.2)
func _ross_los(d: float) -> void:
	for x in gef: if x["art"] == "ross": return
	var q := Abgrund.laengs() if sp.abgrund.offen else Vector3.RIGHT.rotated(Vector3.UP, randf() * PI); if randf() < .5: q = -q
	var N_ := sp.ninja.global_position + sp.ninja.v * .2; N_.y = 0.; linie(N_, q, d); ross.visible = true; var von := N_ - q * 15.; ross.global_position = von; ross.alt = von; gef.append({"art": "ross", "o": von, "z": N_ + q * 15., "dir": q, "t": -d + .32, "d": .95, "getan": false, "was": ""})

# ---- Laeuft immer mit
func takt(dt: float) -> void:
	_gefahren(dt); var tot := b.zustand == Samurai.TOT or b.todgeweiht
	if tot and not ende_: ende_ = true; leere(); farben(Spiel.FARBEN[sp.schauplatz]); Stimmen.gewonnen["neu_" + k] = int(Stimmen.gewonnen.get("neu_" + k, 0)) + int(sp.lauf.zaehlt()); if WER.keys().filter(func(x: String) -> bool: return int(Stimmen.gewonnen.get("neu_" + x, 0)) > 0).size() >= 6: sp.tat("fassungen")
	if b.zustand == Samurai.FINAL: leere()
	for i in range(striche.size() - 1, -1, -1):
		var x := striche[i]; x["t"] += dt; var m: MeshInstance3D = x["m"]; m.global_position += (x["v"] as Vector3) * dt; m.visible = float(x["t"]) < float(x["d"]) * (1. if randf() > .15 else .0) or x["v"] != Vector3.ZERO; if x["t"] > x["d"]: m.queue_free(); striche.remove_at(i)
	if k == "reiher" and not tot: _boeen(dt)
	if k == "glocke" and fmod(sp.zeit, .12) < dt: var w := randf() * TAU; _perle(Vector3(cos(w), 0, sin(w)) * randf_range(1., 9.) + Vector3(0, .2, 0))
	if ross != null: _ross_folgt(dt, tot)
	_doppel_lauf(dt, tot)
# Boeen schieben den Ninja, Striche zeigen die Richtung schon vorher
func _boeen(dt: float) -> void:
	windT -= dt; if windT <= 0.:
		if wind == Vector3.ZERO and b.zustand != Samurai.EIGEN: wind = Vector3.RIGHT.rotated(Vector3.UP, randf() * TAU) * 2.7; windT = 1.9; sp.klang.spiel("wirbel", sp.ninja.global_position, -3., .5)
		else: wind = Vector3.ZERO; windT = randf_range(4.5, 7.)
	if wind == Vector3.ZERO: return
	if windT < 1.5: _schiebe(wind * dt)
	if fmod(windT, .045) < dt: _strich(sp.ninja.global_position + Vector3(randf_range(-7., 7.), randf_range(.3, 2.2), randf_range(-5., 5.)) - wind, wind.normalized() * 17., 1.9, .4)
func _ross_folgt(dt: float, tot: bool) -> void:
	var w := b as Waechter; if gef.any(func(x: Dictionary) -> bool: return x["art"] == "ross"): return
	var auf := w.abschnitt == 0 and not tot and w.zustand not in [Samurai.PRALL, Samurai.OFFEN, Samurai.FINAL]; sattel = move_toward(sattel, .95 if auf else 0., dt * 3.); b.sattel = sattel
	if auf:
		ross.visible = true; var z := b.global_position; z.y = 0.; ross.global_position = ross.global_position.lerp(z, 1. if ross.global_position.distance_to(z) < .5 or b.direkt else 1. - exp(-dt * 9.)); ross.yaw = lerp_angle(ross.yaw, b.yaw, 1. - exp(-dt * (14. if b.zustand == Samurai.SCHLAG else 7.))); if b.zustand not in [Samurai.AUS]: ross.steigtZiel = 0.
	elif ross.visible:
		ross.steigtZiel = 0.; var r := ross.global_position - b.global_position; r.y = 0.; if r.length() < .1: r = Ninja.richt(b.yaw).cross(Vector3.UP)
		if w.abschnitt > 0 or tot:
			ross.global_position += r.normalized() * 11. * dt; ross.yaw = lerp_angle(ross.yaw, Ninja.winkel(r), 1. - exp(-dt * 8.)); if ross.global_position.length() > 17.: ross.visible = false
		elif r.length() < 3.: ross.global_position = sp.halte(ross.global_position + r.normalized() * 6. * dt, .9) * Vector3(1, 0, 1)
	if w.abschnitt > 0 and w.zustand == Samurai.EIGEN and w.szene == "torschnitt": b.fern = 4.4; b.tempo_ = 4.4; b.wende = 1.
func _doppel_lauf(dt: float, tot: bool) -> void:
	for i in range(zug.size() - 1, -1, -1):
		var x := zug[i]; x["t"] += dt; if float(x["t"]) < 0.: continue
		dO[x["i"]] = (x["von"] as Vector3) + (x["d"] as Vector3) * float(x["L"]) * clampf(float(x["t"]) / .16, 0., 1.); if float(x["t"]) > .5: zug.remove_at(i)
	for i in doppel.size():
		var d := doppel[i]; dT[i] -= dt; var frei := zug.any(func(x: Dictionary) -> bool: return x["i"] == i); var da := 0.
		if k == "weiss":
			da = 1. if not tot and b.zustand != Samurai.FINAL else 0.; if not frei and dT[i] <= 0.: var z := b.global_position * Vector3(-1, 0, -1); dO[i] = dO[i].lerp(z, 1. - exp(-dt * 5.)); dY[i] = lerp_angle(dY[i], b.yaw + PI, 1. - exp(-dt * 8.))
		else: da = 1. if not tot and dT[i] > 0. else 0.
		var a := move_toward(float(d.get_meta("da", 0.)), da, dt * 5.); d.set_meta("da", a); d.visible = a > .01; if not d.visible: continue
		d.setze("da", a); d.setze("tarn", .35 if k == "weiss" else .2); d.global_position = dO[i] + Vector3(0, b.luft, 0); d.rotation.y = dY[i]; if d.has_meta("pose") and k == "schatten": d.stelle(d.get_meta("pose"))
		elif b.p.size() > 0: d.stelle(b.p)
	# The Shade: jeder letzte Hieb einer Folge wiederholt sich an seinem Ort
	if k == "schatten" and not tot and b.zustand == Samurai.SCHLAG and b.getan and hiebN != b.angriffe and b.schlagart in ["quer", "hoch", "stich"] and b.kettenI + 1 >= b.kette.size() and not zug.size() > 0:
		hiebN = b.angriffe; var j := int(dT[0] > 0.); dO[j] = b.global_position * Vector3(1, 0, 1); dY[j] = b.yaw; dT[j] = 1.25; doppel[j].set_meta("pose", b.p.duplicate()); var x := kreis(dO[j] + Ninja.richt(b.yaw) * .7, .95, 2., "nach"); x["yaw"] = b.yaw
# Haltung im Sattel: Beine gespreizt, Fuesse in den Buegeln
func fein(q: PackedFloat32Array) -> PackedFloat32Array:
	if k != "tor" or sattel < .05: return q
	var u := sattel / .95; var P := Posen; for s in 2: var f := P.FRX if s == 0 else P.FLX; var sg := 1. if s == 0 else -1.; q[f] = lerpf(q[f], .33 * sg, u); q[f + 1] = lerpf(q[f + 1], .36, u); q[f + 2] = lerpf(q[f + 2], .1, u); q[f + 3] = lerpf(q[f + 3], -14. * sg, u); q[f + 4] = lerpf(q[f + 4], 8., u)
	q[P.HY] = lerpf(q[P.HY], 0., u); q[P.HX] = lerpf(q[P.HX], 0., u); q[P.HZ] = lerpf(q[P.HZ], 0., u); q[P.HN] *= 1. - .6 * u; q[P.DR] *= 1. - u; return q

# ---- Wann trifft es?
func rest() -> float:
	var N_ := sp.ninja.global_position; N_.y = 0.; var w := 9.
	for x in gef:
		match x["art"]:
			"kreis": if x["was"] != "fang" and N_.distance_to(x["o"]) < float(x["g"]) + .3 or x["was"] == "fang" and N_.distance_to(x["o"]) < 1.5: w = minf(w, float(x["d"]) - float(x["t"]))
			"linie": if _quer(x, N_) < 1.: w = minf(w, float(x["d"]) - float(x["t"]))
			"wirbel": w = minf(w, maxf(0., N_.distance_to(x["o"]) - 1.3) / 2.9)
	if b.zustand in [Samurai.AUS, Samurai.SCHLAG] and macht(b.schlagart):
		if b.schlagart == "ritt" and not b.getan: var ab := maxf(0., N_.distance_to(b.global_position * Vector3(1, 0, 1)) - 1.7) / 17.; w = minf(w, b.ausT - b.t + ab if b.zustand == Samurai.AUS else ab)
		return minf(w, sp.ring_rest())
	return minf(w, b.rest())
func reicht(o: Vector3) -> bool: return not gef.is_empty() or macht(b.schlagart) or b.reicht(o)
func gold() -> bool: return b.gefaehrlich() or not gef.is_empty() and not (b.zustand in [Samurai.AUS, Samurai.SCHLAG] and b.rest() < .4)
