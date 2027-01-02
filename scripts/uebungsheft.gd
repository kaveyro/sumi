class_name Uebungsheft extends Control
# The Copybook als Seite: sieben Zweige mit je sieben Strichen, oben die Stufe, unten was der gewaehlte Strich bewirkt. Regeln und Werte: koennen.gd
const SCHWARZ := Color(.03, .03, .03); const HELL := Color(.96, .955, .945); const ROT := Color(.8, .02, .04); const GELB := Color(.95, .72, .2)
var sp: Spiel; var offen := false; var t := 0.; var wahl := "schaerfe"; var wt := 9.; var frage := 0.; var schein := {}; var _halt := false; var seite := -1; var laut := Bilder.schrift("laut"); var wort := Bilder.schrift("wort")
func _ready() -> void: set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_IGNORE; visible = false; z_index = 6; process_mode = PROCESS_MODE_ALWAYS
func auf() -> void: offen = true; visible = true; t = 0.; wt = 9.; frage = 0.; schein = {}; get_tree().paused = true; sp.klang.spiel("zieh", Vector3.ZERO, -9., .85)
func zu() -> void:
	if not offen: return
	offen = false; visible = false; get_tree().paused = false; sp.klang.spiel("blink", Vector3.ZERO, -14.); sp.lauf.neue_orte()
func lerne() -> void:
	frage = 0.; if not Koennen.lerne(wahl): sp.klang.spiel("leer", Vector3.ZERO, -4.); return
	schein[wahl] = 1.; wt = 0.; sp.klang.spiel("hieb1", Vector3.ZERO, -8., .8); sp.klang.spiel("ting", Vector3.ZERO, -4., .9 + .12 * Koennen.rang(wahl))
# Alles zuruecknehmen: erst fragen, dann beim zweiten Druck
func vergiss() -> void:
	if Koennen.verteilt() == 0: sp.klang.spiel("leer", Vector3.ZERO, -4.); return
	if frage <= 0.: frage = 3.; sp.klang.spiel("blink", Vector3.ZERO, -10., .7); return
	frage = 0.; Koennen.vergiss(); sp.klang.spiel("bruch", Vector3.ZERO, -8.)
func _waehle(k: String) -> void: if k != wahl: wahl = k; wt = 0.; frage = 0.; sp.klang.spiel("blink", Vector3.ZERO, -13.)
# Der naechste Knoten in dieser Richtung
# Seitwaerts bleibt man in der Reihe, auf und ab geht es im Zweig genau eine Reihe weiter. An der Gabelung gilt die Seite, auf der man zuletzt war
func _geh(d: Vector2) -> void:
	var K: Array = Koennen.BAUM[wahl]; var best := ""; var l := INF; if int(K[2]) != 0: seite = int(K[2])
	for k: String in Koennen.BAUM:
		var B: Array = Koennen.BAUM[k]; if k == wahl: continue
		var s := INF
		if d.x != 0.: if B[1] == K[1]: s = (_ort(k).x - _ort(wahl).x) * d.x
		if d.y != 0.: if B[0] == K[0]: s = (int(B[1]) - int(K[1])) * d.y + (.1 if int(B[2]) == -seite else 0.)
		if s > .5 and s < l: l = s; best = k
	if best != "": _waehle(best)
func ereignis(e: InputEvent) -> void:
	if t < .15: return
	if e.is_action_pressed("pause"): zu(); return
	if e is InputEventJoypadButton and e.is_pressed():
		match (e as InputEventJoypadButton).button_index:
			JOY_BUTTON_B: zu()
			JOY_BUTTON_A, JOY_BUTTON_X: lerne()
			JOY_BUTTON_Y: vergiss()
			JOY_BUTTON_DPAD_LEFT: _geh(Vector2.LEFT)
			JOY_BUTTON_DPAD_RIGHT: _geh(Vector2.RIGHT)
			JOY_BUTTON_DPAD_UP: _geh(Vector2.UP)
			JOY_BUTTON_DPAD_DOWN: _geh(Vector2.DOWN)
		return
	if e is InputEventJoypadMotion:
		var m := e as InputEventJoypadMotion; if m.axis not in [JOY_AXIS_LEFT_Y, JOY_AXIS_LEFT_X]: return
		if absf(m.axis_value) < .35: _halt = false
		elif absf(m.axis_value) > .6 and not _halt: _halt = true; _geh((Vector2.RIGHT if m.axis == JOY_AXIS_LEFT_X else Vector2.DOWN) * signf(m.axis_value))
		return
	if e is InputEventMouseMotion:
		for k: String in Koennen.BAUM: if _ort(k).distance_to((e as InputEventMouseMotion).position) < 44.: _waehle(k)
		return
	if e is InputEventMouseButton:
		if not e.is_pressed() or (e as InputEventMouseButton).button_index != MOUSE_BUTTON_LEFT: return
		var p := (e as InputEventMouseButton).position; if _knopf().has_point(p): lerne(); return
		if _zurueck().has_point(p): vergiss(); return
		for k: String in Koennen.BAUM: if _ort(k).distance_to(p) < 46.: _waehle(k); lerne(); return
		return
	if e is InputEventKey and (e as InputEventKey).pressed:
		match (e as InputEventKey).physical_keycode:
			KEY_ENTER, KEY_SPACE, KEY_E: if not e.is_echo(): lerne()
			KEY_R: if not e.is_echo(): vergiss()
			KEY_UP, KEY_W: _geh(Vector2.UP)
			KEY_DOWN, KEY_S: _geh(Vector2.DOWN)
			KEY_LEFT, KEY_A: _geh(Vector2.LEFT)
			KEY_RIGHT, KEY_D: _geh(Vector2.RIGHT)
func _breit() -> float: return (size.x - 192.) / 7.
func _bringt(s: int) -> String:      # was die naechste Stufe im Studio oder unterwegs oeffnet
	var N_: Array[String] = []; for k: String in Oeffnung.ALLE: if int(Oeffnung.ALLE[k][0]) == s and not Oeffnung.ist(k): N_.append(Oeffnung.ALLE[k][2])
	return "" if N_.is_empty() else ", opens " + N_[0] + (" and more" if N_.size() > 1 else "")
func _ort(k: String) -> Vector2: var K: Array = Koennen.BAUM[k]; var h := (size.y - 620.) / 4.; return Vector2(96. + _breit() * (int(K[0]) + .5) + 58. * int(K[2]), 276. + h * int(K[1]))
func _knopf() -> Rect2: return Rect2(size.x - 96. - 330., size.y - 184., 330., 64.)
func _zurueck() -> Rect2: return Rect2(size.x - 96. - 330., 62., 330., 54.)
func _process(dt: float) -> void:
	if not offen: return
	var e := minf(dt / maxf(Engine.time_scale, .001), .05); t += e; wt += e; frage -= e; for k: String in schein: schein[k] = maxf(0., float(schein[k]) - e * 1.6)
	queue_redraw()
func _s(f: Font, o: Vector2, s: String, g: int, c: Color, lage := HORIZONTAL_ALIGNMENT_LEFT, b := -1.) -> void: draw_string(f, o, Deutsch.t(s), lage, b, g, c)
# Ein Pinselstrich zwischen zwei Knoten, in der Mitte am dicksten
func _strich(a: Vector2, b: Vector2, d: float, c: Color) -> void:
	var q := (b - a).orthogonal().normalized(); var L := PackedVector2Array(); var R_ := PackedVector2Array()
	for i in 13: var u := i / 12.; var w := d * (.35 + .65 * sin(u * PI)) * (1. + .16 * sin(i * 2.7)); var m := a.lerp(b, u) + q * 5. * sin(u * PI); L.append(m + q * w); R_.append(m - q * w)
	R_.reverse(); L.append_array(R_); draw_colored_polygon(L, c)
func _draw() -> void:
	if not offen: return
	var a := 1. - pow(1. - clampf(t / .22, 0., 1.), 3.); var s := Koennen.stufe(); var pk := Koennen.punkte(); draw_rect(Rect2(Vector2.ZERO, size), Color(SCHWARZ, .95))
	_s(laut, Vector2(96., 112.), "THE COPYBOOK", 58, HELL); var x := 96. + laut.get_string_size(Deutsch.t("THE COPYBOOK"), HORIZONTAL_ALIGNMENT_LEFT, -1, 58).x + 60.; _s(laut, Vector2(x, 88.), "LEVEL %d" % s, 32, GELB); _s(wort, Vector2(x + 170., 88.), "%d point%s to spend" % [pk, "" if pk == 1 else "s"], 24, HELL if pk > 0 else Color(.62, .61, .59))
	var bk := Rect2(x, 102., 520., 12.); draw_rect(bk, Color(.2, .2, .2)); draw_rect(Rect2(bk.position, Vector2(bk.size.x * Koennen.anteil() * a, 12.)), GELB); _s(wort, Vector2(bk.end.x + 16., 115.), "the last page" if s >= Koennen.HOECHST else "%d to go" % (Koennen.bis(s + 1) - Koennen.ep) + _bringt(s + 1), 21, Color(.72, .71, .69))
	var Z := _zurueck(); Bilder.kasten(self, Z, ROT if frage > 0. else Color(.17, .17, .17), 3., HELL if frage > 0. else Color(.4, .4, .4), .16); _s(wort, Z.position + Vector2(0., 35.), "sure? press again" if frage > 0. else "take all points back", 23, HELL, HORIZONTAL_ALIGNMENT_CENTER, Z.size.x)
	for z in 7:
		var W: Array = Koennen.ZWEIGE[z]; var f: Color = W[2]; var mx := 96. + _breit() * (z + .5); var n := Koennen.im_zweig(z); var b := Rect2(mx - _breit() * .5 + 6., 150. + (1. - a) * 300. * (1 + z), _breit() - 12., size.y - 384.); draw_rect(b, Color(.085, .085, .085)); draw_rect(Rect2(b.position, Vector2(b.size.x, 4.)), f if n > 0 else Color(.3, .3, .3))
		draw_texture_rect_region(Bilder.hol("zeichen"), Rect2(b.position + Vector2(12., 12.), Vector2(52., 52.)), Rect2((int(W[1]) % 4) * 256, (int(W[1]) / 4) * 256, 256, 256), f if n > 0 else Color(.5, .5, .5)); _s(laut, b.position + Vector2(74., 50.), W[0], 29, HELL); _s(laut, b.position + Vector2(0., 50.), str(n), 29, f if n > 0 else Color(.45, .45, .45), HORIZONTAL_ALIGNMENT_RIGHT, b.size.x - 14.)
	if a < .98: return
	for z in 7: _s(wort, Vector2(96. + _breit() * z, _ort("eisen").y + 78.), "one of two", 19, Color(.62, .61, .59) if Koennen.im_zweig(z) >= int(Koennen.BRAUCHT[4]) else Color(.36, .36, .36), HORIZONTAL_ALIGNMENT_CENTER, _breit())
	for k: String in Koennen.BAUM:      # Striche zu allem, was eine Zeile tiefer liegt
		var K: Array = Koennen.BAUM[k]; for j: String in Koennen.BAUM: var J: Array = Koennen.BAUM[j]; if J[0] == K[0] and int(J[1]) == int(K[1]) + 1: _strich(_ort(k), _ort(j), 7. if Koennen.rang(j) > 0 else 4., Color(Koennen.ZWEIGE[K[0]][2], .95) if Koennen.rang(j) > 0 else (Color(.42, .42, .41) if Koennen.offen(j) else Color(.2, .2, .2)))
	for k: String in Koennen.BAUM:
		var K: Array = Koennen.BAUM[k]; var f: Color = Koennen.ZWEIGE[K[0]][2]; var o := _ort(k); var r := Koennen.rang(k); var voll := r >= int(K[3]); var auf_ := Koennen.offen(k) and Koennen.andere(k) == ""; var meister := int(K[1]) == 4; var g := 38. if meister else 34.; if k == wahl: g += 5. + 1.5 * sin(t * 5.)
		if k == wahl: draw_circle(o, g + 9., HELL)
		if Koennen.lernbar(k): draw_arc(o, g + 5., 0., TAU, 40, Color(f, .55 + .35 * sin(t * 3.)), 3., true)
		if meister:
			var R4 := PackedVector2Array(); for i in 4: R4.append(o + Vector2.from_angle(TAU * i / 4.) * (g + 9.))
			draw_colored_polygon(R4, GELB if r > 0 else Color(.42, .37, .24) if auf_ else Color(.18, .17, .14))
		draw_circle(o, g - (6. if meister else 0.), f if r > 0 else (Color(.3, .3, .3) if auf_ else Color(.15, .15, .15))); if not voll: draw_circle(o, g - (12. if meister else 7.), Color(f.darkened(.72), 1.) if r > 0 else (Color(.12, .12, .12) if auf_ else Color(.09, .09, .09)))
		_s(laut, o + Vector2(-g, 9.), "%d/%d" % [r, K[3]] if auf_ else "-", 22, SCHWARZ if voll else (HELL if auf_ else Color(.4, .4, .4)), HORIZONTAL_ALIGNMENT_CENTER, g * 2.)
		var l: float = schein.get(k, 0.); if l > 0.: draw_arc(o, g + 60. * (1. - l), 0., TAU, 48, Color(f, l), 8. * l, true)
	var K: Array = Koennen.BAUM[wahl]; var f: Color = Koennen.ZWEIGE[K[0]][2]; var r := Koennen.rang(wahl); var y := size.y - 196.; _s(laut, Vector2(96., y + 36.), str(K[5]).to_upper(), 42, f.lightened(.15)); var bx := size.x - 192. - 370.
	_s(wort, Vector2(96., y + 74.), Koennen.satz(wahl, maxi(r, 1)), 27, HELL, HORIZONTAL_ALIGNMENT_LEFT, bx); var gegen := Koennen.andere(wahl); var fehlt := int(Koennen.BRAUCHT[K[1]]) - Koennen.im_zweig(K[0])
	_s(wort, Vector2(96., y + 106.), "Spend %d more point%s in %s to open this." % [fehlt, "" if fehlt == 1 else "s", str(Koennen.ZWEIGE[K[0]][0]).to_pascal_case()] if fehlt > 0 else "You follow %s. Take your points back to change." % Deutsch.t(Koennen.BAUM[gegen][5]) if gegen != "" else "Learned in full." if r >= int(K[3]) else "Next: " + Koennen.satz(wahl, r + 1) if r > 0 else "Not learned yet.", 23, Color(.7, .69, .67), HORIZONTAL_ALIGNMENT_LEFT, bx)
	var da := Koennen.lernbar(wahl); var B := _knopf(); Bilder.kasten(self, B, HELL if da else Color(.3, .3, .3), 5., ROT if da else Color(.45, .45, .45), .2); _s(laut, B.position + Vector2(0., 44.), "LEARN" if da else "FULL" if r >= int(K[3]) else "LOCKED" if fehlt > 0 or gegen != "" else "NO POINTS", 34, SCHWARZ, HORIZONTAL_ALIGNMENT_CENTER, B.size.x)
	sp.anzeige.tasten(self, [["D-pad" if sp.stick else "W A S D", "choose"], [sp.anzeige.pad("A") if sp.stick else "E", "learn"], [sp.anzeige.pad("Y") if sp.stick else "R", "take back"], [sp.anzeige.pad("B") if sp.stick else "Esc", "close"]], Vector2(size.x * .5, size.y - 46.), a)
