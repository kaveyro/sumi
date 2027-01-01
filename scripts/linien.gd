class_name Linien extends RefCounted
# The Brush malt in die Luft: jeder Hieb bleibt als Strich stehen, schneidet, wer hineinlaeuft, und haelt Geschosse auf
const DAUER := 1.9; const PAUSE := .6
var sp: Spiel; var alle: Array[Dictionary] = []; var ruhe := {}
func _init(s: Spiel) -> void: sp = s
func hat(k: String) -> bool: return sp.hat(k) > 0
func neu() -> void:
	for l in alle: if is_instance_valid(l["h"]): (l["h"] as Node).queue_free()
	alle.clear(); ruhe.clear()
# Der Hieb s des Ninja als stehender Strich. Der letzte der Kette zieht geradeaus, mit Enso im Kreis
func male(n: Ninja, s: Dictionary, letzt: bool, schaden: float) -> void:
	var o := n.global_position; var d := n.ziel; var yaw := Ninja.winkel(d); var P := PackedVector3Array(); var h: Hieb; var R := float(s["radius"]) * sp.reichweite()
	if letzt and hat("u_enso"):
		R = 2.5 * sp.reichweite(); for i in 17: var w := TAU * i / 16.; P.append(o + Vector3(-sin(w), 0, -cos(w)) * (R - .4))
		h = Hieb.neu(sp, n, Basis(Vector3.UP, yaw), .9, -178, 178, R, 1.1, .4)
	elif s.has("gerade"):
		var weit := float(s["gerade"]) * sp.reichweite() * 1.25; for i in 9: P.append(o + d * (.6 + weit * i / 8.))
		h = Hieb.neu(sp, n, Basis(Vector3.UP, yaw), .9, 0, 0, 1, 1.2, .4, weit); h.global_position = o + d * .6 + Vector3(0, .9, 0)
	else:
		var a := maxf(minf(s["w0"], s["w1"]), -95.); var b := minf(maxf(s["w0"], s["w1"]), 95.); for i in 9: var w := yaw + deg_to_rad(lerpf(a, b, i / 8.)); P.append(o + Vector3(-sin(w), 0, -cos(w)) * (R - .35))
		var rw := float(s["w1"]) < float(s["w0"]); h = Hieb.neu(sp, n, Basis(Vector3.UP, yaw), .9, b if rw else a, a if rw else b, R, 1., .4)
	h.wer = null; h.halt = 99.; var fliegt := n.form == 1; var l := {"p": P, "h": h, "t": 0., "dauer": DAUER * (2. if hat("u_nass") else 1.), "v": Vector3.ZERO, "s": schaden, "g": []}; alle.append(l)
	if hat("u_rot"): h.faerbe(Vector3(.62, 0., .02))
	sp.klang.spiel("platsch", o, -15., 1.7); if fliegt: _los(l, d)
	while alle.size() > (9 if hat("u_nass") else 5): _ende(alle.pop_front())
func _los(l: Dictionary, d: Vector3) -> void: l["v"] = d * 12.; l["t"] = 0.; l["dauer"] = .55; l["g"] = []; (l["h"] as Hieb).flug = d * 12.
func _ende(l: Dictionary) -> void: if is_instance_valid(l["h"]): (l["h"] as Hieb).halt = 0.
func nah(l: Dictionary, o: Vector3, r: float) -> bool:
	var P: PackedVector3Array = l["p"]; for i in P.size() - 1: if Spiel.streift(P[i], P[i + 1], o, r): return true
	return false
func takt(dt: float) -> void:
	for k: Variant in ruhe.keys(): ruhe[k] -= dt; if float(ruhe[k]) <= 0.: ruhe.erase(k)
	for i in range(alle.size() - 1, -1, -1):
		var l := alle[i]; l["t"] += dt; if float(l["t"]) > float(l["dauer"]): _ende(l); alle.remove_at(i); continue
		var v: Vector3 = l["v"]; if v != Vector3.ZERO: var P: PackedVector3Array = l["p"]; for j in P.size(): P[j] += v * dt; l["p"] = P
		if float(l["t"]) < .12 and v == Vector3.ZERO: continue
		for g: Samurai in sp.gegner.duplicate():
			if not is_instance_valid(g) or not g.lebt() or g.zustand == Samurai.KOMMT or g.luft > 1.2: continue
			var id := g.get_instance_id()
			if v != Vector3.ZERO:
				if not id in (l["g"] as Array) and nah(l, g.global_position, .7 + g.dick * .5): (l["g"] as Array).append(id); _schneide(l, g, 1., v)
			elif not ruhe.has(id) and nah(l, g.global_position, .5 + g.dick * .5): ruhe[id] = PAUSE; _schneide(l, g, .55, g.global_position - sp.ninja.global_position)
		for g: Samurai in sp.gegner:
			if not is_instance_valid(g) or not g is Krieger: continue
			for x in (g as Krieger).geschosse:
				if x["zurueck"] or float(x["t"]) > 5. or not nah(l, x["o"], .5): continue
				x["t"] = 9.; l["t"] = float(l["t"]) + .5; sp.funke(x["o"], 1.3, Vector3(.1, .1, .12)); sp.klang.spiel("parade", x["o"], -5., .8); sp.anzeige.gelernt("pfeil")
func _schneide(l: Dictionary, g: Samurai, f: float, d: Vector3) -> void:
	(l["h"] as Hieb).blutig(); if hat("u_rot"): sp.platz.wund(g, 1)
	sp.trifft(g, float(l["s"]) * f / 1.6, d, .45)
# Pull the Thread: wer durch den eigenen Strich dasht, reisst ihn mit
func dash(n: Ninja) -> void:
	if not hat("u_zug"): return
	for l in alle: if l["v"] == Vector3.ZERO and nah(l, n.global_position, .7): _los(l, n.ziel); l["s"] = float(l["s"]) * 1.6; sp.klang.spiel("wirbel", n.global_position, -3., 1.3)
# Full Stop: die Parade setzt den Punkt, alle Striche platzen
func punkt() -> void:
	if not hat("u_punkt") or alle.is_empty(): return
	var wen := {}; for l in alle:
		var P: PackedVector3Array = l["p"]; for j in [0, P.size() / 2, P.size() - 1]: sp.blut.stoss(P[j] + Vector3(0, .8, 0), Vector3.ZERO, 1.3, false, .35)
		for g in sp.platz.nahe(P[P.size() / 2], 6.): if nah(l, g.global_position, 1.7): wen[g] = float(wen.get(g, 0.)) + float(l["s"])
		_ende(l)
	alle.clear(); sp.klang.spiel("wumm", sp.ninja.global_position, -2., 1.3); sp.ruettel = minf(sp.ruettel + .3, .9)
	for g: Samurai in wen: if is_instance_valid(g): sp.trifft(g, float(wen[g]) * .8, g.global_position - sp.ninja.global_position, 1.4)
