class_name Wucht extends RefCounted
# Die Umgebung als Waffe: was faellt, wirft um, was brennt, steckt an, und wer gegen Stein oder Holz fliegt, zerschellt daran. Dem Ninja tut nichts davon weh
const FALL := {"bambus": [.3, .5, 1.1, 1.], "stab": [.25, .45, .9, .8], "kiefer": [.75, 1.1, 4.5, 3.6]}      # Verzug, halbe Breite, Schaden, Haltung
const BRAND_T := 4.; const FEUER_T := 5.; const TEMPO := 3.4
var sp: Spiel; var feuer: Array[Dictionary] = []; var flammen: Array[Dictionary] = []; var zahl := 0; static var _q: QuadMesh
func _init(s: Spiel) -> void: sp = s
func neu() -> void:
	for x in flammen: if is_instance_valid(x["m"]): (x["m"] as Node).queue_free()
	flammen.clear(); feuer.clear()

# Aus welt.gd: Ding x an o geht in Richtung r kaputt
func bricht(x: Dictionary, o: Vector3, r: Vector3) -> void:
	var art: String = x["art"]; r.y = 0.; r = r.normalized() if r.length() > .01 else Vector3.FORWARD
	if FALL.has(art): var F: Array = FALL[art]; var nr := sp.welt.nr; sp.nach(F[0], func() -> void: if sp.welt.nr == nr: _faellt(o, r, clampf(float(x["h"]) * .85, 1., 6.), F, art == "kiefer"))
	elif art in ["holz", "papier"]: for l: float in x["licht"]: if int(l) < sp.lichtP.size() and sp.lichtP[int(l)].w > 0.: entfache(o + r * (.9 if art == "holz" else .3), 1.35 if art == "holz" else .85, FEUER_T if art == "holz" else 2.4); break
func _faellt(o: Vector3, r: Vector3, lang: float, F: Array, schwer: bool) -> void:
	var b := o + r * lang; if schwer: sp.klang.spiel("wumm", o.lerp(b, .6), 0., .75); sp.ruettel = maxf(sp.ruettel, .8); sp.druckwelle(o.lerp(b, .6), 2., Vector3.ONE * .1, .4, true); sp.welt.bahn(o + r * 1.2, b, .5, 2)
	for g: Samurai in sp.gegner.duplicate():
		if not _da(g) or not Spiel.streift(o, b, g.global_position, float(F[1]) + g.dick * .5): continue
		if not schwer and g.wuchtT > 0.: continue
		zahl += 1; g.wuchtT = .35; var kraft := 7. if schwer else 4.5; sp.funke(g.global_position + Vector3(0, 1.5, 0), 1.4); sp.klang.spiel("knack", g.global_position, -3., .7); sp.stopp = maxf(sp.stopp, .1 if schwer else .03)
		sp.platz._stoss(g, float(F[2]), r, .8); if _da(g): g.umgeworfen(r, kraft, float(F[3]), schwer)
func _da(g: Samurai) -> bool: return is_instance_valid(g) and g.lebt() and g.zustand != Samurai.KOMMT

# ---- Feuer
func entfache(o: Vector3, gr: float, dauer: float) -> void:
	o.y = 0.; feuer.append({"o": o, "r": gr * .85, "t": dauer}); sp.klang.spiel("hieb2", o, -5., .5); sp.funke(o + Vector3(0, .5, 0), 2., Vector3(1., .45, .05))
	for i in 8: var w := TAU * i / 7. + randf() * .5; _flamme(null, o + Vector3(cos(w), 0, sin(w)) * gr * (.0 if i == 7 else randf_range(.4, .75)), gr * (1.25 if i == 7 else randf_range(.6, 1.)), dauer)
func _flamme(an: Samurai, o: Vector3, gr: float, dauer: float) -> void:
	if flammen.size() > 40: return
	if _q == null: _q = QuadMesh.new(); _q.material = Bilder.stoff("flamme", 9)
	var m := MeshInstance3D.new(); m.mesh = _q; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.extra_cull_margin = 2.; sp.add_child(m); m.global_position = o; m.set_instance_shader_parameter("saat", randf() * 9.); m.set_instance_shader_parameter("gr", gr); m.set_instance_shader_parameter("da", 0.); flammen.append({"m": m, "an": an, "o": o, "t": 0., "bis": dauer})
func zuende(g: Samurai, d := BRAND_T) -> void:
	if not _da(g) or g.luft > 1. or g.feuerfest: return
	if g.brand <= 0.: zahl += 1; g.brandT = .25; sp.klang.spiel("hieb2", g.global_position, -7., .6); for i in 3: _flamme(g, Vector3([0., -.22, .24][i], [.75, .35, .4][i], .1), [1.25, .8, .85][i] * g.scale.x, 99.)
	g.brand = maxf(g.brand, d * (.6 if g.rang > 0 else 1.))
func takt(dt: float) -> void:
	for i in range(feuer.size() - 1, -1, -1):
		var x := feuer[i]; x["t"] -= dt; if float(x["t"]) <= 0.: feuer.remove_at(i); continue
		for g in sp.platz.nahe(x["o"], float(x["r"]) + .3): zuende(g)
	for g: Samurai in sp.gegner.duplicate():
		if not is_instance_valid(g): continue
		g.wuchtT -= dt; if g.brand <= 0.: continue
		g.brand -= dt; g.brandT -= dt; if g.brandT > 0. or not _da(g): continue
		g.brandT = .5; var s := .45 + .01 * g.lebenMax
		if g.leben - s > .3: g.leben -= s; g.innen = minf(g.innen + .2, g.leben * .9); g.zitter = maxf(g.zitter, .05)      # brennt, ohne ihn zu unterbrechen
		elif g.rang == 0 and not g.helm: sp.platz._stoss(g, g.leben + 1., Ninja.richt(g.yaw) * -1., .5)
	for i in range(flammen.size() - 1, -1, -1):
		var x := flammen[i]; var m: MeshInstance3D = x["m"]; var g: Variant = x["an"]; x["t"] += dt
		if g != null: if not is_instance_valid(g) or (g as Samurai).brand <= 0. or not (g as Samurai).lebt(): x["an"] = null; x["bis"] = minf(float(x["bis"]), float(x["t"]) + .3); g = null
		if g != null: var b := sp.kam.global_basis; m.global_position = (g as Samurai).global_position + b.x * (x["o"] as Vector3).x + Vector3(0, (x["o"] as Vector3).y, 0) + b.z * .35
		m.set_instance_shader_parameter("da", clampf(float(x["t"]) * 7., 0., 1.) * clampf((float(x["bis"]) - float(x["t"])) * 2.2, 0., 1.)); if float(x["t"]) >= float(x["bis"]): m.queue_free(); flammen.remove_at(i)

# ---- Gegen Stein und Holz: aus samurai.gd, wenn ihn beim Zuruecktaumeln etwas aufhaelt
func prallt(g: Samurai, vor: Vector3) -> void:
	if g.wuchtT > 0. or not _da(g): return
	var o := g.global_position; var wo := false; for k: Array in sp.kreise: if Vector2(vor.x - float(k[0]), vor.z - float(k[1])).length() < float(k[2]) + g.dick: wo = true; break
	if not wo: return
	var d := g.v; d.y = 0.; var tempo := d.length(); d = d.normalized(); g.wuchtT = .8; zahl += 1; sp.klang.spiel("wumm", o, -2., 1.2); sp.klang.spiel("knack", o, -4., .6); sp.funke(o + d * .4 + Vector3(0, 1.1, 0), 2.2); sp.druckwelle(o + d * .3 + Vector3(0, 1.1, 0), 1.3, Vector3.ONE * .1, .3); sp.stopp = maxf(sp.stopp, .09); sp.ruettel = minf(sp.ruettel + .35, .9); sp.blut.spritz(o + Vector3(0, 1.2, 0), -d, .9)
	sp.welt.faecher(o, Ninja.winkel(d), -75., 75., 1., 2); g.v = -d * 1.6; sp.platz._stoss(g, 1.2 + .22 * tempo, -d, .25); if _da(g): g.umgeworfen(-d, 1.6, 1.6, false)
