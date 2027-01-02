class_name Brand extends Node3D
# Das Feuer der Burning Library frisst sich von Feld zu Feld. Erst verkohlt die Stelle und glimmt am Rand, dann brennt sie. Wer hindurchspringt oder hineinschlaegt, loescht sie.
const ZELLE := 1.5; const WARNT := 1.3; const BRENNT := 5.2; const RAEUME := ["regale", "lesesaal", "zettelkasten", "archiv"]
static var _q: QuadMesh; static var _b: PlaneMesh
var sp: Spiel; var felder := {}; var asche := {}; var zier: Array[Dictionary] = []; var naechst := 5.; var wund := 0.; var wund2 := 0.; var traf := -9.; var geloescht := 0; var ruhe := 0.
func _init(s: Spiel) -> void: sp = s
static func drin(s: Spiel) -> bool: return s.schauplatz in RAEUME or s.lauf != null and s.lauf.fremdweg == 3
func leere() -> void:
	for k: Vector2i in felder: _weg(felder[k])
	for x in zier: (x["m"] as Node).queue_free()
	felder.clear(); asche.clear(); zier.clear(); naechst = 4.5; wund = 0.; ruhe = 0.
func flamme(o: Vector3, gr: float) -> MeshInstance3D:
	if _q == null: _q = QuadMesh.new(); _q.material = Bilder.stoff("flamme", 9)
	var m := MeshInstance3D.new(); m.mesh = _q; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.extra_cull_margin = 3.; add_child(m); m.global_position = o; m.set_instance_shader_parameter("saat", randf() * 9.); m.set_instance_shader_parameter("gr", gr); m.set_instance_shader_parameter("da", 1.); return m
# Zierfeuer: in den Koerben und hinten in den Regalen, tut niemandem weh
func raum() -> void:
	leere(); if not drin(sp): return
	var r := RandomNumberGenerator.new(); r.seed = hash(sp.schauplatz)
	for i in sp.lichtP.size():
		var l := sp.lichtP[i]; if l.w > .99: for j in 3: zier.append({"m": flamme(Vector3(l.x + (j - 1) * .17, .5, l.z + .04 * j), [.62, .95, .7][j]), "licht": i})
	for i in 15: var w := PI * (.04 + .92 * i / 14.) + r.randf_range(-.06, .06); var R := r.randf_range(10.7, 11.6); zier.append({"m": flamme(Vector3(cos(w) * R, [.0, .0, .62, 1.3][i % 4], -sin(w) * R), r.randf_range(.8, 1.5) if i % 4 < 2 else r.randf_range(.45, .75)), "licht": -1})
func aus(i: int) -> void:      # eine Lampe ist zerschlagen
	for x in zier.duplicate(): if int(x["licht"]) == i: (x["m"] as Node).queue_free(); zier.erase(x)
func _feld(o: Vector3) -> Vector2i: return Vector2i(roundi(o.x / ZELLE), roundi(o.z / ZELLE))
func _ort(k: Vector2i) -> Vector3: return Vector3(k.x * ZELLE, 0, k.y * ZELLE)
func hoechstens() -> int: return 4 if sp.lauf.fremdweg == 3 else 7 + mini(4, sp.welle) + (4 if sp.schauplatz == "archiv" else 0)
func frei(k: Vector2i) -> bool: var o := _ort(k); return not felder.has(k) and not asche.has(k) and o.length() < Spiel.RAND - .5 and sp.halte(o, .2).distance_to(o) < .05
# Legt an o Feuer. vor = wie weit es schon geglommen hat
func lege(o: Vector3, vor := 0.) -> void:
	var k := _feld(o); if not frei(k) or felder.size() >= hoechstens() + 5: return
	if _b == null: _b = PlaneMesh.new(); _b.size = Vector2.ONE * 2.1; _b.material = Bilder.stoff("glut", 0)
	var b := MeshInstance3D.new(); b.mesh = _b; b.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(b); b.global_position = _ort(k) + Vector3(0, .075 + .002 * (absi(k.x + k.y) % 5), 0); b.set_instance_shader_parameter("saat", randf()); felder[k] = {"o": _ort(k), "t": vor, "b": b, "f": [] as Array[MeshInstance3D], "aus": -1.}; sp.klang.spiel("laut_papier", _ort(k), -16., .7)
func _weg(x: Dictionary) -> void:
	(x["b"] as Node).queue_free(); for m: MeshInstance3D in x["f"]: m.queue_free()
func brennt(o: Vector3, r := .78) -> bool:
	for k: Vector2i in felder: var x: Dictionary = felder[k]; if float(x["t"]) > WARNT and float(x["aus"]) < 0. and Vector2(o.x - (x["o"] as Vector3).x, o.z - (x["o"] as Vector3).z).length() < r: return true
	return false
func loesche(o: Vector3, r: float) -> void:
	for k: Vector2i in felder:
		var x: Dictionary = felder[k]; if float(x["aus"]) >= 0. or Vector2(o.x - (x["o"] as Vector3).x, o.z - (x["o"] as Vector3).z).length() > r: continue
		x["aus"] = 0.; geloescht += 1; sp.klang.spiel("zisch", x["o"], -9., 1.); sp.blut.stoss((x["o"] as Vector3) + Vector3(0, .4, 0), Vector3.UP, 1.1, false, .3)
func takt(dt: float) -> void:
	if not drin(sp): return
	var n := sp.ninja; var kampf := sp.lauf.phase == Lauf.KAMPF and not sp.vorbei and sp.lauf.modus != "ring"
	if n.zustand == Ninja.SPRUNG: loesche(n.global_position, 1.)
	elif n.zustand == Ninja.HIEB and not felder.is_empty(): loesche(n.global_position + Ninja.richt(n.yaw) * 1.1, 1.05)
	if kampf and not sp.gegner.is_empty() and sp.fahrtK.is_empty():
		naechst -= dt; if naechst <= 0.: _breite()
	elif not kampf: for k: Vector2i in felder: if float(felder[k]["aus"]) < 0.: felder[k]["aus"] = 0.
	for k: Vector2i in asche.keys(): asche[k] -= dt; if float(asche[k]) <= 0.: asche.erase(k)
	var heiss := false
	for k: Vector2i in felder.keys():
		var x: Dictionary = felder[k]; var F: Array[MeshInstance3D] = x["f"]; var b: MeshInstance3D = x["b"]; x["t"] += dt; var t: float = x["t"]
		if float(x["aus"]) >= 0.:
			x["aus"] += dt; var u := clampf(float(x["aus"]) / 1.6, 0., 1.); b.set_instance_shader_parameter("glimmt", 1. - minf(1., u * 2.5)); b.transparency = smoothstep(.6, 1., u); for m in F: m.set_instance_shader_parameter("da", maxf(0., 1. - float(x["aus"]) * 5.))
			if u >= 1.: _weg(x); felder.erase(k); asche[k] = 7.
			continue
		b.set_instance_shader_parameter("t", clampf(t / WARNT, .15, 1.))
		if t > WARNT and F.is_empty():
			for i in 4: var w := TAU * i / 3.; F.append(flamme((x["o"] as Vector3) + (Vector3(cos(w), 0, sin(w)) * .42 if i < 3 else Vector3.ZERO), [.75, .62, .7, 1.1][i]))
			sp.klang.spiel("zuend", x["o"], -11., 1.)
		for m in F: m.set_instance_shader_parameter("da", clampf((t - WARNT) * 5., 0., 1.))
		if t > WARNT + BRENNT: x["aus"] = 0.
		elif t > WARNT: for g in sp.platz.nahe(x["o"], .7): if not g.feuerfest and not g.boss: sp.wucht.zuende(g)
	if kampf and n.zustand != Ninja.SPRUNG and n.zustand != Ninja.FINAL and n.unverwundbar <= 0. and sp.hat("g_asche") == 0 and brennt(n.global_position): heiss = true
	wund = wund + dt if heiss else maxf(0., wund - dt * 2.)
	if sp.koop.an and kampf:
		var b := sp.koop.b; var h2 := b.zustand not in [Ninja.SPRUNG, Ninja.FINAL, Ninja.TOT] and b.unverwundbar <= 0. and sp.hat("g_asche") == 0 and brennt(b.global_position); wund2 = wund2 + dt if h2 else maxf(0., wund2 - dt * 2.)
		if wund2 > .38: wund2 = 0.; traf = sp.uhr; if b.treffer(b.global_position - Ninja.richt(b.yaw) * .2, 1): loesche(b.global_position, 1.3)
	if wund > .38: wund = 0.; traf = sp.uhr; var o := n.global_position - Ninja.richt(n.yaw) * .2; if n.treffer(o, 1): loesche(n.global_position, 1.3); sp.anzeige.gelernt("feuer")
# Ein Feld weiter. Ohne Nachbarn faengt es an den Regalen neu an
func _breite() -> void:
	naechst = maxf(1.5, 3.1 - .12 * sp.lauf.st()) * randf_range(.8, 1.2); if felder.size() >= hoechstens(): return
	var K: Array[Vector2i] = []
	for k: Vector2i in felder:
		if float(felder[k]["aus"]) >= 0. or float(felder[k]["t"]) < WARNT: continue
		for d: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]: if frei(k + d): K.append(k + d)
	if K.is_empty() or randf() < .22:
		for i in 12: var w := randf() * TAU; var k := _feld(Vector3(cos(w), 0, sin(w)) * randf_range(4.5, 8.5)); if frei(k): lege(_ort(k)); return
	else: lege(_ort(K.pick_random()))
