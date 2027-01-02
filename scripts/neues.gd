class_name Neues extends Control
# Was sich geaendert hat: ein Blatt auf dem Titelbild, links die letzten Fassungen, rechts das Wichtigste in kurzen Saetzen. Nach einem Update geht es einmal von selbst auf
const SCHWARZ := Color(.03, .03, .03); const HELL := Color(.96, .955, .945); const ROT := Color(.8, .02, .04)
# [Fassung, Ueberschrift, Zeilen], die neueste zuerst. Hoechstens sieben Zeilen, hoechstens sieben Fassungen
const ALLE := [
	["4.6", "Two Shadows", ["Two Players: a second ninja at the same screen, or online. Send a link from the browser version, and your friend only has to open it.", "A sixth road, The Ink Sea, with The Ferryman at the end of it.", "Every last master leaves a weapon with a rule of its own, such as a bell for a hammer.", "Each weapon answers a deflection in its own way, and two seals on one foe do something new.", "Some foes carry a name. Whoever kills you gets one too, and waits for you.", "After every master the killing blow returns as a manga page you can keep. The Ledger counts what ends your runs.", "The crash in the fights against the oni and other masters is gone."]],
	["4.5", "The Long Savings", ["The mon you have left goes into The Till in the studio. All of it when you win, half when you fall.", "A fuller till makes the Ink Seller's stand better, in six steps.", "Every weapon has four ranks to engrave, in The Arms Book.", "Needles, star, bow and ink demon each learn three other ways. A caught star needs a moment before it flies again.", "Four loose sheets bring twenty new gifts to the road.", "Every painted corner of the studio can be painted twice more, and helps you set out.", "Prices climb more evenly. What you already own stays yours."]],
	["4.4", "Something up Your Sleeve", ["Everyone speaks now, in Japanese. Whole conversations, and shouts in battle. Skip a line and the voice stops.", "The bow is no longer a blade. Needles, a star or a short bow hang at your side, with every weapon.", "Aim them with the right stick or the pointer while you run wherever you like. Without aiming they find the nearest foe.", "Needles burst when you cut, the star leaps and comes home, a full draw goes through everyone.", "The ink demon has claws now: a chain, a dash and a way of standing of its own.", "Five finishers only the demon knows. Blood thorns stay low, so you can see who stands in them.", "The Copybook has seven branches, 45 levels and 14 masteries, one of two in every branch."]],
	["4.3", "Blood Is Ink", ["Blood stays on the ground as ink. Pools run together and grow.", "Dash through a pool and your next strike throws a red wave.", "A seal pulls in the blood around it and drives thorns out of the ground.", "Frozen, burning, in the rain: every road does something else with it.", "Fill the horned bar and let the ink demon out. Press again to burst.", "Five new techniques for blood and demon.", "In The Studio, arrows fly straight again and nothing stands inside anything else."]],
	["4.2", "The Long Bow", ["A seventh weapon, The Long Bow. The throwing needle is gone, and its button with it.", "Three more masters come back changed: The Shogun, The Painter and The Faceless Regent.", "Two at Once: five pairs of masters in one room, under Trials.", "Rarely, a master follows you through three rooms. Flee, or stand early for more.", "Roads run together: rooms of your last road turn up on the next.", "In the Daily Scroll your best run walks beside you. And everyone has a voice now.", "The chest holds 21 new pieces and three outfits. Turn the preview with your hand.", "Play with your fingers on phones and tablets. The browser version loads faster."]],
	["4.1", "The Court of Masks", ["A fifth road through a palace of lacquer. Every run offers three of the five.", "Masks fall from the courtiers. Wear one and you borrow its power for ten seconds.", "The Chamberlain waits halfway, The Faceless Regent at the end.", "New music, conversations, pictures, a riddle and a last blow."]],
	["4.0", "The Burning Library", ["A fourth road where everything burns, and The Archivist at the end of it.", "The whole game in German.", "Eighteen techniques, three for each weapon.", "Six memories to play, and a Weekly Scroll with its own rules.", "The people of The Studio walk around, work and talk."]]]
var sp: Spiel; var offen := false; var t := 0.; var wahl := 0; var wt := 0.; var _halt := false; var laut := Bilder.schrift("laut"); var wort := Bilder.schrift("wort")
func _ready() -> void: set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_IGNORE; visible = false
static func ungelesen() -> bool: return str(Einst.w["gesehen"]) != str(ALLE[0][0])
func auf() -> void:
	offen = true; visible = true; t = 0.; wt = 0.; wahl = 0; sp.klang.spiel("zieh", Vector3.ZERO, -8.); if ungelesen(): Einst.setze(sp, "gesehen", str(ALLE[0][0]))
func zu() -> void: offen = false; visible = false; sp.klang.spiel("blink", Vector3.ZERO, -12.)
func _rueck(d: int) -> void: _nimm(clampi(wahl + d, 0, ALLE.size() - 1))
func _nimm(i: int) -> void: if i != wahl: wahl = i; wt = 0.; sp.klang.spiel("blink", Vector3.ZERO, -12.)
func ereignis(e: InputEvent) -> void:
	if t < .2: return
	if e is InputEventJoypadMotion:
		var m := e as InputEventJoypadMotion; if m.axis != JOY_AXIS_LEFT_Y: return
		if absf(m.axis_value) < .35: _halt = false
		elif absf(m.axis_value) > .6 and not _halt: _halt = true; _rueck(1 if m.axis_value > 0. else -1)
	elif e is InputEventJoypadButton and e.is_pressed():
		match (e as InputEventJoypadButton).button_index:
			JOY_BUTTON_DPAD_UP, JOY_BUTTON_DPAD_LEFT, JOY_BUTTON_LEFT_SHOULDER: _rueck(-1)
			JOY_BUTTON_DPAD_DOWN, JOY_BUTTON_DPAD_RIGHT, JOY_BUTTON_RIGHT_SHOULDER: _rueck(1)
			JOY_BUTTON_A, JOY_BUTTON_B, JOY_BUTTON_X, JOY_BUTTON_Y, JOY_BUTTON_START: zu()
	elif e is InputEventMouseButton and e.is_pressed():
		var b := (e as InputEventMouseButton).button_index; var p := (e as InputEventMouseButton).position
		if b == MOUSE_BUTTON_WHEEL_UP: _rueck(-1)
		elif b == MOUSE_BUTTON_WHEEL_DOWN: _rueck(1)
		elif b == MOUSE_BUTTON_LEFT:
			for i in ALLE.size(): if _feld(i).has_point(p): _nimm(i); return
			if _knopf().has_point(p) or not _blatt().has_point(p): zu()
	elif e is InputEventKey and e.is_pressed():
		match (e as InputEventKey).physical_keycode:
			KEY_UP, KEY_W, KEY_LEFT, KEY_A: _rueck(-1)
			KEY_DOWN, KEY_S, KEY_RIGHT, KEY_D: _rueck(1)
			KEY_ESCAPE, KEY_ENTER, KEY_KP_ENTER, KEY_SPACE, KEY_N, KEY_E: if not e.is_echo(): zu()
func _blatt() -> Rect2: return Rect2(size.x * .5 - 680., size.y * .5 - 350., 1360., 700.)
func _feld(i: int) -> Rect2: var b := _blatt(); return Rect2(b.position.x + 34., b.position.y + 124. + i * 66., 190., 56.)
func _knopf() -> Rect2: var b := _blatt(); return Rect2(b.end.x - 290., b.end.y - 92., 240., 58.)
func _process(dt: float) -> void: if offen: var e := minf(dt / maxf(Engine.time_scale, .001), .05); t += e; wt += e; queue_redraw()
func _draw() -> void:
	if not offen: return
	var a := 1. - pow(1. - clampf(t / .22, 0., 1.), 3.); draw_rect(Rect2(Vector2.ZERO, size), Color(SCHWARZ, .66 * a)); draw_set_transform(Vector2(0., (1. - a) * 90.)); var B := _blatt(); Bilder.kasten(self, B, HELL, 6., ROT, .02)
	draw_string(laut, B.position + Vector2(36., 82.), Deutsch.t("WHAT'S NEW"), HORIZONTAL_ALIGNMENT_LEFT, -1, 52, SCHWARZ)
	for i in ALLE.size():
		var r := _feld(i); var an := i == wahl; Bilder.kasten(self, r, SCHWARZ if an else Color(.86, .855, .84), 4. if an else 0., ROT, .16); draw_string(laut, r.position + Vector2(0., 41.), str(ALLE[i][0]), HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 34, HELL if an else SCHWARZ)
	var V: Array = ALLE[wahl]; var c := 1. - pow(1. - clampf(wt / .2, 0., 1.), 3.); var x := B.position.x + 280. + (1. - c) * 50.; var br := B.end.x - 60. - B.position.x - 280.; var y := B.position.y + 168.; draw_line(Vector2(B.position.x + 250., B.position.y + 124.), Vector2(B.position.x + 250., B.end.y - 48.), Color(SCHWARZ, .25), 3.)
	var k := Deutsch.t(str(V[1])).to_upper(); var gk := 46; while gk > 28 and laut.get_string_size(k, HORIZONTAL_ALIGNMENT_LEFT, -1, gk).x > br: gk -= 2
	draw_string(laut, Vector2(x, y), k, HORIZONTAL_ALIGNMENT_LEFT, -1, gk, Color(ROT, c)); y += 34.; var gr := mini(Bilder.g(27.), 33)
	while gr > 20 and _hoch(V[2], gr, br - 40.) > _knopf().position.y - y - 12.: gr -= 1
	for z: String in V[2]:
		var s := Deutsch.t(z); var h := wort.get_multiline_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, br - 40., gr).y; Bilder.raute(self, Vector2(x + 12., y + gr * .72), 8., true, ROT, HELL); draw_multiline_string(wort, Vector2(x + 38., y + gr), s, HORIZONTAL_ALIGNMENT_LEFT, br - 40., gr, -1, Color(SCHWARZ, c)); y += h + 14.
	var K := _knopf(); Bilder.kasten(self, K, SCHWARZ, 4., ROT, .2); draw_string(laut, K.position + Vector2(0., 41.), Deutsch.t("CLOSE"), HORIZONTAL_ALIGNMENT_CENTER, K.size.x, 32, HELL); draw_set_transform(Vector2.ZERO)
func _hoch(L: Array, gr: int, br: float) -> float:
	var h := 0.; for z: String in L: h += wort.get_multiline_string_size(Deutsch.t(z), HORIZONTAL_ALIGNMENT_LEFT, br, gr).y + 14.
	return h
