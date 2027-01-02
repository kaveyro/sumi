class_name Titel extends Control
# Titelbild: der Hof lebt weiter, die Kamera steht tief, der Schriftzug malt sich selbst. Maus, Tasten oder Stick waehlen einen Eintrag.
const SCHWARZ := Color(.03, .03, .03); const HELL := Color(.96, .955, .945); const ROT := Color(.8, .02, .04); const LINKS := 150.; const OBEN := 612.
var sp: Spiel; var t := 0.; var weg := -1.; var offen := false; var wahl := 0; var an: Array[float] = []; var eintraege: Array = []; var zug := TextureRect.new(); var saum := TextureRect.new(); var tinte := Control.new(); var angebot := Angebot.new(); var neues := Neues.new(); var schild := Rect2(); var text := Control.new(); var laut := Bilder.schrift("laut"); var wort := Bilder.schrift("wort"); var maus := Vector2.ZERO; var danach := Callable(); var stickT := 0.

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_IGNORE; visible = false; tinte.material = Bilder.stoff("tusche2d", 0, {"rausch": Bilder.hol("rausch")})
	for z: TextureRect in [saum, zug]: z.texture = Bilder.hol("titel"); z.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; z.material = Bilder.stoff("schriftzug", 0, {"rausch": Bilder.hol("rausch"), "saum": 1. if z == saum else 0., "ton": Vector3(.955, .95, .94) if z == saum else Vector3(.02, .02, .02)}); z.mouse_filter = MOUSE_FILTER_IGNORE
	for c: Control in [tinte, text]: c.set_anchors_and_offsets_preset(PRESET_FULL_RECT); c.mouse_filter = MOUSE_FILTER_IGNORE
	for c: Control in [saum, tinte, zug, text]: add_child(c)
	angebot.sp = sp; add_child(angebot); neues.sp = sp; add_child(neues)
	tinte.draw.connect(_tinte); text.draw.connect(_male); fest_ = [["Begin", "The studio, then the road", func() -> void: sp.anfang()], ["Straight In", "Skip the studio, take the road", func() -> void: sp.beginne(false)], ["Two Players", "One is the ninja, one the shadow", Callable()], ["Trials", "Daily scroll, masters, practice", Callable()], ["Settings", "Sound, screen and motion", Callable()], ["Quit", "Leave the road", func() -> void: get_tree().quit()]]; if OS.has_feature("web"): fest_.pop_back()
	if sp.argumente.has("nurtitel"): fest_.clear()      # Titelbild der Webseite und der README
	_liste()
# Liegt ein angefangener Lauf bereit, steht er ganz oben
var fest_: Array = []
func _liste() -> void:
	eintraege = fest_.duplicate(); var m := Fortgang.juengster(); if m != "-" and not fest_.is_empty(): eintraege.push_front(["Continue", ("" if m == "" else str(Fortgang.ARTEN[m]) + ": ") + Fortgang.zeile(m), func() -> void: sp.setze_fort(m)])
	an.clear(); for i in eintraege.size(): an.append(0.)
var regung := 0      # die erste Meldung ist oft nur der ruhende Zeiger, etwa nach der Startseite im Browser
func auf() -> void: regung = 0; offen = true; visible = true; t = 0.; weg = -1.; wahl = 0; _liste(); maus = get_local_mouse_position()
func zu() -> void: offen = false; visible = false; angebot.offen = false; angebot.visible = false; neues.offen = false; neues.visible = false
func nimm(i: int) -> void:
	if weg >= 0. or t < .5: return
	wahl = i
	if eintraege[i][0] in ["Trials", "Settings", "Two Players"]: sp.klang.spiel("zieh", Vector3.ZERO, -8.); sp.anzeige.menue(true, {"Settings": "einst", "Trials": "proben"}.get(eintraege[i][0], "koop")); return
	if eintraege[i].size() > 3: sp.klang.spiel("ting", Vector3.ZERO, -8.); (eintraege[i][2] as Callable).call(); return
	weg = 0.; danach = eintraege[i][2]; sp.klang.spiel("iai", Vector3.ZERO, -2.); sp.klang.spiel("gong", Vector3.ZERO, -8.); danach.call()
# Liegt eine neue Fassung bereit, steht sie als letzter Eintrag da
func frische() -> void:
	var F := sp.frisch; var da := F.zustand in [Auffrischung.NEU, Auffrischung.LAEDT, Auffrischung.BEREIT] or (F.zustand == Auffrischung.FEHLER and F.adresse != ""); var hat: bool = not eintraege.is_empty() and (eintraege[-1] as Array).size() > 3
	if da and not hat: eintraege.append(["", "", func() -> void: angebot.auf(), true]); an.append(0.)
	elif hat and not da: eintraege.pop_back(); an.pop_back(); wahl = mini(wahl, eintraege.size() - 1)
	if da: eintraege[-1][0] = "Update to %s" % F.neu if F.zustand == Auffrischung.NEU else ("Update failed: " + F.grund if F.zustand == Auffrischung.FEHLER else F.satz())
func _rueck(d: int) -> void: wahl = posmod(wahl + d, eintraege.size()); sp.klang.spiel("blink", Vector3.ZERO, -10.)
func _feld(i: int) -> Rect2: return Rect2(LINKS - 30., _oben() + i * _hoch(), 700., _hoch())
func _hoch() -> float: return minf(74., 444. / maxf(eintraege.size(), 1.))      # bis sechs Eintraege passen, mehr ruecken zusammen
func _oben() -> float: return size.y - (1080. - OBEN) 
func ereignis(e: InputEvent) -> void:
	if weg >= 0.: return
	if angebot.offen: angebot.ereignis(e); return
	if neues.offen: neues.ereignis(e); return
	if t > .5 and ((e is InputEventKey and e.is_pressed() and not e.is_echo() and (e as InputEventKey).physical_keycode == KEY_N) or (e is InputEventJoypadButton and e.is_pressed() and (e as InputEventJoypadButton).button_index == JOY_BUTTON_Y) or (e is InputEventMouseButton and e.is_pressed() and (e as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT and schild.has_point((e as InputEventMouseButton).position))): neues.auf(); return
	if e.is_action_pressed("vor") and stickT <= 0.: _rueck(-1); stickT = .16
	elif e.is_action_pressed("zurueck") and stickT <= 0.: _rueck(1); stickT = .16
	elif e is InputEventJoypadButton and e.is_pressed() and (e as InputEventJoypadButton).button_index in [JOY_BUTTON_DPAD_UP, JOY_BUTTON_DPAD_DOWN]: _rueck(-1 if (e as InputEventJoypadButton).button_index == JOY_BUTTON_DPAD_UP else 1)
	elif e is InputEventMouseButton and e.is_pressed() and (e as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		for i in eintraege.size(): if _feld(i).has_point((e as InputEventMouseButton).position): nimm(i)
	elif (e is InputEventKey and e.is_pressed() and not e.is_echo() and (e as InputEventKey).physical_keycode in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE, KEY_J]) or (e is InputEventJoypadButton and e.is_pressed() and (e as InputEventJoypadButton).button_index in [JOY_BUTTON_A, JOY_BUTTON_X, JOY_BUTTON_START]): nimm(wahl)
func _process(dt: float) -> void:
	if not visible: return
	var e := minf(dt / maxf(Engine.time_scale, .001), .05); t += e; stickT -= e; if weg >= 0.: weg += e * 2.4; if weg > 1.: zu(); return
	if offen and weg < 0. and not angebot.offen and not neues.offen and not sp.stick and not get_tree().paused: var p := get_local_mouse_position(); if p.distance_to(maus) > 2.: maus = p; regung += 1; if regung > 1: for i in eintraege.size(): if _feld(i).has_point(p) and wahl != i: wahl = i; sp.klang.spiel("blink", Vector3.ZERO, -12.)
	if weg < 0.: frische()
	if offen and weg < 0. and t > 2.3 and not angebot.gefragt and not neues.offen and not get_tree().paused and sp.frisch.zustand == Auffrischung.NEU: angebot.auf()      # einmal je Start, sobald der Schriftzug steht
	elif offen and weg < 0. and t > 2.3 and not angebot.offen and not neues.offen and not get_tree().paused and not sp.pruefung and Neues.ungelesen():      # nach einem Update einmal von selbst, beim allerersten Start nicht
		if int(sp.lauf.rekord["laeufe"]) > 0: neues.auf()
		else: Einst.setze(sp, "gesehen", str(Neues.ALLE[0][0]))
	for i in an.size(): an[i] = move_toward(an[i], 1. if i == wahl else 0., e * 9.)
	for z: TextureRect in [saum, zug]: var m := z.material as ShaderMaterial; m.set_shader_parameter("t", clampf((t - .5) / 1.5, 0., 1.)); m.set_shader_parameter("weg", clampf(weg, 0., 1.)); z.position = Vector2(LINKS - 62., size.y * .165); z.size = Vector2(1154, 355)
	tinte.queue_redraw(); text.queue_redraw()
func _ein(ab: float) -> float: return pow(1. - clampf((t - ab) / .25, 0., 1.), 3.) + (pow(clampf(weg, 0., 1.), 2.))
func _tinte() -> void:
	var a := smoothstep(1.95, 2.02, t) * (1. - clampf(weg * 2., 0., 1.)); var s := 1. + .7 * exp(-maxf(t - 1.95, 0.) * 16.)
	if a > 0.: var o := Vector2(LINKS + 1082., size.y * .165 + 262.); tinte.draw_set_transform(o, .07, Vector2(s, s)); tinte.draw_rect(Rect2(-55, -61, 110, 122), Color(HELL, a)); tinte.draw_rect(Rect2(-50, -56, 100, 112), Color(ROT, a)); tinte.draw_texture_rect_region(Bilder.hol("zeichen"), Rect2(-43, -46, 86, 92), Rect2(256, 7 * 256, 256, 256), Color(HELL, a)); tinte.draw_set_transform(Vector2.ZERO)
	for i in an.size(): if an[i] > 0. and t > 1.2 and weg < 0.: tinte.draw_texture_rect_region(Bilder.hol("spritzer"), Rect2(Vector2(LINKS - 34., _oben() + (i + .5) * _hoch()) - Vector2(120, 95), Vector2(240, 190)), Rect2(512, 0, 512, 512), Color(ROT, an[i]))
func _male() -> void:
	var uz := Deutsch.t("A ninja, a brush of blood, fourteen gates"); var ux := LINKS + 6. - 900. * _ein(1.7); Bilder.kasten(text, Rect2(ux - 18., size.y * .165 + 378., maxf(560., wort.get_string_size(uz, HORIZONTAL_ALIGNMENT_LEFT, -1, 26).x + 56.), 44.), SCHWARZ, 4., HELL); text.draw_string(wort, Vector2(ux + 6., size.y * .165 + 409.), uz, HORIZONTAL_ALIGNMENT_LEFT, -1, 26, HELL)
	for i in eintraege.size():
		var a := an[i]; var o := Vector2(LINKS - 1100. * _ein(1.2 + i * .06), _oben() + i * _hoch()); var s: String = (eintraege[i][0] as String).to_upper(); var b := laut.get_string_size(Deutsch.t(s), HORIZONTAL_ALIGNMENT_LEFT, -1, 46).x
		if a > 0.:
			var u := 1. - pow(1. - a, 3.); Bilder.kasten(text, Rect2(o + Vector2(-4, 6), Vector2((b + 74.) * u, _hoch() - 12.)), SCHWARZ, 5., HELL, .3)
			if u > .1: for k in 4: var y := o.y + 17. + k * 12.; var x := o.x + (b + 78.) * u - k * 4.; text.draw_colored_polygon(PackedVector2Array([Vector2(x, y), Vector2(x + 60. * [1., 2.2, .6, 1.5][k] * u, y + 2.), Vector2(x - 1., y + 5.)]), Color(SCHWARZ, a))
		var p := o + Vector2(22. + 14. * a, 54. - (74. - _hoch()) * .5)
		if eintraege[i][0] == "Continue": var z: String = eintraege[i][1]; var zb := wort.get_string_size(Deutsch.t(z), HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x; var zo := o + Vector2(b + 100., 14.); Bilder.kasten(text, Rect2(zo, Vector2(zb + 32., 42.)), HELL, 3., SCHWARZ); text.draw_string(wort, zo + Vector2(16., 29.), Deutsch.t(z), HORIZONTAL_ALIGNMENT_LEFT, -1, 24, SCHWARZ)
		if a < 1.: text.draw_string_outline(laut, p, Deutsch.t(s), HORIZONTAL_ALIGNMENT_LEFT, -1, 46, 14, Color(HELL, 1. - a))
		text.draw_string(laut, p, Deutsch.t(s), HORIZONTAL_ALIGNMENT_LEFT, -1, 46, HELL if a > .5 else SCHWARZ)
	_bilanz(); if fest_.is_empty(): return
	# Darueber das Schild fuer die Aenderungen, mit rotem Punkt, solange sie keiner gelesen hat
	var ns := Deutsch.t("What's new in %s" % Neues.ALLE[0][0]); var nt: String = sp.anzeige.pad("Y") if sp.stick else "N"; var nb := wort.get_string_size(ns, HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x; var zb := Knopf.breite(nt, 15.) if sp.stick else laut.get_string_size(nt, HORIZONTAL_ALIGNMENT_LEFT, -1, 26).x; nb += zb - 20.      # das Zeichen davor ist je nach Geraet verschieden breit
	schild = Rect2(size.x - 52. - nb - 84. + 900. * _ein(1.7), size.y - (172. if int(sp.lauf.rekord["laeufe"]) > 0 else 86.), nb + 84., 44.)
	var drauf := schild.has_point(maus) and not sp.stick; Bilder.kasten(text, schild, SCHWARZ if drauf else HELL, 3., HELL if drauf else SCHWARZ, .2); text.draw_string(wort, schild.position + Vector2(36. + zb, 31.), ns, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, HELL if drauf else SCHWARZ)
	if sp.stick: Knopf.male(text, nt, schild.position + Vector2(20. + zb * .5, 22.), 15.)
	else: text.draw_string(laut, schild.position + Vector2(18., 32.), nt, HORIZONTAL_ALIGNMENT_LEFT, -1, 26, ROT)
	if Neues.ungelesen(): text.draw_circle(schild.position + Vector2(4., 4.), 10., HELL); text.draw_circle(schild.position + Vector2(4., 4.), 7., ROT)
# Die Bilanz unten rechts: ein Streifen mit grossen Zahlen, weit weg von den Eintraegen, damit auch ein Update-Eintrag Platz hat
func _bilanz() -> void:
	var L := sp.lauf.rekord; if int(L["laeufe"]) < 1: return
	var S := [["Runs", str(L["laeufe"])], ["Won", str(L["siege"])], ["Furthest room", str(L["raum"])], ["Most slain", str(L["tote"])], ["Deeds", "%d / %d" % [Werk.taten.size(), Werk.TATEN.size()]]]; var B: Array[float] = []; var ganz := 0.
	for x: Array in S: var b := maxf(wort.get_string_size(Deutsch.t(x[0]), HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x, laut.get_string_size(x[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 36).x) + 44.; B.append(b); ganz += b
	bilanz = Rect2(size.x - 52. - ganz + 900. * _ein(1.6), size.y - 112., ganz, 78.); Bilder.kasten(text, bilanz, SCHWARZ, 4., HELL, .14); var x0 := bilanz.position.x
	for i in S.size():
		var z: String = S[i][1]; var w: String = Deutsch.t(S[i][0]); var m := x0 + B[i] * .5; text.draw_string(laut, Vector2(m - laut.get_string_size(z, HORIZONTAL_ALIGNMENT_LEFT, -1, 36).x * .5, bilanz.position.y + 40.), z, HORIZONTAL_ALIGNMENT_LEFT, -1, 36, HELL); text.draw_string(wort, Vector2(m - wort.get_string_size(w, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x * .5, bilanz.position.y + 66.), w, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color(.78, .77, .75))
		if i > 0: text.draw_line(Vector2(x0 + 4., bilanz.position.y + 16.), Vector2(x0 - 4., bilanz.position.y + 62.), ROT, 3., true)
		x0 += B[i]
var bilanz := Rect2()
