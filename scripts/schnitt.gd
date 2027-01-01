class_name Schnitt extends Node3D
# Zerteilt eine Figur in ihrer Haltung entlang einer Ebene. Rechnet im Hintergrund, die Stuecke werden Starrkoerper.
var laufend: Array[Dictionary] = []; var stuecke: Array[RigidBody3D] = []; var fleisch: ShaderMaterial; var spiel: Node
const MAXST := 60

func _ready() -> void: fleisch = Koerper.material().duplicate(); fleisch.set_shader_parameter("fleisch", 1.)

# ebene im Raum der Figur; wart = Sekunden, bis die Stuecke auseinandergehen; mehr = weitere Ebenen, die dieselbe Figur noch einmal teilen
func teile(k: Koerper, ebene: Plane, stoss: Vector3, wart: float, blutig: float, mehr: Array[Plane] = []) -> void:
	var a := {"k": k, "e": ebene, "stoss": stoss, "wart": wart, "t": 0., "blut": blutig, "erg": [], "D": k.D.duplicate(), "saat": randf() * 9.}; var alle: Array[Plane] = [ebene]; alle.append_array(mehr)
	laufend.append(a); if stueckweise: _einzeln(a, k.daten, alle); return
	a["id"] = WorkerThreadPool.add_task(func() -> void: a["erg"] = await rechne(k.daten, a["D"], alle))
# Der Browser hat nur einen Faden: dort rechnet jedes Bild ein Stueck, statt fuer ein ganzes Zerteilen stehenzubleiben
static var stueckweise := OS.has_feature("web"); static var _frist := 0; static var _bild := -1; const HAPPEN := 6500
func _einzeln(a: Dictionary, daten: Dictionary, alle: Array[Plane]) -> void:
	a["id"] = -1; var e: Array = await rechne(daten, a["D"], alle, true); for z: Dictionary in e: await _pause(); z["netz"] = _netz(z)
	a["erg"] = e; a["fertig"] = true
static func _pause() -> void:
	while true:
		var b := Engine.get_process_frames(); if b != _bild: _bild = b; _frist = Time.get_ticks_usec() + HAPPEN
		if Time.get_ticks_usec() < _frist: return
		await (Engine.get_main_loop() as SceneTree).process_frame

static func rechne(d: Dictionary, D: Array[Transform3D], ebenen: Array[Plane], happen := false) -> Array:
	var pos: PackedVector3Array = d["pos"]; var nrm: PackedVector3Array = d["nrm"]; var bone: PackedInt32Array = d["bone"]; var gew: PackedFloat32Array = d["gew"]; var gruppen: PackedInt32Array = d["gruppen"]
	var ge: Dictionary = d["kopf"]["gelenke"]; var kn: Array = d["kopf"]["knochen"]; var M: Array[Transform3D] = []; var n := pos.size()
	for i in D.size(): var g: Array = ge[kn[i]]; M.append(D[i] * Transform3D(Basis(), -Vector3(g[0], g[1], g[2])))
	var P := PackedVector3Array(); P.resize(n); var Q := PackedVector3Array(); Q.resize(n)
	for i in n:
		if happen and i & 127 == 0: await _pause()
		var j := i * 4; var g := gew[j]; var m := M[bone[j]]; var p := m * pos[i]; var q := m.basis * nrm[i]
		if g < .995:
			p *= g; q *= g
			for x in range(1, 4):
				g = gew[j + x]
				if g > .003: m = M[bone[j + x]]; p += m * pos[i] * g; q += m.basis * nrm[i] * g
		P[i] = p; Q[i] = q.normalized()
	var L: Array[Dictionary] = [{"p": P, "q": Q, "c": d["col"], "r": pos, "t": d["teil"], "i": d["idx"], "kp": PackedVector3Array(), "kq": PackedVector3Array(), "kc": PackedColorArray(), "kg": PackedInt32Array(), "wn": Vector3.ZERO, "ab": Vector3.UP, "ko": Vector3.ZERO, "kn": 0, "art": 0, "seite": 0}]
	for e in ebenen:
		var neu: Array[Dictionary] = []
		for z in L: neu.append_array(await _zerlege(z, e, D, gruppen, happen))
		L = neu
	var erg := []; var tief := 9.; var unten := -1
	for z in L:
		if happen: await _pause()
		var p: PackedVector3Array = z["p"]; var m := Vector3.ZERO; var lo := p[0]; var hi := p[0]
		for x in p: lo = lo.min(x); hi = hi.max(x)
		m = (lo + hi) * .5
		for i in p.size(): p[i] -= m
		var kp: PackedVector3Array = z["kp"]
		for i in kp.size(): kp[i] -= m
		var h := PackedVector3Array(); var w := maxi(1, p.size() / 36)
		for i in range(0, p.size(), w): h.append(p[i] * .93)
		if z["art"] < 2 and lo.y < tief: tief = lo.y; unten = erg.size()
		erg.append({"m": m, "p": p, "q": z["q"], "c": z["c"], "r": z["r"], "i": z["i"], "kp": kp, "kq": z["kq"], "kc": z["kc"], "h": _huelle(h), "wn": z["wn"], "ab": z["ab"], "art": z["art"], "gross": hi - lo, "wunde": (z["ko"] / z["kn"] - m) if z["kn"] > 0 else Vector3.ZERO, "offen": z["kn"] > 0, "unten": false})
	if ebenen.size() > 1 and unten >= 0: erg[unten]["unten"] = true
	return erg

# Teilt ein Stueck. Ergebnis: jenseits, diesseits und Glieder, die von ihrer Wurzel getrennt sind
static func _zerlege(z0: Dictionary, e: Plane, D: Array[Transform3D], gruppen: PackedInt32Array, happen := false) -> Array[Dictionary]:
	var P: PackedVector3Array = z0["p"]; var Q: PackedVector3Array = z0["q"]; var col: PackedColorArray = z0["c"]; var pos: PackedVector3Array = z0["r"]; var teil: PackedFloat32Array = z0["t"]; var idx: PackedInt32Array = z0["i"]; var n := P.size(); var S := PackedFloat32Array(); S.resize(n)
	for i in n: S[i] = e.distance_to(P[i])
	if happen: await _pause()
	# Auf welcher Seite haengt ein Glied? Was jenseits liegt, faellt als eigenes Stueck
	var seite := [0, 0, 0, 0, 0, 0]
	for x: Array in [[2, Koerper.ARMR], [3, Koerper.ARML], [4, Koerper.BEINR], [5, Koerper.BEINL]]: seite[x[0]] = 1 if e.distance_to(D[x[1]].origin) > 0 else 0
	var K: Array[Dictionary] = []
	for i in 6: var rm := PackedInt32Array(); rm.resize(n); rm.fill(-1); K.append({"rm": rm, "p": PackedVector3Array(), "q": PackedVector3Array(), "c": PackedColorArray(), "r": PackedVector3Array(), "t": PackedFloat32Array(), "i": PackedInt32Array(), "kp": PackedVector3Array(), "kq": PackedVector3Array(), "kc": PackedColorArray(), "kg": PackedInt32Array(), "ko": Vector3.ZERO, "kn": 0})
	var kappen := {}
	for t in range(0, idx.size(), 3):
		if happen and t % 192 == 0: await _pause()
		var I := [idx[t], idx[t + 1], idx[t + 2]]; var a := S[I[0]] > 0; var b := S[I[1]] > 0; var c := S[I[2]] > 0; var tl := int(teil[I[0]]); var g := gruppen[tl]
		if a == b and b == c:
			var s := 1 if a else 0; var z: Dictionary = K[s if g < 2 or s == seite[g] else g]; var rm: PackedInt32Array = z["rm"]; var ix: PackedInt32Array = z["i"]
			for v: int in I:
				if rm[v] < 0: rm[v] = z["p"].size(); z["p"].append(P[v]); z["q"].append(Q[v]); z["c"].append(col[v]); z["r"].append(pos[v]); z["t"].append(teil[v])
				ix.append(rm[v])
		else:
			var o := 0 if b == c else (1 if a == c else 2); var v0: int = I[o]; var v1: int = I[(o + 1) % 3]; var v2: int = I[(o + 2) % 3]; var u1 := S[v0] / (S[v0] - S[v1]); var u2 := S[v0] / (S[v0] - S[v2]); var x1 := P[v0].lerp(P[v1], u1); var x2 := P[v0].lerp(P[v2], u2)
			var s0 := 1 if S[v0] > 0 else 0
			for w in 2:
				var s := s0 if w == 0 else 1 - s0; var kz := s if g < 2 or s == seite[g] else g; var z: Dictionary = K[kz]; var f: int = z["p"].size(); var vs := [v0] if w == 0 else [v1, v2]
				for v: int in vs: z["p"].append(P[v]); z["q"].append(Q[v]); z["c"].append(col[v]); z["r"].append(pos[v]); z["t"].append(teil[v])
				z["p"].append(x1); z["p"].append(x2); z["q"].append(Q[v0].lerp(Q[v1], u1)); z["q"].append(Q[v0].lerp(Q[v2], u2)); z["c"].append(col[v0]); z["c"].append(col[v0]); z["r"].append(pos[v0].lerp(pos[v1], u1)); z["r"].append(pos[v0].lerp(pos[v2], u2)); z["t"].append(tl); z["t"].append(tl)
				z["i"].append_array(PackedInt32Array([f, f + 1, f + 2] if w == 0 else [f, f + 1, f + 3, f, f + 3, f + 2]))
				var ks := Vector2i(tl, kz)
				if not kappen.has(ks): kappen[ks] = [PackedVector3Array(), s]
				kappen[ks][0].append(x1); kappen[ks][0].append(x2)
	# Schnittflaechen frueherer Schnitte mitteilen
	var kp: PackedVector3Array = z0["kp"]; var kq: PackedVector3Array = z0["kq"]; var kc: PackedColorArray = z0["kc"]; var kg: PackedInt32Array = z0["kg"]
	for t in range(0, kp.size(), 3):
		var a := e.distance_to(kp[t]) > 0; var b := e.distance_to(kp[t + 1]) > 0; var c := e.distance_to(kp[t + 2]) > 0; var g := kg[t / 3]
		if a == b and b == c:
			var s := 1 if a else 0; var z: Dictionary = K[s if g < 2 or s == seite[g] else g]; z["kg"].append(g)
			for v in 3: z["kp"].append(kp[t + v]); z["kq"].append(kq[t + v]); z["kc"].append(kc[t + v])
		else:
			var o := 0 if b == c else (1 if a == c else 2); var v0 := t + o; var v1 := t + (o + 1) % 3; var v2 := t + (o + 2) % 3; var d0 := e.distance_to(kp[v0]); var u1 := d0 / (d0 - e.distance_to(kp[v1])); var u2 := d0 / (d0 - e.distance_to(kp[v2])); var x1 := kp[v0].lerp(kp[v1], u1); var x2 := kp[v0].lerp(kp[v2], u2); var c1 := kc[v0].lerp(kc[v1], u1); var c2 := kc[v0].lerp(kc[v2], u2)
			for w in 2:
				var s := (1 if d0 > 0 else 0) if w == 0 else (0 if d0 > 0 else 1); var z: Dictionary = K[s if g < 2 or s == seite[g] else g]
				for x: Array in ([[kp[v0], kc[v0]], [x1, c1], [x2, c2]] if w == 0 else [[x1, c1], [kp[v1], kc[v1]], [kp[v2], kc[v2]], [x1, c1], [kp[v2], kc[v2]], [x2, c2]]): z["kp"].append(x[0]); z["kq"].append(kq[v0]); z["kc"].append(x[1])
				z["kg"].append(g); if w == 1: z["kg"].append(g)
	for ks: Vector2i in kappen:
		var L: PackedVector3Array = kappen[ks][0]; var m := Vector3.ZERO; var nk := e.normal * (-1. if kappen[ks][1] == 1 else 1.)
		for x in L: m += x
		m /= L.size(); var z := K[ks.y]; var g := gruppen[ks.x]; var glied := 1. if g >= 1 else .75; z["ko"] += m * L.size(); z["kn"] += L.size()
		for x in range(0, L.size(), 2): z["kp"].append(m); z["kp"].append(L[x]); z["kp"].append(L[x + 1]); z["kc"].append(Color(0, glied, .5)); z["kc"].append(Color(1, glied, .5)); z["kc"].append(Color(1, glied, .5)); z["kg"].append(g); for y in 3: z["kq"].append(nk)
	var erg: Array[Dictionary] = []
	for kz in 6:
		var z := K[kz]
		if z["p"].size() < 24: continue
		var s := kz if kz < 2 else 1 - int(seite[kz]); var nw := e.normal * (1. if s == 1 else -1.); z.erase("rm"); z["art"] = kz if kz > 1 else (z0["art"] if z0["art"] > 1 else kz)
		if z["kn"] > 0: z["wn"] = (z0["wn"] as Vector3) + nw; z["ab"] = -nw
		else: z["wn"] = z0["wn"] if (z0["wn"] as Vector3) != Vector3.ZERO else nw; z["ab"] = z0["ab"]; z["ko"] = z0["ko"]; z["kn"] = z0["kn"]
		erg.append(z)
	return erg

func _process(dt: float) -> void:
	for i in range(laufend.size() - 1, -1, -1):
		var a := laufend[i]; a["t"] += dt / maxf(Engine.time_scale, .001) if a["wart"] <= 0. else dt
		if a["t"] < a["wart"] or not _fertig(a): continue
		laufend.remove_at(i)
		if is_instance_valid(a["k"]): _setze(a)

func _fertig(a: Dictionary, warte := false) -> bool:
	if a["id"] < 0: return a.has("fertig")
	if not warte and not WorkerThreadPool.is_task_completed(a["id"]): return false
	WorkerThreadPool.wait_for_task_completion(a["id"]); return true
func _netz(z: Dictionary) -> ArrayMesh:
	var m := Modell.bau(z["p"], z["q"], z["c"], z["r"], z["i"]); m.surface_set_material(0, Koerper.material())
	if z["kp"].size() > 0: var ix := PackedInt32Array(range(z["kp"].size())); Modell.bau(z["kp"], z["kq"], z["kc"], z["kp"], ix, PackedInt32Array(), PackedFloat32Array(), m); m.surface_set_material(1, fleisch)
	return m
func _setze(a: Dictionary) -> void:
	var k: Koerper = a["k"]; var T := k.global_transform; var stoss: Vector3 = a["stoss"]
	for z: Dictionary in a["erg"]:
		var nw := (T.basis * (z["wn"] as Vector3)).normalized(); var viele: bool = a["erg"].any(func(x: Dictionary) -> bool: return x["unten"])
		var m: ArrayMesh = z["netz"] if z.has("netz") else _netz(z)
		var ober: bool = not z["unten"] if viele else (nw.y > 0 or absf(nw.y) < .3); var klein: bool = z["art"] > 1
		var v := stoss * (randf_range(.5, 1.) if ober else .22) + nw * randf_range(.7, 1.8) + Vector3.UP * (randf_range(1.2, 3.4) if ober else .2) + Blut.zufall() * .35; var dr := Vector3(randfn(0, 1), randfn(0, .6), randfn(0, 1)) * (3.6 if ober else 1.)
		if not ober: dr += Vector3.UP.cross(stoss.normalized()) * randf_range(1., 2.2)
		if klein: v = v * 1.25 + Blut.zufall() * 1.2; dr *= 2.
		var b := _koerper(m, z["h"], T * Transform3D(Basis(), z["m"]), v, dr, a["blut"], a["saat"])
		if not ober and not klein and z["gross"].y > .6: b.freeze = true; b.set_meta("steht", randf_range(.18, .5))      # der Unterleib steht noch einen Augenblick
		if z["offen"]:
			var ab: Vector3 = z["ab"]; spiel.blut.quelle(b, z["wunde"], (ab + Vector3.UP * .5 if not ober else ab).normalized(), randf_range(1.1, 2.3) * (.6 if klein else 1.), .35 if klein else (1.25 if not ober else .7)); b.set_meta("lache", (1.7 if not klein else .7) * randf_range(.8, 1.25))
	var sm := k.schwert.mesh; var bb := sm.get_aabb(); var h := PackedVector3Array(); for x: float in [-.02, .02]: for y: float in [bb.position.y, bb.end.y]: for q: float in [-.02, .02]: h.append(Vector3(x, y, q))
	_koerper(sm, h, k.schwert.global_transform.orthonormalized(), stoss * .5 + Vector3.UP * randf_range(1, 3.5) + Blut.zufall(), Blut.zufall() * 6., .25, 0.); k.zerlegt()

# Kollisionsform: die aeussersten Punkte in 26 Richtungen. Mit allen Punkten scheiterte Jolt sehr selten ("Hull building failed"), ein solches Stueck haette keine Form. Fast flache Stuecke bekommen einen Quader
static func _form(f: CollisionShape3D, h: PackedVector3Array) -> void:
	if h.is_empty() or h[-1].x < 90.: h = _huelle(h)
	if h[-1].x > 90.5: var q := BoxShape3D.new(); q.size = h[0]; f.shape = q; f.position = h[1]
	else: var c := ConvexPolygonShape3D.new(); c.points = h.slice(0, -1); f.shape = c
# Liefert Quader [Groesse, Mitte, Marke 91] oder Huellpunkte mit Marke 90
static func _huelle(h: PackedVector3Array) -> PackedVector3Array:
	var e := {}; var duenn := 9.
	for x: int in [-1, 0, 1]: for y: int in [-1, 0, 1]: for z: int in [-1, 0, 1]:
		var d := Vector3(x, y, z).normalized()
		if d == Vector3.ZERO: continue
		var hi := -INF; var lo := INF; var best := Vector3.ZERO
		for p in h:
			var w := p.dot(d); lo = minf(lo, w)
			if w > hi: hi = w; best = p
		e[best.snapped(Vector3.ONE * .004)] = true; duenn = minf(duenn, hi - lo)
	if duenn < .035 or e.size() < 6:
		var a := AABB(h[0] if h.size() > 0 else Vector3.ZERO, Vector3.ZERO)
		for p in h: a = a.expand(p)
		return PackedVector3Array([a.size.max(Vector3.ONE * .06), a.get_center(), Vector3(91, 0, 0)])
	var aus := PackedVector3Array(e.keys()); aus.append(Vector3(90, 0, 0)); return aus
func _koerper(m: Mesh, h: PackedVector3Array, T: Transform3D, v: Vector3, dr: Vector3, bl: float, saat: float) -> RigidBody3D:
	var b := RigidBody3D.new(); var mi := MeshInstance3D.new(); mi.mesh = m
	if m.get_surface_count() == 1 and m.surface_get_material(0) == null: mi.material_override = Koerper.material()
	var f := CollisionShape3D.new(); _form(f, h); b.add_child(mi); b.add_child(f); b.collision_layer = 2; b.collision_mask = 1; b.mass = 10.; b.angular_damp = 1.2; b.linear_damp = .25; b.continuous_cd = true
	var pm := PhysicsMaterial.new(); pm.friction = .9; pm.bounce = .08; b.physics_material_override = pm; add_child(b); b.global_transform = T; b.linear_velocity = v; b.angular_velocity = dr; b.set_meta("lv", v); b.set_meta("av", dr); mi.set_instance_shader_parameter("blut", bl); mi.set_instance_shader_parameter("saat", saat); mi.set_instance_shader_parameter("tot", 1.); b.set_meta("t", 0.); b.set_meta("netz", mi); stuecke.append(b)
	if stuecke.size() > MAXST: var alt: RigidBody3D = stuecke.pop_front(); alt.set_meta("weg", true); var tw := create_tween(); tw.tween_method(func(x: float) -> void: (alt.get_meta("netz") as MeshInstance3D).set_instance_shader_parameter("da", x), 1., 0., .8); tw.tween_callback(alt.queue_free)
	return b

func _physics_process(dt: float) -> void:
	for b in stuecke:
		if b.has_meta("steht"):
			var r: float = b.get_meta("steht") - dt; b.set_meta("steht", r)
			if r <= 0.: b.remove_meta("steht"); var lv := b.linear_velocity; var av := b.angular_velocity; b.freeze = false; b.linear_velocity = b.get_meta("lv", lv); b.angular_velocity = b.get_meta("av", av)
			continue
		if b.freeze: continue
		var t: float = b.get_meta("t") + dt; b.set_meta("t", t); var o := b.global_position; var v := b.linear_velocity
		if b.has_meta("lache"):
			if o.y < .42 and v.length() > .7 and randf() < dt * 45.: spiel.blut.fleck(o + Blut.zufall() * .08, Vector2(randf_range(.25, .6), randf_range(.1, .22)), -1, atan2(v.z, v.x), .15, .45)
			if (o.y < .45 and v.length() < .5) or t > 1.8: spiel.blut.lache(o, b.get_meta("lache")); b.remove_meta("lache"); spiel.klang.spiel("platsch", o, -8.)
		if t > 5. or (t > 1.5 and b.sleeping): b.freeze = true

func leere() -> void:
	for a in laufend: _fertig(a, true)
	laufend.clear()
	for b in stuecke: b.queue_free()
	stuecke.clear()
