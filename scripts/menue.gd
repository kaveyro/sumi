class_name Menue extends Control
# Pausenmenue als Manga-Seite. Die Knoepfe sind unsichtbar und nur fuer Maus, Tasten und Stick da, gemalt wird alles in _male und _tinte.
const SCHWARZ := Color(.03, .03, .03); const HELL := Color(.96, .955, .945); const OBEN := 366.
const KOPF := {"einst": "SETTINGS", "tasten": "CONTROLS", "hilfen": "ASSISTS", "profil": "PROFILE AND UPDATES", "werke": "THE GRINDING STONE", "blaetter": "LOOSE SHEETS", "kasse": "THE TILL", "schwuere": "THE OATH SCROLL", "netsuke": "THE CORD BOX", "freunde": "THE LOW DOOR", "taten": "THE WALL OF DEEDS", "proben": "TRIALS", "duo": "TWO AT ONCE", "erinnerungen": "THE FOLDING SCREEN", "ring": "THE EMPTY COURT", "aushang": "THE WISH RACK", "tee": "THE RED UMBRELLA", "siegel": "THE SEAL CUTTER", "koop": "TWO PLAYERS"}
var ob := OBEN; var ZEILE := 62.; var seiten := {}; var seite_ := ""; var gemerkt := 0; var sp: Spiel; var eintraege: Array = []; var knopf: Array[Button] = []; var an: Array[float] = []; var seite := ColorRect.new(); var tinte := Control.new(); var text := Control.new(); var t := 0.; var laut := Bilder.schrift("laut"); var wort := Bilder.schrift("wort")

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT); visible = false; seite.material = Bilder.stoff("seite", 0, {"ninja": Bilder.hol("menue"), "rausch": Bilder.hol("rausch")}); tinte.material = Bilder.stoff("tusche2d", 0, {"rausch": Bilder.hol("rausch")})
	for c: Control in [seite, tinte, text]: c.set_anchors_and_offsets_preset(PRESET_FULL_RECT); c.mouse_filter = MOUSE_FILTER_IGNORE; add_child(c)
	tinte.draw.connect(_tinte); text.draw.connect(_male)
# Seite wechseln: Eintrag = [Name, beim Druecken, Wert als Text oder Zahl 0..10, Schritt links/rechts, Erklaerung]
func zeige(n: String, fokus := 0) -> void:
	hoert = ""; seite_ = n; eintraege = seiten[n]; ZEILE = 68. if eintraege.size() < 7 else (55. if eintraege.size() < 9 else (51. if eintraege.size() < 10 else 446. / eintraege.size())); ob = OBEN + (536. if n == "taten" else 0.); if n == "taten": ZEILE = 36.; blatt = 0
	for b in knopf: b.queue_free(); remove_child(b)
	knopf.clear(); an.clear()
	for i in eintraege.size():
		var b := Button.new(); b.flat = true; b.name = _name(i); b.position = Vector2(_x(i), ob + i * ZEILE); b.size = Vector2(760, ZEILE); for s: String in ["normal", "hover", "pressed", "focus", "hover_pressed"]: b.add_theme_stylebox_override(s, StyleBoxEmpty.new())
		b.pressed.connect(_druck.bind(i)); b.mouse_entered.connect(b.grab_focus); add_child(b); knopf.append(b); an.append(0.)
	for i in knopf.size(): var o := knopf[i].get_path_to(knopf[posmod(i - 1, knopf.size())]); var u := knopf[i].get_path_to(knopf[posmod(i + 1, knopf.size())]); knopf[i].focus_neighbor_top = o; knopf[i].focus_neighbor_bottom = u; knopf[i].focus_neighbor_left = NodePath("."); knopf[i].focus_neighbor_right = NodePath(".")
	an[fokus] = 1.; knopf[fokus].grab_focus(); for i in knopf.size(): knopf[i].focus_entered.connect(func() -> void: sp.klang.spiel("blink", Vector3.ZERO, -12.))
func _name(i: int) -> String: return eintraege[i][0] if eintraege[i][0] is String else str((eintraege[i][0] as Callable).call())
func _druck(i: int) -> void: sp.klang.spiel("ting", Vector3.ZERO, -14., 1.2); (eintraege[i][1] as Callable).call()
# Auf eine neue Taste warten: hoert = Handlung
var hoert := ""
func hoere(e: InputEvent) -> void:
	if e.is_action_pressed("pause"): hoert = ""; return
	var x := Tasten.lies(e); if x.is_empty(): return
	if x[0] == 1 and Tasten.STICK.has(hoert): return
	Tasten.lege(hoert, x[0], x[1]); Einst.setze(sp, "tasten", Einst.w["tasten"]); hoert = ""; sp.klang.spiel("ting", Vector3.ZERO, -10., .9)
func bestaetige() -> void: for i in knopf.size(): if knopf[i].has_focus(): _druck(i); return
# Links und rechts verstellen den gewaehlten Regler
func schiebe(d: int) -> bool:
	for i in knopf.size(): if knopf[i].has_focus() and eintraege[i].size() > 3 and (eintraege[i][3] as Callable).is_valid(): (eintraege[i][3] as Callable).call(d); sp.klang.spiel("ting", Vector3.ZERO, -12., 1.2); return true
	return false
func _x(i: int) -> float: return 762. - .16 * (ob + (i + .5) * ZEILE - 540.)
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
func _gaben_ort(k: int) -> Vector2:
	if sp.lauf.gaben.size() > 9: var sp_ := ceili(sp.lauf.gaben.size() / 4.); return Vector2(770. - .16 * ((k / sp_) * 38. + 380.) + (k % sp_) * (size.x - 770.) / sp_, 928. + (k / sp_) * 38.)
	var n := maxi(3, ceili(sp.lauf.gaben.size() / 3.)); return Vector2(790. - .16 * ((k / n) * 50. + 380.) + (k % n) * (size.x - 780.) / n, 938. + (k / n) * 50.)
func _tinte() -> void:
	var z := Lauf.RAST if not sp.vorbei else (24 if sp.lauf.sieg else 11); _glyph(z, Vector2(150. - 900. * _ein(0.), 905), 270. * (1. + .5 * exp(-t * 11.)), HELL, 15.)
	if t < .3: return
	for i in knopf.size():
		if an[i] <= 0.: continue
		var o := Vector2(_x(i) + 6., ob + (i + .5) * ZEILE); tinte.draw_texture_rect_region(Bilder.hol("spritzer"), Rect2(o - Vector2(110, 90), Vector2(220, 180)), Rect2(512, 0, 512, 512), Color(.8, .02, .04, an[i]))
	if seite_ != "pause": return
	var k := 0; if not sp.lauf.gaben.is_empty(): Bilder.kasten(tinte, Rect2(694. + 1300. * _ein(.14), 906, size.x - 728., 162), HELL, 3., SCHWARZ, .16)
	for id: String in sp.lauf.gaben: _glyph(Lauf.bild(id), _gaben_ort(k) + Vector2(18, 0), 42. if sp.lauf.gaben.size() < 10 else 30., SCHWARZ); k += 1
func _kasten_text(o: Vector2, s: String, g: int, f: Font, grund: Color, farbe: Color) -> float: var b := f.get_string_size(Deutsch.t(s), HORIZONTAL_ALIGNMENT_LEFT, -1, g).x; Bilder.kasten(text, Rect2(o + Vector2(-16, -g * 1.08), Vector2(b + 32, g * 1.45)), grund, 4., HELL if grund == SCHWARZ else SCHWARZ); text.draw_string(f, o, Deutsch.t(s), HORIZONTAL_ALIGNMENT_LEFT, -1, g, farbe); return b + 32.
# Wo der Wert hinter dem Namen beginnt und wie gross er ist
func wertplatz(name_: String, g: int, w: String) -> Vector2:
	var ab := 48. + laut.get_string_size(Deutsch.t(name_), HORIZONTAL_ALIGNMENT_LEFT, -1, g).x + 26.; var vg := 28 if ZEILE > 40. else 25; while vg > 17 and ab + Knopf.satzbreite(wort, w, vg) > 708.: vg -= 1
	return Vector2(maxf(ab, 680. - Knopf.satzbreite(wort, w, vg)), vg)
func _male() -> void:
	var L := sp.lauf; var hoch := -500. * _ein(.05); var kopf: String = KOPF[seite_] if seite_ != "pause" else (Erinnerung.ALLE[L.gedenkt][0] as String).to_upper() if L.modus == "erinnerung" else ("PRACTICE  -  " + str({Lauf.MITTE: "THE HERON", Lauf.TOR1: "THE GATEKEEPER"}.get(sp.uebungRaum, ["THE DROWNED BELL", "THE PALE TWIN", "THE PUPPETEER", "THE ARCHIVIST", "THE FACELESS REGENT", "THE FERRYMAN"][sp.uebungWeg])) if sp.uebung and L.modus != "ring" else "THE EMPTY COURT" if L.modus == "ring" else str(L.paar.daten()["titel"]) if L.paar != null else ("ROOM %d" % maxi(L.stufe, 1) if L.modus != "werk" else "BETWEEN RUNS") + "  -  " + (Lauf.RAEUME[L.raum][1] as String).to_upper()); _kasten_text(Vector2(790, 268 + hoch), kopf, 27, laut, SCHWARZ, HELL)
	if seite_ == "kasse": _kasten_text(Vector2(784, 314 + hoch), "%d mon. All you bring home goes in, half if you fall." % Ausbau.kasse, 21, wort, HELL, SCHWARZ)
	if seite_ in ["werke", "blaetter"]: _kasten_text(Vector2(784, 314 + hoch), "%d pigment. Every run brings some, every deed eight." % Werk.pigment, 21, wort, HELL, SCHWARZ)
	if seite_ == "aushang": _kasten_text(Vector2(784, 314 + hoch), "%d pigment. Wishes count on every run down the road." % Werk.pigment, 21, wort, HELL, SCHWARZ)
	if seite_ == "tee": _kasten_text(Vector2(784, 314 + hoch), "%d pigment. One cup per run, drunk before the first room." % Werk.pigment, 21, wort, HELL, SCHWARZ)
	if seite_ == "siegel": _kasten_text(Vector2(784, 314 + hoch), "Stamped under the circle on the studio floor.", 21, wort, HELL, SCHWARZ)
	if seite_ == "schwuere": _kasten_text(Vector2(784, 314 + hoch), "%d sworn     pigment x %.1f%s" % [Werk.schwur.size(), Werk.faktor(), "     most in a victory: %d" % Werk.beste["schwur"] if int(Werk.beste["schwur"]) > 0 else ""], 21, wort, HELL, SCHWARZ)
	if seite_ == "freunde": _kasten_text(Vector2(784, 314 + hoch), "One companion per run. Call once in every room.", 21, wort, HELL, SCHWARZ)
	if seite_ == "netsuke": _kasten_text(Vector2(784, 314 + hoch), "One charm per run. It grows while you wear it.", 21, wort, HELL, SCHWARZ)
	if seite_ == "taten": _taten(hoch)
	if seite_ == "pause": _kasten_text(Vector2(784, 314 + hoch), "%d slain     best chain %d     runs %d, won %d" % [sp.getoetet_n, sp.besteKombo, L.rekord["laeufe"], L.rekord["siege"]], 21, wort, HELL, SCHWARZ)
	for i in knopf.size():
		var a := an[i]; var o := Vector2(_x(i) + 1500. * _ein(.1 + i * .018), ob + i * ZEILE); var s: String = _name(i).to_upper(); var g := 40 if ZEILE > 60. else (36 if ZEILE > 54. else (33 if ZEILE > 42. else (30 if ZEILE > 38. else 25))); var mi := ZEILE * .5 + g * .36
		if a > 0.:
			Bilder.kasten(text, Rect2(o + Vector2(4, 4), Vector2(720. * (1. - pow(1. - a, 3.)), ZEILE - 8.)), SCHWARZ, 5., HELL, .3)
			if a > .1: for k in 4: var y := o.y + 14. + k * 11.; text.draw_colored_polygon(PackedVector2Array([Vector2(o.x + 742. * a - k * 4., y), Vector2(o.x + (800. + 46. * [1., 2.2, .6, 1.5][k]) * a, y + 2.), Vector2(o.x + 741. * a - k * 4., y + 5.)]), Color(SCHWARZ, a))
		text.draw_string(laut, o + Vector2(34. + 14. * a, mi), Deutsch.t(s), HORIZONTAL_ALIGNMENT_LEFT, -1, g, HELL if a > .5 else SCHWARZ)
		if eintraege[i].size() > 2 and (eintraege[i][2] as Callable).is_valid():
			var w: Variant = (eintraege[i][2] as Callable).call(); var f := HELL if a > .5 else SCHWARZ
			if w is int:
				for k in 10: var hk := 10. + k * 2.; var q := o + Vector2(470. + k * 21., ZEILE * .5 + 14.); Bilder.kasten(text, Rect2(q - Vector2(0, hk), Vector2(13, hk)), f if k < int(w) else Color(f, .22))
			elif str(w).contains("\t"): var T := str(w).split("\t"); var vg := 25; Knopf.satz(text, wort, o + Vector2(590. - Knopf.satzbreite(wort, T[0], vg), mi - 1.), T[0], vg, f); Knopf.satz(text, wort, o + Vector2(650. - Knopf.satzbreite(wort, T[1], vg) * .5, mi - 1.), T[1], vg, f)
			else:      # der Wert steht rechts, rueckt aber nie in den Namen: erst weicht er aus, dann wird er kleiner
				var R := wertplatz(s, g, str(w)); Knopf.satz(text, wort, o + Vector2(R.x, mi - 2.), str(w), int(R.y), f)
	var tief := 400. * _ein(.14)
	if seite_ != "pause":
		var hilfe := ("Left / right  change          " if seite_ in ["einst", "schwuere", "hilfen", "ring"] else "") + "Enter  choose          Esc  back" if not sp.stick else ("{D-pad side}  change          " if seite_ in ["einst", "schwuere", "hilfen", "ring"] else "") + "{%s}  choose          {%s}  back" % [sp.anzeige.pad("A"), sp.anzeige.pad("B")]
		# Erklaerung und Tasten auf hellem Grund, auf dem Punktraster waeren sie kaum zu lesen
		var was := ""; for i in knopf.size(): if knopf[i].has_focus() and seite_ != "taten": was = eintraege[i][4] if eintraege[i][4] is String else str((eintraege[i][4] as Callable).call())
		if hoert != "": was = "Press it now.  Esc keeps the old one."
		if was != "":
			var E := erklaerung(was); var gr: int = E[1]; var Z: Array = E[0]; var b := 0.; for z: String in Z: b = maxf(b, wort.get_string_size(z, HORIZONTAL_ALIGNMENT_LEFT, -1, gr).x)
			var y := (936. if Z.size() == 1 else 945. - gr * 1.22) + tief; Bilder.kasten(text, Rect2(Vector2(746, y - gr * (1.24 if Z.size() == 1 else 1.08)), Vector2(b + 52., gr * (1.76 if Z.size() == 1 else 2.7))), HELL, 4., SCHWARZ)
			for k in Z.size(): text.draw_string(wort, Vector2(772, y + gr * 1.22 * k), Z[k], HORIZONTAL_ALIGNMENT_LEFT, -1, gr, SCHWARZ)
		Bilder.kasten(text, Rect2(Vector2(736, 976 + tief), Vector2(Knopf.satzbreite(wort, hilfe, 27) + 48., 52)), HELL, 3., SCHWARZ); Knopf.satz(text, wort, Vector2(760, 1012 + tief), hilfe, 27, SCHWARZ); return
	_kasten_text(Vector2(776, 896 + tief), "GIFTS", 25, laut, SCHWARZ, HELL)
	if L.gaben.is_empty(): text.draw_string(wort, Vector2(752, 962 + tief), Deutsch.t("None yet. Clear the room to earn one."), HORIZONTAL_ALIGNMENT_LEFT, -1, 25, Color(.2, .2, .2))
	var k := 0
	for id: String in L.gaben:
		var o := _gaben_ort(k) + Vector2(46, 9. + tief); var n: String = Lauf.GABEN[id][1]; if L.gaben.size() > 9: text.draw_string(wort, o + Vector2(-8, -3), Deutsch.t(n + ("" if int(Lauf.GABEN[id][2]) < 2 else " " + Lauf.roem(L.hat(id)))), HORIZONTAL_ALIGNMENT_LEFT, -1, 19, SCHWARZ); k += 1; continue
		text.draw_string(wort, o, Deutsch.t(n), HORIZONTAL_ALIGNMENT_LEFT, -1, 25, SCHWARZ); var b := wort.get_string_size(Deutsch.t(n), HORIZONTAL_ALIGNMENT_LEFT, -1, 25).x
		for j in int(Lauf.GABEN[id][2]): if int(Lauf.GABEN[id][2]) > 1: Bilder.raute(text, o + Vector2(b + 20. + j * 20., -8), 8., j < L.hat(id))
		k += 1
# Erklaerung in einer Zeile, wenn sie gut lesbar hineinpasst, sonst in zwei. Was dabei herauskommt: [Zeilen, Schriftgroesse]
func erklaerung(was: String) -> Array:
	var s := Deutsch.t(was); var platz := size.x - 830.; var br := func(z: String, g: int) -> float: return wort.get_string_size(z, HORIZONTAL_ALIGNMENT_LEFT, -1, g).x
	var gr := Bilder.g(34.); while gr > 26 and br.call(s, gr) > platz: gr -= 1
	if br.call(s, gr) <= platz: return [[s], gr]
	gr = 30
	while true:
		var Z := [""]; for w: String in s.split(" ", false): var z: String = (Z[-1] + " " + w).strip_edges(); if br.call(z, gr) > platz and Z[-1] != "": Z.append(w)
		else: Z[-1] = z
		if Z.size() < 3 or gr <= 18: return [Z, gr]
		gr -= 1
	return []
# Alle Taten in zwei Spalten, geschaffte mit gefuellter Raute
var blatt := 0
func blaetter() -> int: return ceili(Werk.TATEN.size() / 24.)
func _taten(hoch: float) -> void:
	_kasten_text(Vector2(784, 314 + hoch), "%d of %d done     eight pigment each" % [Werk.taten.size(), Werk.TATEN.size()], 21, wort, HELL, SCHWARZ); var i := 0; text.draw_colored_polygon(PackedVector2Array([Vector2(760. + 900. * _ein(.1), OBEN - 8.), Vector2(size.x, OBEN - 8.), Vector2(size.x, OBEN + 536.), Vector2(690. + 900. * _ein(.1), OBEN + 536.)]), HELL)
	for x: String in Werk.TATEN.keys().slice(blatt * 24, blatt * 24 + 24):
		var z := i % 12; var y := OBEN + 12. + z * 44.5; var o := Vector2(782. - .16 * (y - 540.) + (i / 12) * 560. + 900. * _ein(.1 + z * .015), y); var da := Werk.taten.has(x); Bilder.raute(text, o, 11., da, SCHWARZ, HELL); text.draw_string(laut, o + Vector2(24, 4), Deutsch.t((Werk.TATEN[x][0] as String).to_upper()), HORIZONTAL_ALIGNMENT_LEFT, -1, 24, SCHWARZ if da else Color(.2, .2, .2)); var tg := 21; while tg > 15 and wort.get_string_size(Deutsch.t(Werk.TATEN[x][1]), HORIZONTAL_ALIGNMENT_LEFT, -1, tg).x > 524.: tg -= 1
		text.draw_string(wort, o + Vector2(24, 24), Deutsch.t(Werk.TATEN[x][1]), HORIZONTAL_ALIGNMENT_LEFT, -1, tg, SCHWARZ if da else Color(.2, .2, .2)); i += 1
