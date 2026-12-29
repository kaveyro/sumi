class_name Menue extends Control
# Pausenmenue als Manga-Seite. Die Knoepfe sind unsichtbar und nur fuer Maus, Tasten und Stick da, gemalt wird alles in _male und _tinte.
const SCHWARZ := Color(.03, .03, .03); const HELL := Color(.96, .955, .945); const OBEN := 366.
var ZEILE := 62.; var seiten := {}; var seite_ := ""; var gemerkt := 0; var sp: Spiel; var eintraege: Array = []; var knopf: Array[Button] = []; var an: Array[float] = []; var seite := ColorRect.new(); var tinte := Control.new(); var text := Control.new(); var t := 0.; var laut := Bilder.schrift("laut"); var wort := Bilder.schrift("wort")

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT); visible = false; seite.material = Bilder.stoff("seite", 0, {"ninja": Bilder.hol("menue"), "rausch": Bilder.hol("rausch")}); tinte.material = Bilder.stoff("tusche2d", 0, {"rausch": Bilder.hol("rausch")})
	for c: Control in [seite, tinte, text]: c.set_anchors_and_offsets_preset(PRESET_FULL_RECT); c.mouse_filter = MOUSE_FILTER_IGNORE; add_child(c)
	tinte.draw.connect(_tinte); text.draw.connect(_male)
# Seite wechseln: Eintrag = [Name, beim Druecken, Wert als Text oder Zahl 0..10, Schritt links/rechts, Erklaerung]
func zeige(n: String, fokus := 0) -> void:
	seite_ = n; eintraege = seiten[n]; ZEILE = 68. if eintraege.size() < 7 else (58. if eintraege.size() < 9 else 51.)
	for b in knopf: b.queue_free(); remove_child(b)
	knopf.clear(); an.clear()
	for i in eintraege.size():
		var b := Button.new(); b.flat = true; b.name = eintraege[i][0]; b.position = Vector2(_x(i), OBEN + i * ZEILE); b.size = Vector2(760, ZEILE); for s: String in ["normal", "hover", "pressed", "focus", "hover_pressed"]: b.add_theme_stylebox_override(s, StyleBoxEmpty.new())
		b.pressed.connect(_druck.bind(i)); b.mouse_entered.connect(b.grab_focus); add_child(b); knopf.append(b); an.append(0.)
	for i in knopf.size(): var o := knopf[i].get_path_to(knopf[posmod(i - 1, knopf.size())]); var u := knopf[i].get_path_to(knopf[posmod(i + 1, knopf.size())]); knopf[i].focus_neighbor_top = o; knopf[i].focus_neighbor_bottom = u; knopf[i].focus_neighbor_left = NodePath("."); knopf[i].focus_neighbor_right = NodePath(".")
	an[fokus] = 1.; knopf[fokus].grab_focus(); for i in knopf.size(): knopf[i].focus_entered.connect(func() -> void: sp.klang.spiel("blink", Vector3.ZERO, -12.))
func _druck(i: int) -> void: sp.klang.spiel("ting", Vector3.ZERO, -14., 1.2); (eintraege[i][1] as Callable).call()
func bestaetige() -> void: for i in knopf.size(): if knopf[i].has_focus(): _druck(i); return
# Links und rechts verstellen den gewaehlten Regler
func schiebe(d: int) -> bool:
	for i in knopf.size(): if knopf[i].has_focus() and eintraege[i].size() > 3 and (eintraege[i][3] as Callable).is_valid(): (eintraege[i][3] as Callable).call(d); sp.klang.spiel("ting", Vector3.ZERO, -12., 1.2); return true
	return false
func _x(i: int) -> float: return 762. - .16 * (OBEN + (i + .5) * ZEILE - 540.)
func auf(n := "pause") -> void:
	visible = true; t = 0.; zeige(n); var p := sp.kam.unproject_position(sp.ninja.global_position + Vector3(0, .9, 0)) / size; (seite.material as ShaderMaterial).set_shader_parameter("mitte", p.clamp(Vector2(.3, .16), Vector2(.7, .84)))
func _process(dt: float) -> void:
	if not visible: return
	var e := minf(dt / maxf(Engine.time_scale, .001), .05); t += e; var m := seite.material as ShaderMaterial; m.set_shader_parameter("mass", size); m.set_shader_parameter("auf", t); m.set_shader_parameter("t", t)
	for i in knopf.size(): an[i] = move_toward(an[i], 1. if knopf[i].has_focus() else 0., e * 9.)
	tinte.queue_redraw(); text.queue_redraw()
func _ein(ab: float) -> float: return pow(1. - clampf((t - ab) / .2, 0., 1.), 3.)

func _glyph(i: int, o: Vector2, g: float, f: Color, saum := 0.) -> void:
	var b := Bilder.hol("zeichen"); var r := Rect2((i % 4) * 256, (i / 4) * 256, 256, 256)
	if saum > 0.: for d in 16: tinte.draw_texture_rect_region(b, Rect2(o + Vector2.from_angle(d * TAU / 16.) * saum - Vector2(g, g) * .5, Vector2(g, g)), r, SCHWARZ)
	tinte.draw_texture_rect_region(b, Rect2(o - Vector2(g, g) * .5, Vector2(g, g)), r, f)
func _gaben_ort(k: int) -> Vector2: var n := maxi(3, ceili(sp.lauf.gaben.size() / 3.)); return Vector2(790. - .16 * ((k / n) * 50. + 380.) + (k % n) * (size.x - 780.) / n, 938. + (k / n) * 50.)
func _tinte() -> void:
	var z := Lauf.RAST if not sp.vorbei else (24 if sp.lauf.sieg else 11); _glyph(z, Vector2(150. - 900. * _ein(0.), 905), 270. * (1. + .5 * exp(-t * 11.)), HELL, 15.)
	if t < .3: return
	for i in knopf.size():
		if an[i] <= 0.: continue
		var o := Vector2(_x(i) + 6., OBEN + (i + .5) * ZEILE); tinte.draw_texture_rect_region(Bilder.hol("spritzer"), Rect2(o - Vector2(110, 90), Vector2(220, 180)), Rect2(512, 0, 512, 512), Color(.8, .02, .04, an[i]))
	if seite_ == "einst": return
	var k := 0
	for id: String in sp.lauf.gaben: _glyph(Lauf.GABEN[id][0], _gaben_ort(k) + Vector2(18, 0), 42., SCHWARZ); k += 1
func _kasten_text(o: Vector2, s: String, g: int, f: Font, grund: Color, farbe: Color) -> float: var b := f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, g).x; Bilder.kasten(text, Rect2(o + Vector2(-16, -g * 1.08), Vector2(b + 32, g * 1.45)), grund, 4., HELL if grund == SCHWARZ else SCHWARZ); text.draw_string(f, o, s, HORIZONTAL_ALIGNMENT_LEFT, -1, g, farbe); return b + 32.
func _male() -> void:
	var L := sp.lauf; var hoch := -500. * _ein(.05); var kopf := "SETTINGS" if seite_ == "einst" else ("PRACTICE  -  " + ("THE GATEKEEPER" if sp.uebungRaum == Lauf.LAENGE else "THE HERON") if sp.uebung else ("ROOM %d OF %d" % [L.stufe, Lauf.LAENGE]) + "  -  " + (Lauf.RAEUME[L.raum][1] as String).to_upper()); _kasten_text(Vector2(790, 268 + hoch), kopf, 27, laut, SCHWARZ, HELL)
	if seite_ != "einst": _kasten_text(Vector2(784, 314 + hoch), "%d slain     best chain %d     runs %d, won %d" % [sp.getoetet_n, sp.besteKombo, L.rekord["laeufe"], L.rekord["siege"]], 21, wort, HELL, SCHWARZ)
	for i in knopf.size():
		var a := an[i]; var o := Vector2(_x(i) + 1500. * _ein(.1 + i * .018), OBEN + i * ZEILE); var s: String = (eintraege[i][0] as String).to_upper(); var g := 40 if ZEILE > 60. else (36 if ZEILE > 55. else 33); var mi := ZEILE * .5 + g * .36
		if a > 0.:
			Bilder.kasten(text, Rect2(o + Vector2(4, 4), Vector2(720. * (1. - pow(1. - a, 3.)), ZEILE - 8.)), SCHWARZ, 5., HELL, .3)
			if a > .1: for k in 4: var y := o.y + 14. + k * 11.; text.draw_colored_polygon(PackedVector2Array([Vector2(o.x + 742. * a - k * 4., y), Vector2(o.x + (800. + 46. * [1., 2.2, .6, 1.5][k]) * a, y + 2.), Vector2(o.x + 741. * a - k * 4., y + 5.)]), Color(SCHWARZ, a))
		text.draw_string(laut, o + Vector2(34. + 14. * a, mi), s, HORIZONTAL_ALIGNMENT_LEFT, -1, g, HELL if a > .5 else SCHWARZ)
		if eintraege[i].size() > 2 and (eintraege[i][2] as Callable).is_valid():
			var w: Variant = (eintraege[i][2] as Callable).call(); var f := HELL if a > .5 else Color(.2, .2, .2)
			if w is int:
				for k in 10: var hk := 10. + k * 2.; var q := o + Vector2(470. + k * 21., ZEILE * .5 + 14.); Bilder.kasten(text, Rect2(q - Vector2(0, hk), Vector2(13, hk)), f if k < int(w) else Color(f, .22))
			else: text.draw_string(wort, o + Vector2(330, mi - 2.), str(w), HORIZONTAL_ALIGNMENT_RIGHT, 350, 28, f)
	var tief := 400. * _ein(.14)
	if seite_ == "einst":
		for i in knopf.size(): if knopf[i].has_focus(): text.draw_string(wort, Vector2(752, 926 + tief), eintraege[i][4], HORIZONTAL_ALIGNMENT_LEFT, -1, 28, SCHWARZ)
		text.draw_string(wort, Vector2(744, 978 + tief), "Left / right  change          Enter  choose          Esc  back" if not sp.stick else "D-pad  change          %s  choose          %s  back" % [sp.anzeige.pad("A"), sp.anzeige.pad("B")], HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color(.35, .35, .35)); return
	_kasten_text(Vector2(776, 896 + tief), "GIFTS", 25, laut, SCHWARZ, HELL)
	if L.gaben.is_empty(): text.draw_string(wort, Vector2(752, 962 + tief), "None yet. Clear the room to earn one.", HORIZONTAL_ALIGNMENT_LEFT, -1, 25, Color(.2, .2, .2))
	var k := 0
	for id: String in L.gaben:
		var o := _gaben_ort(k) + Vector2(46, 9. + tief); var n: String = Lauf.GABEN[id][1]; text.draw_string(wort, o, n, HORIZONTAL_ALIGNMENT_LEFT, -1, 25, SCHWARZ); var b := wort.get_string_size(n, HORIZONTAL_ALIGNMENT_LEFT, -1, 25).x
		for j in int(Lauf.GABEN[id][2]): if int(Lauf.GABEN[id][2]) > 1: Bilder.raute(text, o + Vector2(b + 20. + j * 20., -8), 8., j < L.hat(id))
		k += 1
