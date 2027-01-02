class_name Mangaseite extends Control
# Der letzte Hieb gegen einen Meister, noch einmal als Mangaseite: der Film (film.gd) laeuft in Zeitlupe, jedes Feld der Seite sieht ihn aus einer eigenen Kamera, und am Ende seines Augenblicks bleibt es als Bild stehen.
# Die Kamera fuellt immer den ganzen Schirm, verschoben, sodass die Mitte des Geschehens in der Mitte des Feldes liegt. Das Papier deckt alles andere zu.
const B := Vector2(1600., 900.); const PAPIER := Color(.955, .95, .94); const SCHWARZ := Color(.03, .03, .03); const ROT := Color(.8, .04, .04); const TEMPO := .42; const NACH_SCHNITT := .46
# Ecken im Blatt von links oben im Uhrzeigersinn
const FELDER: Array[Array] = [[Vector2(34, 34), Vector2(960, 34), Vector2(880, 372), Vector2(34, 400)], [Vector2(984, 34), Vector2(1566, 34), Vector2(1566, 350), Vector2(904, 371)], [Vector2(34, 424), Vector2(560, 407), Vector2(480, 812), Vector2(34, 812)], [Vector2(584, 406), Vector2(1566, 374), Vector2(1566, 812), Vector2(504, 812)]]
# Je Feld: Drehung gegen den Hieb, Neigung, Hoehe im Feld in Metern, worauf (0 beide, 1 Ninja, 2 Meister), wie hoch der Blick sitzt
const KAMERA: Array[Array] = [[0., -.24, 3.6, 0, 1.15], [.75, -.1, 2.3, 1, 1.1], [-.8, .04, 2.3, 2, 1.45], [.18, -.06, 3.7, 0, .98]]
var sp: Spiel; var offen := false; var feld := 0; var fertig := false; var t := 0.; var eil := 1.; var bilder: Array[Texture2D] = []; var nimmt := false; var wann: Array[float] = []; var winkel: Array[float] = []; var ruhe := {}; var gesagt := ""; var gesagtT := 9.; var ohne := false; var name_ := ""; var zeile := ""; var frisch := 9.; var knoepfe: Array[Rect2] = []; var gesichert := 0
func _ready() -> void: set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_IGNORE; visible = false; process_mode = PROCESS_MODE_ALWAYS
# Ist etwas zu zeigen? true heisst: warte, entweder laeuft der Finisher noch oder die Seite geht gerade auf
func holt() -> bool:
	if offen: return true
	if sp.uebung or not Einst.w["seite"] or (sp.pruefung and not sp.argumente.has("seiten")): return false
	var F := sp.film; if F.auf.get("meister", false): return true
	if not F.da() or not F.band["meister"] or F.band.has("gezeigt"): return false
	auf(); return true
func auf() -> void:
	var F := sp.film; F.band["gezeigt"] = true; offen = true; visible = true; fertig = false; feld = 0; t = 0.; eil = 1.; bilder = []; nimmt = false; gesagtT = 9.; frisch = 9.; gesichert = 0; ohne = false
	name_ = str(F.band["titel"]).to_upper(); var w := sp.ninja.waffe; var W := Formen.wie(w, sp.ninja.form); zeile = "%s  ·  %s" % [Deutsch.t(str(W["haltung"] if sp.ninja.form == 2 else Werk.WAFFEN[w]["name"])), Deutsch.t("Room %d of %d") % [sp.lauf.stufe + 1, sp.lauf.ziel() + 1]]
	ruhe = Foto.friere(sp); F.los(TEMPO); var fin: Dictionary = F.band["fin"]; var s := float(fin["schnitt"]); var H: Array[float] = []
	for x: Array in fin["ablauf"]: if x[1] == "hieb" and float(x[0]) < s - .1: H.append(float(x[0]))
	# Erster Hieb, ein Hieb dazwischen, der letzte vor dem Schnitt, der Schnitt: immer einen Hauch danach, wenn der Strich steht
	var e := (H[0] if not H.is_empty() else s * .3) + .07; var z := (H[-1] if H.size() > 1 else s * .75) + .07; e = minf(e, s * .5); z = clampf(z, e + .16, s - .04); wann = [e, (e + z) * .5, z, s + NACH_SCHNITT]
	for h in H: if h > e and h + .07 < z - .05: wann[1] = h + .07
	winkel = []; for K: Array in KAMERA: winkel.append(_freier(float(F.band["yaw"]) + float(K[0])))
	_lege(); sp.klang.spiel("laut_papier", Vector3.ZERO, -4.)
# Nichts soll zwischen Kamera und Geschehen stehen
func _freier(w: float) -> float:
	var alt := sp.kamMitte; sp.kamMitte = sp.film.mitte() * Vector3(1, 0, 1); var gut := w
	for x: float in [0., .25, -.25, .5, -.5, .8, -.8, 1.2, -1.2]: if sp._sicht(w + x): gut = w + x; break
	sp.kamMitte = alt; return gut
func zu() -> void:
	if not offen: return
	offen = false; visible = false; sp.film.schluss(); Foto.taue(sp, ruhe); bilder = []; sp.klang.spiel("blink", Vector3.ZERO, -14.)
# ---- Blatt und Felder auf dem Schirm
func _mass() -> float: return minf(size.x / (B.x + 40.), size.y / (B.y + 150.))
func _blatt() -> Rect2: var m := _mass(); return Rect2(Vector2((size.x - B.x * m) * .5, maxf(16., (size.y - 104. - B.y * m) * .5)), B * m)
func _ecken(i: int) -> PackedVector2Array:
	var r := _blatt(); var m := _mass(); var P := PackedVector2Array(); for p: Vector2 in FELDER[i]: P.append(r.position + p * m)
	return P
static func _huelle(P: PackedVector2Array) -> Rect2:
	var r := Rect2(P[0], Vector2.ZERO); for p in P: r = r.expand(p)
	return r
func _lege() -> void:
	var K: Array = KAMERA[feld]; var F := sp.film; var P := _ecken(feld); var h := _huelle(P); var m := F.mitte(); var n: Vector3 = (F.wer() as Node3D).global_position; var o := Vector3(m.x, 0, m.z); var g := F.puppe.global_position if is_instance_valid(F.puppe) else o
	match int(K[3]):
		0: o = n.lerp(g, .5)
		1: o = n.lerp(g, .12)
		2: o = g.lerp(n, .12)
	o.y = float(K[4]); var gross := clampf(F.groesse(), 1., 1.5); o.y = o.y * gross + n.y * .4 if int(K[3]) != 1 else o.y + n.y
	var d := 16.; var hoch := float(K[2]) * (gross if int(K[3]) != 1 else 1.) * (1. - .07 * smoothstep(0., 1., F.t / wann[3])); var ganz := hoch * size.y / h.size.y; var je := ganz / size.y; var k := sp.kam; var b := Basis(Vector3.UP, winkel[feld]) * Basis(Vector3.RIGHT, float(K[1])); var c := h.get_center() - size * .5; if feld == 3: c.x -= h.size.x * .1
	k.near = d - (4.5 if feld == 3 else 3.2); k.fov = clampf(rad_to_deg(2. * atan(ganz * .5 / d)), 5., 120.); var x := o + b.z * d - b.x * c.x * je + b.y * c.y * je; x.y = maxf(x.y, .2); k.global_transform = Transform3D(b, x)
func _process(dt: float) -> void:
	if not offen: return
	var e := minf(dt / maxf(Engine.time_scale, .001), .05); t += e; gesagtT += e; frisch += e; sp.klang.dumpf = 0.; queue_redraw()
	if fertig or nimmt: return
	sp.film.lauf(minf(dt * eil, maxf(.0, wann[feld] - sp.film.t) + .0005)); _lege(); if sp.film.t >= wann[feld]: _halte_fest()
# Der Augenblick ist da: was im Feld zu sehen ist, wird zum Bild
func _halte_fest() -> void:
	nimmt = true; sp.film.halte(true); var i := await _bild(_huelle(_ecken(feld))); if not offen: return
	bilder.append(ImageTexture.create_from_image(i) if i != null else null); sp.klang.spiel("wumm" if feld == 3 else "laut_papier", Vector3.ZERO, -5., 1.); frisch = 0.; nimmt = false
	if feld == 3: fertig = true; t = 0.; return
	feld += 1; sp.film.halte(false); _lege()
func _bild(r: Rect2) -> Image:
	if DisplayServer.get_name() == "headless": await get_tree().process_frame; return null
	await RenderingServer.frame_post_draw; await RenderingServer.frame_post_draw; var i := get_viewport().get_texture().get_image(); var q := Vector2(i.get_size()) / size; var a := Rect2i(Vector2i(r.position * q), Vector2i((r.size * q).ceil())).intersection(Rect2i(Vector2i.ZERO, i.get_size())); return i.get_region(a)
func sichere() -> void:
	if not fertig or nimmt or ohne: return
	nimmt = true; ohne = true; queue_redraw(); var i := await _bild(_blatt()); ohne = false; nimmt = false; if not offen: return
	gesagt = Foto.sichere(sp, i); gesagtT = 0.; gesichert += 1; sp.klang.spiel("ting", Vector3.ZERO, -6., 1.3)
func ereignis(e: InputEvent) -> void:
	if t < .25 or not e.is_pressed() or e.is_echo(): return
	var k := (e as InputEventKey).physical_keycode if e is InputEventKey else KEY_NONE; var b := (e as InputEventJoypadButton).button_index if e is InputEventJoypadButton else JOY_BUTTON_INVALID
	if e is InputEventMouseButton:
		if (e as InputEventMouseButton).button_index != MOUSE_BUTTON_LEFT: return
		if not fertig: eil = 3.5
		elif knoepfe.size() == 2:
			var o := (e as InputEventMouseButton).position
			if knoepfe[0].grow(8.).has_point(o): sichere()
			elif knoepfe[1].grow(8.).has_point(o): zu()
	elif k == KEY_ESCAPE or b in [JOY_BUTTON_B, JOY_BUTTON_START]: zu()
	elif k in [KEY_SPACE, KEY_ENTER, KEY_E] or b == JOY_BUTTON_A:
		if fertig: zu()
		else: eil = 3.5
	elif k in [KEY_F, KEY_S] or b in [JOY_BUTTON_X, JOY_BUTTON_Y]: sichere()
# ---- Zeichnen
func _draw() -> void:
	if not offen: return
	var r := _blatt(); var m := _mass(); var ganz := Rect2(Vector2.ZERO, size); var laut := Bilder.schrift("laut"); var wort := Bilder.schrift("wort")
	if fertig: draw_rect(ganz, PAPIER)
	else:      # Papier um das offene Feld herum
		var P := _ecken(feld); var A := [Vector2.ZERO, Vector2(size.x, 0), size, Vector2(0, size.y)]
		for i in 4: var j := (i + 1) % 4; draw_colored_polygon(PackedVector2Array([A[i], A[j], P[j], P[i]]), PAPIER)
	for x: Rect2 in [Rect2(0, 0, size.x, r.position.y), Rect2(0, r.end.y, size.x, size.y - r.end.y), Rect2(0, 0, r.position.x, size.y), Rect2(r.end.x, 0, size.x - r.end.x, size.y)]: draw_rect(x, Color(.06, .06, .06))
	for i in 4:
		var P := _ecken(i); var h := _huelle(P)
		if i < bilder.size():
			if bilder[i] != null:
				var U := PackedVector2Array(); for p in P: U.append((p - h.position) / h.size)
				draw_colored_polygon(P, Color.WHITE, U, bilder[i])
			else: draw_colored_polygon(P, Color(.7, .7, .7))
			if i in [1, 2]: _striche(P, i, m)
			if i == bilder.size() - 1 and frisch < .16 and Einst.w["blitze"]: draw_colored_polygon(P, Color(1, 1, 1, .8 * (1. - frisch / .16)))
		elif i != feld: draw_colored_polygon(P, Color(.88, .875, .865))
		P.append(P[0]); draw_polyline(P, SCHWARZ, 7. * m, true); for p in P: draw_circle(p, 3.5 * m, SCHWARZ)
	var u := r.end.y - 52. * m; draw_string(laut, Vector2(r.position.x + 36. * m, u + 20. * m), "SUMI", HORIZONTAL_ALIGNMENT_LEFT, -1, maxi(8, roundi(38. * m)), SCHWARZ); draw_string(wort, Vector2(r.end.x - 636. * m, u + 15. * m), zeile, HORIZONTAL_ALIGNMENT_RIGHT, 600. * m, maxi(8, roundi(23. * m)), SCHWARZ)
	if bilder.size() == 4: _name(m, laut)
	if ohne: return
	if gesagtT < 2.6: _knopf(Vector2(size.x * .5, r.position.y + 44.), gesagt, false)
	var y := (r.end.y + size.y) * .5
	if not fertig: sp.anzeige.tasten(self, [[sp.anzeige.pad("A") if sp.stick else "Space", "faster"], [sp.anzeige.pad("B") if sp.stick else "Esc", "skip"]], Vector2(size.x * .5, y)); return
	if Finger.an: knoepfe = [_knopf(Vector2(size.x * .5 - 190., y), "save this page", true), _knopf(Vector2(size.x * .5 + 190., y), "go on", true)]
	else: sp.anzeige.tasten(self, [[sp.anzeige.pad("Y") if sp.stick else "F", "save this page"], [sp.anzeige.pad("A") if sp.stick else "Space", "go on"]], Vector2(size.x * .5, y)); knoepfe = [Rect2(size.x * .5 - 330., y - 30., 330., 60.), Rect2(size.x * .5 + 10., y - 30., 320., 60.)]
func _knopf(o: Vector2, s: String, rot: bool) -> Rect2:
	var f := Bilder.schrift("wort"); var b := f.get_string_size(Deutsch.t(s), HORIZONTAL_ALIGNMENT_LEFT, -1, 27).x; var r := Rect2(o - Vector2(b * .5 + 28., 29.), Vector2(b + 56., 58.)); Bilder.kasten(self, r, ROT if rot else SCHWARZ, 3., Color(.96, .955, .945), .25); draw_string(f, Vector2(o.x - b * .5, o.y + 10.), Deutsch.t(s), HORIZONTAL_ALIGNMENT_LEFT, -1, 27, Color(.96, .955, .945)); return r
# Tempostriche vom Rand nach innen, immer gleich fuer dasselbe Feld
func _striche(P: PackedVector2Array, saat: int, m: float) -> void:
	var z := RandomNumberGenerator.new(); z.seed = saat * 77 + 5; var c := (P[0] + P[1] + P[2] + P[3]) * .25
	for i in 4:
		for j in 9: var u := z.randf_range(.02, .96); var a := P[i].lerp(P[(i + 1) % 4], u); var b := P[i].lerp(P[(i + 1) % 4], minf(.99, u + z.randf_range(.006, .022))); draw_colored_polygon(PackedVector2Array([a, b, ((a + b) * .5).lerp(c, z.randf_range(.1, .3))]), PAPIER if z.randf() < .55 else SCHWARZ)
func _name(m: float, laut: Font) -> void:
	var P := _ecken(3); var g := 74; var s := Deutsch.t(name_); var br := laut.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, g).x; if br > 780.: g = int(g * 780. / br); br = laut.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, g).x
	var k := 1. + .35 * exp(-frisch * 14.) if not fertig or t < .6 else 1.; var o := P[2] + Vector2(-34., -34.) * m; draw_set_transform(o, 0., Vector2(m, m) * k); var h := g * .74; Bilder.kasten(self, Rect2(-br - 34., -h - 20., br + 48., h + 38.), SCHWARZ, 4., PAPIER, .22); draw_string(laut, Vector2(-br - 12., -2.), s, HORIZONTAL_ALIGNMENT_LEFT, -1, g, PAPIER); draw_rect(Rect2(-br - 20., 24., br * .62, 7.), ROT); draw_set_transform(Vector2.ZERO)
	var q := 150. * m; draw_rect(Rect2(P[1] + Vector2(-q - 26. * m, 22. * m), Vector2(q, q)).grow(5. * m), PAPIER); draw_texture_rect_region(Bilder.hol("zeichen"), Rect2(P[1] + Vector2(-q - 26. * m, 22. * m), Vector2(q, q)), Rect2(0, 24 / 4 * 256, 256, 256), ROT)
