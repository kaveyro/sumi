class_name Welt extends Node3D
# Alles, was im Raum steht und kaputtgehen kann. werkzeug/arena.py schreibt zu jedem Ding, welche Punkte der beiden Raumnetze ihm gehoeren.
# Geht es kaputt, werden genau diese Punkte im Netz verschoben (weg oder auf die Schnittflaeche) und Stuecke fallen als Starrkoerper. Das Netz bleibt eines, beim naechsten Betreten ist alles wieder ganz.
const HALT := {"bambus": 1, "stab": 1, "kiefer": 4, "holz": 1, "ton": 1, "papier": 1, "stein": 2, "schilf": 1, "schnur": 99}
const TOENE := {"bambus": "knack", "stab": "knack", "kiefer": "splitter", "holz": "splitter", "ton": "scherbe", "papier": "laut_papier", "stein": "brocken", "schilf": "hieb0", "schnur": "laut_papier"}
const KAPPE := {"holz": Color(.9, .35, .2, 1.), "stein": Color(.88, .2, .2, 1.), "ton": Color(.72, .2, .2, 1.)}; const WASSER := .45
var sp: Spiel; var dinge: Array = []; var zustand: Array[Dictionary] = []; var haufen: Array = []; var netze: Array[ArrayMesh] = []; var daten: Array[Dictionary] = []; var spuren: Array = []; var stuecke: Array[RigidBody3D] = []; var reihe: Array[Dictionary] = []; var arbeitet := false; var nr := 0; var umbauen := false; var zahl := 0
var maxst := 22 if OS.has_feature("web") else 46
func _init(s: Spiel) -> void: sp = s
func _ready() -> void:
	var mm := MultiMesh.new(); var q := QuadMesh.new(); q.size = Vector2.ONE; q.material = Bilder.stoff("span", 2); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_custom_data = true; mm.mesh = q; mm.instance_count = MAXSP; mm.visible_instance_count = 0
	spaene.multimesh = mm; spaene.custom_aabb = AABB(Vector3(-40, -5, -40), Vector3(80, 20, 80)); spaene.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(spaene)

func raum(netz: String, laub: String) -> void:
	heile(); var d := Modell.lade(netz); daten = [d, Modell.lade(laub)]; netze = [Modell.netz(netz, d), Modell.netz(laub, daten[1])]; dinge = d["kopf"].get("dinge", []); haufen = (d["kopf"].get("haufen", []) as Array).duplicate(); zustand.clear(); zahl = 0
	for x: Dictionary in dinge: zustand.append({"leben": (2 if x["art"] == "holz" and float(x["r"]) > .65 else int(HALT[x["art"]])), "weg": false, "o": Vector3(x["p"][0], x["p"][1], x["p"][2])})
# Alles wieder ganz, Stuecke fort
func heile() -> void:
	nr += 1; sp.wucht.neu(); reihe.clear(); arbeitet = false; for b in stuecke: if is_instance_valid(b): b.queue_free()
	stuecke.clear(); teilchen.clear(); spaene.multimesh.visible_instance_count = 0
	for x: Array in spuren: (x[0] as ArrayMesh).surface_update_vertex_region(0, int(x[2]) * 12, (x[1]["pos"] as PackedVector3Array).slice(x[2], x[3]).to_byte_array())
	spuren.clear()

# ---- Treffer. wucht: 1 Hieb, 2 letzter Hieb oder Siegel, 3 grosse Gegner. Liefert, wie viel getroffen wurde
func faecher(o: Vector3, yaw: float, w0: float, w1: float, radius: float, wucht := 1, sinn := 0.) -> int:
	var n := 0; if sp.lauf.auftrag != null: sp.lauf.auftrag.faecher(o, yaw, w0, w1, radius)
	for i in _nah(o, radius):
		var d: Vector3 = zustand[i]["o"] - o; d.y = 0.; var l := d.length(); var w := rad_to_deg(angle_difference(yaw, Ninja.winkel(d))); var b := rad_to_deg(atan2(float(dinge[i]["r"]), maxf(l, .1)))
		if l > .5 and w1 - w0 < 340. and (w < w0 - b or w > w1 + b): continue
		var r := d.normalized() if l > .05 else Ninja.richt(yaw); r = (r + Basis(Vector3.UP, Ninja.winkel(r)) * Vector3(-sinn, 0, 0) * .6).normalized(); n += 1 if treffe(i, r, wucht) else 0
	return n
func rund(o: Vector3, radius: float, wucht := 1) -> int: return faecher(o, 0., -180., 180., radius, wucht)
func bahn(a: Vector3, b: Vector3, breit: float, wucht := 1) -> void:
	var m := (a + b) * .5; var r := b - a; r.y = 0.; if sp.lauf.auftrag != null: sp.lauf.auftrag.bahn(a, b, breit)
	for i in _nah(m, r.length() * .5 + breit): if Spiel.streift(a, b, zustand[i]["o"], breit + float(dinge[i]["r"])): treffe(i, r.normalized(), wucht)
func _nah(o: Vector3, radius: float) -> Array[int]:
	var L: Array[int] = []
	for i in zustand.size():
		var z := zustand[i]; if z["weg"] or dinge[i]["art"] == "schnur": continue
		var p: Vector3 = z["o"]; if Vector2(p.x - o.x, p.z - o.z).length() < radius + float(dinge[i]["r"]): L.append(i)
	return L
func treffe(i: int, r: Vector3, wucht := 1) -> bool:
	var z := zustand[i]; if z["weg"]: return false
	var x: Dictionary = dinge[i]; var art: String = x["art"]; var o: Vector3 = z["o"] + Vector3(0, minf(float(x["h"]) * .5, 1.), 0); z["leben"] -= wucht; zahl += 1
	if int(z["leben"]) > 0:
		sp.klang.spiel("knack" if art == "kiefer" else TOENE[art], o, -9., 1.35); if art == "stein": sp.funke(o - r * .25, .8)
		_streue(o - r * .2, r * -.6, 5, 2 if art == "stein" else 1); sp.ruettel = minf(sp.ruettel + .08, .6); return true
	brich(i, r); return true
func brich(i: int, r: Vector3) -> void:
	var z := zustand[i]; if z["weg"]: return
	z["weg"] = true; if i == sp.lauf.geheim: sp.lauf.gefunden(z["o"])
	var x: Dictionary = dinge[i]; var art: String = x["art"]; var p: Vector3 = z["o"]; var h := float(x["h"]); var o := p + Vector3(0, minf(h * .5, 1.), 0)
	if art != "schnur": sp.klang.spiel(TOENE[art], o, {"schilf": -14., "bambus": -5., "papier": 0.}.get(art, -4.), {"schilf": 1.5, "kiefer": .7}.get(art, 1.))
	if art == "kiefer": sp.klang.spiel("wumm", o, -3., .8)
	match art:
		"bambus": _streue(p + Vector3(0, 1.9, 0), r * .5, 5, 0, .7); _streue(p + Vector3(0, .5, 0), r, 3, 1)
		"kiefer": _streue(p + Vector3(0, 2.6, 0), r * .6, 24, 0, 1.3); _streue(p + Vector3(0, .8, 0), r, 12, 1)
		"schilf": _streue(p + Vector3(0, .5, 0), r * .7, 12, 0, float(x["r"]) * .7)
		"stein": _streue(o, r, 20, 2, .3)
		"schnur": pass
		"papier": _streue(o, r, 9, 3, .3)
		_: _streue(o, r, 16, 1 if art != "ton" else 2, .25)
	sp.ruettel = minf(sp.ruettel + {"kiefer": .5, "stein": .2, "holz": .14}.get(art, .05), .75)
	for k: Array in x["k"]: if not (art == "kiefer"): _frei(k)
	if art == "kiefer": for k: Array in x["k"]: for q: Array in sp.kreise: if q == k: sp.kreise[sp.kreise.find(q)] = [k[0], k[1], .42]; umbauen = true; sp.zettel_ab(Vector3(k[0], 0, k[1]), float(k[2])); break
	for k: Array in haufen.duplicate():
		if Vector2(p.x - float(k[0]), p.z - float(k[1])).length() > float(k[2]) + .35: continue
		var noch := false; for j in zustand.size(): if not zustand[j]["weg"] and not dinge[j]["art"] in ["schilf", "schnur"] and Vector2(zustand[j]["o"].x - float(k[0]), zustand[j]["o"].z - float(k[1])).length() < float(k[2]) + .35: noch = true; break
		if not noch: _frei(k); haufen.erase(k)
	sp.wucht.bricht(x, p, r); for l: float in x["licht"]: sp.loesche(int(l))
	for m: float in x["mit"]: brich(int(m), r)
	reihe.append({"i": i, "r": r}); if not arbeitet: _arbeite()
func _frei(k: Array) -> void: if k in sp.kreise: sp.kreise.erase(k); umbauen = true; sp.zettel_ab(Vector3(k[0], 0, k[1]), float(k[2]))
# Der Hof bricht ab: was jenseits steht, faellt mit ihm
func jenseits(f: Callable) -> void:
	for z in zustand: if f.call(z["o"]): z["weg"] = true
	for b in stuecke: if is_instance_valid(b) and f.call(b.position): b.freeze = false; b.sleeping = false; b.linear_velocity = Vector3(1.5, .5, 0)

# ---- Zerteilen, hoechstens ein paar Millisekunden je Bild
func _arbeite() -> void:
	arbeitet = true; var meins := nr
	while not reihe.is_empty():
		await Schnitt._pause(); if nr != meins: return
		var x: Dictionary = reihe.pop_front(); var d: Dictionary = dinge[x["i"]]; var art: String = d["art"]
		match art:
			"bambus", "stab", "kiefer": await _faelle(d, x["r"], meins)
			"schilf": _stutze(d)
			"schnur": await _faden(d, x["r"], meins)
			_: await _zerbrich(d, x["r"], meins)
		if nr != meins: return
	arbeitet = false
func _setze(k: int, a: int, P: PackedVector3Array) -> void:
	if P.is_empty(): return
	netze[k].surface_update_vertex_region(0, a * 12, P.to_byte_array()); spuren.append([netze[k], daten[k], a, a + P.size()])
func _weg(k: int, b: Array) -> void: var P := PackedVector3Array(); P.resize(int(b[1]) - int(b[0])); P.fill(Vector3(0, -6, 0)); _setze(k, int(b[0]), P)
# Ein Stueck der Raumnetze mit eigenen Nummern
func _hol(k: int, b: Array) -> Dictionary:
	var d := daten[k]; var v := int(b[0]); var w := int(b[1]); var I: PackedInt32Array = (d["idx"] as PackedInt32Array).slice(int(b[2]), int(b[3])); for i in I.size(): I[i] -= v
	var c: PackedColorArray = (d["col"] as PackedColorArray).slice(v, w)
	return {"p": (d["pos"] as PackedVector3Array).slice(v, w), "q": (d["nrm"] as PackedVector3Array).slice(v, w), "c": c, "r": (d["pos"] as PackedVector3Array).slice(v, w), "t": (d["teil"] as PackedFloat32Array).slice(v, w), "i": I}
# Staebe: was jenseits der Schnittebene liegt, rutscht entlang der Mittellinie auf die Ebene und wird dort zur Schnittflaeche
func _klemme(P: PackedVector3Array, d: Dictionary, y: float, n: Vector3, oben: bool) -> PackedVector3Array:
	var A: Array = d["achse"]; var fuss := Vector3(d["p"][0], d["p"][1], d["p"][2]); var D := Vector3(A[1], 0, A[2]); var h := float(A[0]); var e := float(A[3]); var dick := float(d["dick"]); var C := fuss + Vector3(0, y, 0) + D * pow(y / h, e); var R := P.duplicate()
	for i in P.size():
		var v := P[i]; if (n.dot(v - C) > 0.) != oben: continue
		var o := v - fuss - D * pow(maxf(0., v.y - fuss.y) / h, e); o.y = 0.; if o.length() > dick: o = o.normalized() * dick
		R[i] = C + o + Vector3(0, -(n.x * o.x + n.z * o.z) / n.y, 0)
	return R
func _faelle(d: Dictionary, r: Vector3, meins: int) -> void:
	var art: String = d["art"]; var h := float(d["h"]); var y := (randf_range(.28, .6) if art == "bambus" else (.72 if art == "kiefer" else randf_range(.3, .55))); var n := (Vector3.UP + r * randf_range(.35, .75) + Blut.zufall() * .12).normalized(); var B := _hol(0, d["b"]); var L := _hol(1, d["l"]); var P: PackedVector3Array = B["p"]
	_setze(0, int(d["b"][0]), _klemme(P, d, y, n, true)); _weg(1, d["l"]); await Schnitt._pause(); if nr != meins: return
	B["p"] = _klemme(P, d, y, n, false); var k := .35 if art == "kiefer" else 1.
	if art == "bambus" and h > 2.4 and randf() < .55 and stuecke.size() < maxst * .6:      # zweimal getroffen: die Spitze faellt fuer sich
		var y2 := h * randf_range(.45, .62); var n2 := (Vector3.UP - r * randf_range(.2, .6)).normalized(); var O := B.duplicate(); O["p"] = _klemme(B["p"], d, y2, n2, false); B["p"] = _klemme(B["p"], d, y2, n2, true); var S := [PackedInt32Array(), PackedInt32Array()]; var I: PackedInt32Array = L["i"]; var Q: PackedVector3Array = L["p"]; var g := float(d["p"][1]) + y2
		for t in range(0, I.size(), 3): (S[1 if Q[I[t]].y > g else 0] as PackedInt32Array).append_array(I.slice(t, t + 3))
		var L2 := L.duplicate(); L["i"] = S[0]; L2["i"] = S[1]; _stueck(O, L2, r * 1.9 + Vector3.UP * .8, Vector3.UP.cross(r) * 1.6, 8.); await Schnitt._pause(); if nr != meins: return
	_stueck(B, L, r * 1.1 * k, Vector3.UP.cross(r) * (1.5 * k + .25) + Vector3.UP * randf_range(-.6, .6) * k, 14. if art == "kiefer" else 9.)
func _stutze(d: Dictionary) -> void:
	var b: Array = d["l"]; var P: PackedVector3Array = (daten[1]["pos"] as PackedVector3Array).slice(int(b[0]), int(b[1])); var g := float(d["p"][1]) + .3
	for i in P.size(): if P[i].y > g: P[i].y = g + .1 * fposmod(P[i].x * 7.3 + P[i].z * 5.1, 1.)
	_setze(1, int(b[0]), P)
# Schnur mit Laternen oder Waesche: jedes Dreieck gehoert zum naechsten Kern
func _faden(d: Dictionary, r: Vector3, meins: int) -> void:
	var T := [_hol(0, d["b"]), _hol(1, d["l"])]; var K: Array = d["kerne"]; var S := []; _weg(0, d["b"]); _weg(1, d["l"]); for j in K.size(): S.append([PackedInt32Array(), PackedInt32Array()])
	for w in 2:
		var I: PackedInt32Array = T[w]["i"]; var P: PackedVector3Array = T[w]["p"]
		for t in range(0, I.size(), 3):
			if t % 192 == 0: await Schnitt._pause(); if nr != meins: return
			var best := 0; var l := INF; var v := P[I[t]]; for j in K.size(): var q := Vector2(v.x - float(K[j][0]), v.z - float(K[j][2])).length_squared(); if q < l: l = q; best = j
			(S[best][w] as PackedInt32Array).append_array(I.slice(t, t + 3))
	for j in K.size():
		await Schnitt._pause(); if nr != meins: return
		var B: Dictionary = T[0].duplicate(); var L: Dictionary = T[1].duplicate(); B["i"] = S[j][0]; L["i"] = S[j][1]; _stueck(B, L, r * randf_range(.3, 1.2) + Blut.zufall() * .5, Blut.zufall() * 1.5, 8.)
func _zerbrich(d: Dictionary, r: Vector3, meins: int) -> void:
	var A := _hol(0, d["b"]); var F := _hol(0, d["f"]); var h := float(d["h"]); var art: String = d["art"]; var v := (A["p"] as PackedVector3Array).size(); var I: PackedInt32Array = F["i"]; var c: PackedColorArray = F["c"]
	for t in range(0, I.size(), 3): if absf(c[I[t]].g - WASSER) > .004: for q in 3: (A["i"] as PackedInt32Array).append(I[t + q] + v)
	var ft: PackedFloat32Array = F["t"]; ft.fill(-1.); for k: String in ["p", "q", "c", "r"]: A[k] += F[k]      # die flachen Stuecke bekommen keine Schnittflaeche
	A["t"] += ft; var mitte := Vector3(d["p"][0], float(d["p"][1]) + h * .5, d["p"][2]); var gross := maxf(float(d["r"]) * 2., h); var quer := Vector3.UP.cross(r)
	var E: Array[Plane] = [Plane((Vector3.UP + r * randf_range(-.2, .6) + quer * randf_range(-.5, .5)).normalized(), mitte + Vector3(0, h * randf_range(-.12, .14), 0)), Plane((quer + Blut.zufall() * .5).normalized(), mitte + quer * randf_range(-.1, .1) * gross)]
	if gross > .75: E.append(Plane((r + Blut.zufall() * .6).normalized(), mitte + r * randf_range(-.1, .1) * gross))
	var Z: Array[Dictionary] = [A]
	for e in E:
		var neu: Array[Dictionary] = []
		for z in Z: for x: Dictionary in await _teile(z, e, KAPPE.get(art, Color(0, 0, 0, 0)), meins): neu.append(x)
		if nr != meins: return
		Z = neu
	_weg(0, d["b"]); _weg(0, d["f"]); _weg(1, d["l"]); var schwer := .55 if art == "stein" else 1.
	for z in Z:
		await Schnitt._pause(); if nr != meins: return
		if (z["i"] as PackedInt32Array).size() < 12: continue
		_stueck(z, {}, (r * randf_range(.8, 2.6) + Vector3.UP * randf_range(.6, 2.6) + Blut.zufall() * .5) * schwer, Blut.zufall() * 4. * schwer, 9., mitte, 1.6 * schwer)
# Teilt ein Stueck an einer Ebene, die Schnittflaeche wird je Bauteil als Faecher gefuellt
func _teile(z0: Dictionary, e: Plane, ton: Color, meins: int) -> Array:
	var P: PackedVector3Array = z0["p"]; var Q: PackedVector3Array = z0["q"]; var c: PackedColorArray = z0["c"]; var R: PackedVector3Array = z0["r"]; var T: PackedFloat32Array = z0["t"]; var I: PackedInt32Array = z0["i"]; var S := PackedFloat32Array(); S.resize(P.size()); var K: Array[Dictionary] = []; var kap := {}
	for i in P.size(): S[i] = e.distance_to(P[i])
	for s in 2: var rm := PackedInt32Array(); rm.resize(P.size()); rm.fill(-1); K.append({"rm": rm, "p": PackedVector3Array(), "q": PackedVector3Array(), "c": PackedColorArray(), "r": PackedVector3Array(), "t": PackedFloat32Array(), "i": PackedInt32Array()})
	for t in range(0, I.size(), 3):
		if t % 192 == 0: await Schnitt._pause(); if nr != meins: return []
		var J := [I[t], I[t + 1], I[t + 2]]; var a := S[J[0]] > 0.; var b := S[J[1]] > 0.; var d := S[J[2]] > 0.
		if a == b and b == d:
			var z := K[1 if a else 0]; var rm: PackedInt32Array = z["rm"]
			for v: int in J:
				if rm[v] < 0: rm[v] = z["p"].size(); z["p"].append(P[v]); z["q"].append(Q[v]); z["c"].append(c[v]); z["r"].append(R[v]); z["t"].append(T[v])
				z["i"].append(rm[v])
			continue
		var o := 0 if b == d else (1 if a == d else 2); var v0: int = J[o]; var v1: int = J[(o + 1) % 3]; var v2: int = J[(o + 2) % 3]; var u1 := S[v0] / (S[v0] - S[v1]); var u2 := S[v0] / (S[v0] - S[v2]); var x1 := P[v0].lerp(P[v1], u1); var x2 := P[v0].lerp(P[v2], u2); var s0 := 1 if S[v0] > 0. else 0
		for w in 2:
			var z := K[s0 if w == 0 else 1 - s0]; var f: int = z["p"].size()
			for v: int in ([v0] if w == 0 else [v1, v2]): z["p"].append(P[v]); z["q"].append(Q[v]); z["c"].append(c[v]); z["r"].append(R[v]); z["t"].append(T[v])
			z["p"].append(x1); z["p"].append(x2); z["q"].append(Q[v0]); z["q"].append(Q[v0]); z["c"].append(c[v0]); z["c"].append(c[v0]); z["r"].append(R[v0].lerp(R[v1], u1)); z["r"].append(R[v0].lerp(R[v2], u2)); z["t"].append(T[v0]); z["t"].append(T[v0])
			z["i"].append_array(PackedInt32Array([f, f + 1, f + 2] if w == 0 else [f, f + 1, f + 3, f, f + 3, f + 2]))
		if ton.a > 0. and T[v0] >= 0.:
			if not kap.has(T[v0]): kap[T[v0]] = PackedVector3Array()
			kap[T[v0]].append(x1); kap[T[v0]].append(x2)
	for k: float in kap:
		var L: PackedVector3Array = kap[k]; var m := Vector3.ZERO; for v in L: m += v
		m /= L.size()
		for s in 2:
			var z := K[s]; var nn := e.normal * (-1. if s == 1 else 1.)
			for x in range(0, L.size(), 2): for v: Vector3 in ([m, L[x], L[x + 1]] if (L[x] - m).cross(L[x + 1] - m).dot(nn) < 0. else [m, L[x + 1], L[x]]): z["i"].append(z["p"].size()); z["p"].append(v); z["q"].append(nn); z["c"].append(ton); z["r"].append(v); z["t"].append(-1.)
	return K.filter(func(z: Dictionary) -> bool: return (z["i"] as PackedInt32Array).size() > 0)

# ---- Stuecke
func _stueck(B: Dictionary, L: Dictionary, v: Vector3, dr: Vector3, dauer: float, aus := Vector3.INF, weite := 0.) -> void:
	var I: PackedInt32Array = B["i"]; var P: PackedVector3Array = B["p"]; if I.is_empty(): return
	var lo := P[I[0]]; var hi := lo; var H := PackedVector3Array(); var st := maxi(1, I.size() / 60)
	for i in I: lo = lo.min(P[i]); hi = hi.max(P[i])
	var m := (lo + hi) * .5; var R := P.duplicate(); for i in R.size(): R[i] -= m
	for i in range(0, I.size(), st): H.append(R[I[i]] * .96)
	var netz := Modell.bau(R, B["q"], B["c"], B["r"], I); netz.surface_set_material(0, sp.verdeck[0])
	if not L.is_empty() and (L["i"] as PackedInt32Array).size() > 0:
		var Q: PackedVector3Array = (L["p"] as PackedVector3Array).duplicate(); for i in Q.size(): Q[i] -= m
		Modell.bau(Q, L["q"], L["c"], L["r"], L["i"], PackedInt32Array(), PackedFloat32Array(), netz); netz.surface_set_material(1, sp.verdeck[1])
	if aus != Vector3.INF: var w := m - aus; w.y *= .4; v += w.normalized() * weite * minf(1., w.length() * 4.)
	var b := RigidBody3D.new(); var mi := MeshInstance3D.new(); mi.mesh = netz; var f := CollisionShape3D.new(); Schnitt._form(f, H); b.add_child(mi); b.add_child(f); b.collision_layer = 2; b.collision_mask = 1; b.mass = 10.; b.angular_damp = .7; b.linear_damp = .1; var pm := PhysicsMaterial.new(); pm.friction = .8; pm.bounce = .12; b.physics_material_override = pm
	add_child(b); b.global_position = m; b.linear_velocity = v; b.angular_velocity = dr; b.set_meta("t", 0.); b.set_meta("netz", mi); b.set_meta("bis", dauer * randf_range(.85, 1.2)); b.set_meta("lang", (hi - lo).length() > 1.5); stuecke.append(b)
	if stuecke.size() > maxst + 6: (stuecke.pop_front() as Node).queue_free()
	if stuecke.size() > maxst: for q in stuecke: if float(q.get_meta("t")) < float(q.get_meta("bis")): q.set_meta("t", q.get_meta("bis")); break
func _physics_process(dt: float) -> void:
	for i in range(stuecke.size() - 1, -1, -1):
		var b := stuecke[i]; var t: float = b.get_meta("t") + dt; var rest := t - float(b.get_meta("bis")); b.set_meta("t", t)
		if b.get_meta("lang") and b.linear_velocity.length() > 1.: b.set_meta("fiel", true)
		elif b.has_meta("fiel") and t > .5: b.remove_meta("fiel"); b.set_meta("lang", false); var o := b.global_position; sp.klang.spiel("knack", o, -15., .6); _streue(o, Vector3.ZERO, 4, 0, .6)
		if not b.freeze and (t > 5. or (t > 1.5 and b.sleeping)) and b.position.y > -.5: b.freeze = true
		if rest > 0.: (b.get_meta("netz") as MeshInstance3D).set_instance_shader_parameter("da", 1. - rest / .9); if rest > .9: b.queue_free(); stuecke.remove_at(i)

# ---- Blaetter, Splitter, Broeckchen, Papierfetzen
const MAXSP := 260; var spaene := MultiMeshInstance3D.new(); var teilchen: Array[Dictionary] = []
func _streue(o: Vector3, r: Vector3, n: int, art: int, weit := .15) -> void:
	for i in n:
		if teilchen.size() >= MAXSP: return
		var leicht := art == 0 or art == 3; teilchen.append({"o": o + Blut.zufall() * weit, "v": r * randf_range(.4, 2.6) + Blut.zufall() * (1.1 if leicht else 1.9) + Vector3.UP * (randf_range(.3, 1.6) if leicht else randf_range(1., 3.6)), "a": Blut.zufall().normalized(), "w": randf() * TAU, "s": randf_range(3., 12.), "t": 0., "d": randf_range(1.3, 2.6) if leicht else randf_range(.6, 1.2), "g": [randf_range(.07, .13), randf_range(.05, .13), randf_range(.04, .1), randf_range(.07, .16)][art], "k": Color(float(art), randf(), 0, 0), "l": leicht})
func _process(dt: float) -> void:
	if umbauen: umbauen = false; sp._hindernisse()
	var mm := spaene.multimesh; if teilchen.is_empty(): mm.visible_instance_count = 0; return
	for i in range(teilchen.size() - 1, -1, -1): teilchen[i]["t"] += dt; if teilchen[i]["t"] > teilchen[i]["d"]: teilchen[i] = teilchen[-1]; teilchen.pop_back()
	for i in teilchen.size():
		var x := teilchen[i]; var v: Vector3 = x["v"]; var o: Vector3 = x["o"]
		if x["l"]: v = v.lerp(Vector3(sin(float(x["w"]) * .7) * .8, -.75, cos(float(x["w"]) * .6) * .5), 1. - exp(-dt * 3.)); x["w"] += dt * float(x["s"]) * .5
		else: v.y -= 11. * dt; x["w"] += dt * float(x["s"])
		o += v * dt; if o.y < .06: o.y = .06; v = Vector3(v.x * .4, absf(v.y) * .25, v.z * .4); x["s"] = 0.
		x["o"] = o; x["v"] = v; var g := float(x["g"]) * minf(1., (float(x["d"]) - float(x["t"])) * 4.); mm.set_instance_transform(i, Transform3D(Basis(x["a"], x["w"]).scaled(Vector3.ONE * maxf(g, .0001)), o)); mm.set_instance_custom_data(i, x["k"])
	mm.visible_instance_count = teilchen.size()
