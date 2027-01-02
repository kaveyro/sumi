class_name Auftrag extends Node3D
# Raumziele: manche Kaempfe wollen mehr als Tote. Wer es schafft, dessen naechste Gabe zaehlt doppelt oder er bekommt Mon. Scheitern kostet nichts
# Kennung: [Name, Auftrag, Schriftzeichen, Gabe doppelt (sonst Mon)]
const ARTEN := {
	"laterne": ["Keep the Light", "Wet moths are after the lantern. Cut them down.", 60, true],
	"sturm": ["Stand the Storm", "Nothing to cut here. Gather the strokes and outlast it.", 27, true],
	"dieb": ["Stop the Thief", "Somebody has your purse. Catch them before they fold away.", 61, false],
	"rein": ["Unblemished", "Clear the room without being hit.", 50, true],
	"name": ["The Named One", "Fell the marked foe before any other.", 62, false],
	"hetze": ["Before It Dries", "Clear the room while the ink is wet.", 41, false],
	"glocken": ["Six Bells", "Deflect six blows in a row without being hit.", 25, true],
	"buch": ["By the Book", "End two foes with a finisher.", 24, false]}
const MON := 35
static var zwang := ""      # nur fuer Pruefungen
var L: Lauf; var sp: Spiel; var art := ""; var stand := 0; var t := 0.; var endT := 0.; var dauer := 0.; var merk := 0; var wert := 0.
var ziel: Node3D; var motten: Array[Dictionary] = []; var zettel: Array[Dictionary] = []; var faelle: Array[Dictionary] = []; var licht := Vector3.ZERO; var leben := 6; var warteT := 1.5; var ringT := 4.; var holT := 1.; var marke := MeshInstance3D.new(); var hatte := false

# Was passt zu diesem Raum?
static func waehle(L_: Lauf) -> String:
	if zwang != "": return zwang
	var viele: bool = L_.wellen.any(func(x: int) -> bool: return x >= 2); var K := ["laterne", "sturm", "dieb", "rein", "hetze", "glocken"]; if viele: K.append_array(["name", "buch"])
	return K[L_.wurf.randi_range(0, K.size() - 1)]
func beginne(L_: Lauf, a: String) -> void:
	L = L_; sp = L.sp; art = a; merk = sp.ninja.erlitten; L.add_child(self); marke.mesh = sp.zeichenpool[0].mesh; marke.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; marke.visible = false; add_child(marke); marke.set_instance_shader_parameter("nr", 62.); marke.set_instance_shader_parameter("innen", Spiel.GOLD * 1.2)
	match art:
		"laterne":
			for o: Vector3 in [Vector3(0, 0, -.6), Vector3(0, 0, -1.4), Vector3(2., 0, -.6), Vector3(-2., 0, -.6), Vector3(0, 0, 1.6), Vector3.ZERO]: licht = o; if L.frei(o, .9): break
			var m := MeshInstance3D.new(); m.mesh = Modell.netz("lampe", Modell.lade("lampe")); m.material_override = Koerper.material(); add_child(m); m.position = licht; sp.kreise.append([licht.x, licht.z, .34]); sp._hindernisse(); ziel = m
		"sturm": dauer = 24.; L.wellen.clear(); L.folge = ""
		"hetze": dauer = 18.; for w in L.wellen: dauer += 13. * maxi(w, 1)
		"buch": merk = sp.ninja.finisher
		"glocken": sp.ohneTreffer = 0
func allein() -> bool: return art == "sturm" and stand == 0
# Eine Welle beginnt
func welle() -> void:
	if art != "dieb" or hatte: return
	hatte = true; var d := Dieb.new(); d.sp = sp; var o := Vector3.ZERO; for w: float in [0., .7, -.7, 1.4, -1.4, PI]: o = sp.halte(Ninja.richt(w) * 5.6, .6); if o.distance_to(sp.ninja.global_position) > 4.5: break
	sp.add_child(d); d.global_position = o; d.yaw = Ninja.winkel(sp.ninja.global_position - o); sp.gegner.append(d); sp.blut.stoss(o + Vector3(0, .9, 0), Vector3.ZERO, 2.2, false, .5); ziel = d
func gefallen(g: Samurai) -> void:
	if stand != 0: return
	if art == "dieb" and g == ziel: geschafft()
	elif art == "name" and is_instance_valid(ziel):
		if g == ziel: geschafft()
		else: verpasst()
func geschafft() -> void:
	if stand != 0: return
	stand = 1; sp.klang.spiel("gong", sp.ninja.global_position, -6., 1.5); sp.druckwelle(sp.ninja.global_position, 2.2, Spiel.GOLD, .6, true)
	if ARTEN[art][3]: L.doppelt = true; sp.anzeige.meldung(ARTEN[art][0], "Your next gift counts twice.")
	else: L.mon += MON; L.monGesamt += MON; sp.klang.spiel("muenze", Vector3.ZERO, -2., .8); sp.anzeige.meldung(ARTEN[art][0], "+%d mon" % MON)
	L.geloest += 1; if L.geloest >= 4: sp.tat("auftrag")
func verpasst() -> void: if stand == 0: stand = -1; sp.klang.spiel("leer", sp.ninja.global_position, -4., .7)
# Der Raum ist leer: was bis hierher hielt, gilt
func schluss() -> void:
	if stand == 0:
		if art in ["laterne", "rein", "hetze"]: geschafft()
		else: verpasst()
	for x in motten: _platzt(x)
	motten.clear()
func _process(dt: float) -> void:
	if stand != 0: endT += dt
	marke.visible = art == "name" and stand == 0 and is_instance_valid(ziel); if marke.visible: var s := .8 + .06 * sin(sp.zeit * 5.); marke.global_transform = Transform3D(sp.kam.global_basis.scaled_local(Vector3.ONE * s), ziel.global_position + Vector3(0, 2.75, 0))
	_fallen(dt); _flieg(dt); _sammle(dt)
	if L.phase != Lauf.KAMPF or sp.vorbei or stand != 0: return
	t += dt; var n := sp.ninja
	match art:
		"laterne":
			warteT -= dt; if warteT <= 0. and motten.size() < 5 and not sp.gegner.is_empty(): warteT = maxf(1.1, 2.3 - .05 * L.stufe); _motte()
		"sturm":
			warteT -= dt; ringT -= dt; var u := clampf(t / dauer, 0., 1.)
			if warteT <= 0.: warteT = lerpf(.85, .48, u); falle(n.global_position + n.v * randf_range(.1, .6) + Vector3(randf_range(-1.5, 1.5), 0, randf_range(-1.5, 1.5)), .95, 1.4); if randf() < .5: falle(Vector3(randf_range(-7., 7.), 0, randf_range(-7., 7.)), 1.1, 1.7)
			if ringT <= 0.: ringT = lerpf(4.2, 2.8, u); var w := randf() * TAU; sp.ring(Vector3(cos(w), 0, sin(w)) * 7.5, 5.6, 16.)
			if t >= dauer: geschafft(); sp._welle_ende()
		"rein": if n.erlitten > merk: verpasst()
		"hetze": if t > dauer: verpasst()
		"glocken": if sp.ohneTreffer >= 6: geschafft()
		"buch": if n.finisher - merk >= 2: geschafft()
		"name": if ziel == null and sp.zuSpawnen == 0 and sp.gegner.size() >= 2: ziel = sp.gegner.pick_random(); sp.klang.spiel("ting", ziel.global_position, -4., .6)

# ---- Motten aus nasser Tusche: fliegen zum Licht, ein Hieb genuegt
func _motte() -> void:
	var w := randf() * TAU; var m := MeshInstance3D.new(); m.mesh = Modell.netz("motte", Modell.lade("motte")); m.material_override = Koerper.material(); add_child(m); motten.append({"m": m, "o": Vector3(cos(w), 0, sin(w)) * 9.4 + Vector3(0, 1.5, 0), "w": randf() * TAU, "t": 0., "tot": false})
func _flieg(dt: float) -> void:
	for i in range(motten.size() - 1, -1, -1):
		var x := motten[i]; x["t"] += dt; var o: Vector3 = x["o"]; var z := licht + Vector3(0, 1.2, 0) - o; var d := z.normalized(); var v := (d + d.cross(Vector3.UP) * sin(float(x["t"]) * 2.3 + float(x["w"])) * .75).normalized() * 2.3; o += v * dt; o.y = 1.15 + .22 * sin(float(x["t"]) * 5. + float(x["w"])); x["o"] = o
		var fl := .55 + .45 * absf(sin(float(x["t"]) * 15.)); (x["m"] as Node3D).global_transform = Transform3D(Basis(Vector3.UP, Ninja.winkel(v)) * Basis().scaled(Vector3(1.5 * fl, 1.5, 1.5)), o)
		if x["tot"]: _platzt(x); motten.remove_at(i)
		elif Vector2(z.x, z.z).length() < .45:
			_platzt(x); motten.remove_at(i); leben -= 1; sp.klang.spiel("laut_papier", licht, 0., .7); sp.ruettel = minf(sp.ruettel + .2, .7)
			if leben <= 0: verpasst(); ziel.visible = false; sp.klang.spiel("splitter", licht, 0.); sp.blut.stoss(licht + Vector3(0, 1., 0), Vector3.ZERO, 2.6, false, .6)
func _platzt(x: Dictionary) -> void:
	(x["m"] as Node).queue_free(); var o: Vector3 = x["o"]; sp.blut.stoss(o, Vector3.ZERO, 1.1, false, .35); for i in 8: sp.blut.tropfen(o, Blut.zufall() * 2.5 + Vector3.UP, randf_range(.015, .035), false)
func faecher(o: Vector3, yaw: float, w0: float, w1: float, radius: float) -> void:
	for x in motten: var d: Vector3 = (x["o"] as Vector3) - o; d.y = 0.; var w := rad_to_deg(angle_difference(yaw, Ninja.winkel(d))); if d.length() < radius + .4 and (d.length() < .8 or w1 - w0 > 340. or (w > w0 - 12. and w < w1 + 12.)): _hin(x)
func bahn(a: Vector3, b: Vector3, breit: float) -> void: for x in motten: if Spiel.streift(a, b, x["o"], breit + .35): _hin(x)
func _hin(x: Dictionary) -> void: if not x["tot"]: x["tot"] = true; sp.klang.spiel("schnitt2", x["o"], -7., 1.5); sp.treffer_gezaehlt(1)

# ---- Sturm: Schatten am Boden, dann schlaegt es ein. Dazwischen liegen Pinselstriche, jeder nimmt drei Sekunden
func falle(o: Vector3, d: float, gr: float) -> void:
	if Krieger._dq == null: Krieger._dq = PlaneMesh.new(); Krieger._dq.size = Vector2.ONE * 2.; Krieger._dq.material = Bilder.stoff("drohung", 0)
	o = sp.halte(o, .3); o.y = 0.; var f := MeshInstance3D.new(); f.mesh = Krieger._dq; f.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(f); f.global_transform = Transform3D(Basis().scaled(Vector3(gr, 1, gr)), o + Vector3(0, .1, 0)); faelle.append({"o": o, "t": 0., "d": d, "g": gr, "f": f})
func _fallen(dt: float) -> void:
	for i in range(faelle.size() - 1, -1, -1):
		var x := faelle[i]; x["t"] += dt; var u: float = x["t"] / x["d"]; (x["f"] as MeshInstance3D).set_instance_shader_parameter("t", clampf(u, 0., 1.)); if u < 1.: continue
		var o: Vector3 = x["o"]; (x["f"] as Node).queue_free(); faelle.remove_at(i); sp.klang.spiel("wumm", o, -9., 1.3); sp.druckwelle(o, x["g"], Spiel.GOLD, .3, true); sp.fontaene(o, .8); sp.welt.rund(o, float(x["g"]) * .7); sp.ruettel = maxf(sp.ruettel, .25); if stand == 0 and sp.ninja.global_position.distance_to(o) < float(x["g"]) + .1: sp.ninja.treffer(o, 1)
func _sammle(dt: float) -> void:
	if art != "sturm": return
	holT -= dt
	if holT <= 0. and zettel.size() < 2 and stand == 0 and L.phase == Lauf.KAMPF:
		holT = 2.6; for i in 12: var o := Vector3(randf_range(-7., 7.), 0, randf_range(-7., 7.)); if L.frei(o, .7) and o.length() < 8.5 and o.distance_to(sp.ninja.global_position) > 3.: var z := MeshInstance3D.new(); z.mesh = sp.zeichenpool[0].mesh; z.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(z); z.set_instance_shader_parameter("nr", [0., 1., 2., 58.][randi() % 4]); z.set_instance_shader_parameter("innen", Spiel.JADE * 1.3); zettel.append({"z": z, "o": o, "t": 0.}); break
	for i in range(zettel.size() - 1, -1, -1):
		var x := zettel[i]; x["t"] += dt; var s := .95 * (1. + .9 * exp(-float(x["t"]) * 9.)); (x["z"] as Node3D).global_transform = Transform3D(sp.kam.global_basis.scaled_local(Vector3.ONE * s), (x["o"] as Vector3) + Vector3(0, .9 + .06 * sin(sp.zeit * 4.), 0))
		if stand == 0 and sp.ninja.global_position.distance_to(x["o"]) < 1.05: t += 3.; sp.ninja.tinte = minf(sp.ninja.tinte + .5, sp.ninja.maxTinte); sp.klang.spiel("ting", x["o"], -3., .9); sp.funke((x["o"] as Vector3) + Vector3(0, 1, 0), 1.6, Spiel.JADE)
		elif stand == 0: continue
		(x["z"] as Node).queue_free(); zettel.remove_at(i)

# ---- Anzeige oben in der Mitte
func _zahl() -> String:
	match art:
		"laterne": return "%d / 6" % maxi(leben, 0)
		"sturm", "hetze": return "%d s" % ceili(maxf(dauer - t, 0.))
		"dieb": return "%d s" % ceili((ziel as Dieb).rest_()) if is_instance_valid(ziel) else ""
		"glocken": return "%d / 6" % mini(sp.ohneTreffer, 6)
		"buch": return "%d / 2" % mini(sp.ninja.finisher - merk, 2)
	return ""
func male(c: Control) -> void:
	if stand != 0 and endT > 2.4 or sp.anzeige.wahl.offen: return
	var f := Bilder.schrift("laut"); var g := Bilder.schrift("wort"); var schwarz := Color(.03, .03, .03); var hell := Color(.96, .955, .945); var A: Array = ARTEN[art]; var s: String = str(A[0]).to_upper(); var z: String = A[1] if stand == 0 else ("Done. Your next gift counts twice." if stand == 1 and A[3] else "Done." if stand == 1 else "Lost. The fight goes on."); var q := Bilder.gross
	var zg := Bilder.g(21.); var za := _zahl() if stand == 0 else ""; var bz := f.get_string_size(Deutsch.t(za), HORIZONTAL_ALIGNMENT_LEFT, -1, 34).x; var b := maxf(f.get_string_size(Deutsch.t(s), HORIZONTAL_ALIGNMENT_LEFT, -1, 29).x + bz + 40., g.get_string_size(Deutsch.t(z), HORIZONTAL_ALIGNMENT_LEFT, -1, zg).x) + 104.; var ein := 1. - pow(1. - clampf(t * 3., 0., 1.), 3.) if stand == 0 else 1. - smoothstep(2.1, 2.4, endT); var o := Vector2(c.size.x * .5 - b * .5, -110. + 136. * ein)

	if c.size.x < 1500. or o.x + b > c.size.x - 690.: o.y += 96.; o.x = c.size.x * .5 - b * .5
	Bilder.kasten(c, Rect2(o, Vector2(b, 52. + 26. * q)), schwarz, 4., [Color(.95, .7, .2), Color(.1, .8, .55), Color(.6, .6, .6)][stand if stand >= 0 else 2], .2); c.draw_texture_rect_region(Bilder.hol("zeichen"), Rect2(o + Vector2(20., 14.), Vector2(52, 52)), Rect2((int(A[2]) % 4) * 256, (int(A[2]) / 4) * 256, 256, 256), Color(1., .72, .25) if stand == 0 else hell)
	c.draw_string(f, o + Vector2(84., 35.), Deutsch.t(s), HORIZONTAL_ALIGNMENT_LEFT, -1, 29, hell); c.draw_string(g, o + Vector2(84., 40. + 21. * q), Deutsch.t(z), HORIZONTAL_ALIGNMENT_LEFT, -1, zg, Color(.85, .84, .82)); if za != "": c.draw_string(f, o + Vector2(b - bz - 22., 37.), Deutsch.t(za), HORIZONTAL_ALIGNMENT_LEFT, -1, 34, Color(1., .72, .25))
