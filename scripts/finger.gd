class_name Finger extends Control
# Spielen mit den Fingern. Auf dem Bildschirm liegt ein gedachter Controller: links ein Stick, der dort entsteht, wo der Daumen aufsetzt, rechts die Knoepfe. Er schickt dieselben Ereignisse wie ein echter,
# deshalb stimmen alle Hinweise und jede eigene Belegung. In Menues, Gespraechen und Karten tippt man einfach auf die Sache selbst, dazu gibt es einen Knopf zurueck
const GERAET := 7; const WEIT := 120.
# Handlung: [Name, Ecke (x<0 = von rechts, y<0 = von unten), Halbmesser]
const KNOEPFE := {"hieb": ["Strike", Vector2(-215, -215), 104.], "sprung": ["Dash", Vector2(-440, -150), 84.], "wache": ["Guard", Vector2(-405, -350), 84.], "iai": ["Seal", Vector2(-180, -445), 72.], "zweit": ["Throw", Vector2(-660, -190), 66.], "trank": ["Drink", Vector2(-600, -350), 54.], "ruf": ["Call", Vector2(-360, -525), 54.], "daemon": ["Demon", Vector2(-545, -500), 62.], "pause": ["Pause", Vector2(84, 275), 48.], "rolle": ["Map", Vector2(200, 275), 48.]}
static var an := false
var sp: Spiel; var stick := -1; var mitte := Vector2.ZERO; var wo := Vector2.ZERO; var halt := {}; var unten := {}; var da := 0.; var menue_ := false; var laut := Bilder.schrift("laut")
func _ready() -> void: set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_IGNORE; process_mode = PROCESS_MODE_ALWAYS; visible = false
func im_kampf() -> bool:
	var A := sp.anzeige; return not (sp.titelbild or get_tree().paused or A.m.visible or A.redet() or A.foto.offen or A.manga.offen or A.rolle.offen or A.wahl.offen)
# Auf der Endseite liegen nur die drei Knoepfe, die dort etwas tun, und zwar auf der schwarzen Haelfte
const AM_ENDE := {"hieb": Vector2(170, -190), "iai": Vector2(385, -150), "pause": Vector2(540, -100)}
func am_ende() -> bool: return sp.anzeige.ende_.visible
func _ort(k: String) -> Vector2:
	if am_ende() and AM_ENDE.has(k): return Vector2(AM_ENDE[k].x, size.y + AM_ENDE[k].y)
	var o: Vector2 = KNOEPFE[k][1]; return Vector2(o.x if o.x > 0. else size.x + o.x, o.y if o.y > 0. else size.y + o.y)
func _zurueck() -> Vector2: return Vector2(size.x - 92., 92.)
func braucht_zurueck() -> bool: return menue_ and not sp.titelbild and not sp.anzeige.wahl.offen or menue_ and sp.anzeige.m.visible
# true = gehoert mir, niemand sonst soll es sehen
func ereignis(e: InputEvent) -> bool:
	if e is InputEventScreenTouch:
		var x := e as InputEventScreenTouch; if not an: an = true; visible = true; sp.stick = true; sp.ps = false
		if x.pressed: unten[x.index] = true
		else: unten.erase(x.index)
		if not x.pressed: var mein: bool = halt.has(x.index) or x.index == stick or im_kampf(); _los(x.index); return mein      # Godots Knoepfe im Menue hoeren selbst auf den Finger
		sp.stick = true
		if Input.emulate_mouse_from_touch: if braucht_zurueck() and x.position.distance_to(_zurueck()) < 84.: halt[x.index] = ["zurueck", JOY_BUTTON_B]; _knopf(JOY_BUTTON_B, true); return true
		if not im_kampf() or Input.emulate_mouse_from_touch: return im_kampf()
		var best := ""; var weit := 1.28; for k: String in KNOEPFE: var l: float = x.position.distance_to(_ort(k)) / float(KNOEPFE[k][2]); if l < weit and _gibt(k): weit = l; best = k
		if best != "": var c := _code(best); halt[x.index] = [best, c]; _knopf(c, true)
		elif stick < 0 and not am_ende() and x.position.x < size.x * .5: stick = x.index; mitte = x.position; wo = mitte
		return true
	if e is InputEventScreenDrag:
		var x := e as InputEventScreenDrag; if x.index == stick: wo = x.position; var v := wo - mitte; if v.length() > WEIT: mitte = wo - v.normalized() * WEIT; v = wo - mitte
		if halt.has(x.index) and halt[x.index][0] == "zweit": var z := x.position - _ort("zweit"); sp.zweit.finger = z / WEIT if z.length() > 46. else Vector2.ZERO
		if x.index == stick: _achse((wo - mitte) / WEIT)
		return x.index == stick or im_kampf()
	if an and e.device != GERAET and e.device != InputEvent.DEVICE_ID_EMULATION and ((e is InputEventKey or e is InputEventMouseButton or e is InputEventJoypadButton) and e.is_pressed()): aus()
	# Waehrend der Kampf laeuft, ist ein Tipp kein Mausklick
	return an and e is InputEventMouse and e.device == InputEvent.DEVICE_ID_EMULATION and im_kampf() and not Input.emulate_mouse_from_touch
func aus() -> void: alles_los(); an = false; visible = false; unten.clear(); Input.emulate_mouse_from_touch = true
func _gibt(k: String) -> bool: return AM_ENDE.has(k) if am_ende() else sp.begleiter.gilt() if k == "ruf" else k != "daemon" or sp.blutkunst.form or sp.blutkunst.wut >= 1.
func _code(k: String) -> int: var L: Array = Tasten.jetzt[k][1]; return int(L[0]) if not L.is_empty() else int(Tasten.VOR[k][1][0])
func _knopf(c: int, drueckt: bool) -> void:
	if c >= 100: var m := InputEventJoypadMotion.new(); m.device = GERAET; m.axis = (c - 100) as JoyAxis; m.axis_value = 1. if drueckt else 0.; Input.parse_input_event(m); return
	var b := InputEventJoypadButton.new(); b.device = GERAET; b.button_index = c as JoyButton; b.pressed = drueckt; b.pressure = 1. if drueckt else 0.; Input.parse_input_event(b)
func _achse(v: Vector2) -> void:
	for i in 2: var m := InputEventJoypadMotion.new(); m.device = GERAET; m.axis = (JOY_AXIS_LEFT_X if i == 0 else JOY_AXIS_LEFT_Y); m.axis_value = v[i]; Input.parse_input_event(m)
func _los(i: int) -> void:
	if i == stick: stick = -1; _achse(Vector2.ZERO)
	if halt.has(i): var c: int = halt[i][1]; if halt[i][0] == "zweit": sp.zweit.finger = Vector2.ZERO
	if halt.has(i): var c: int = halt[i][1]; halt.erase(i); _knopf(c, false)
func alles_los() -> void:
	for i: int in halt.keys(): _los(i)
	if stick >= 0: _los(stick)
func _process(dt: float) -> void:
	if not an: return
	var k := im_kampf(); if k == menue_: alles_los(); menue_ = not k      # aus dem Kampf ins Menue: nichts bleibt gedrueckt
	if unten.is_empty(): Input.emulate_mouse_from_touch = not k
	da = move_toward(da, 1. if k else 0., dt / maxf(Engine.time_scale, .001) * 5.); queue_redraw()
func _rund(o: Vector2, r: float, name_: String, k: String, gedrueckt: bool, a: float) -> void:
	draw_circle(o + Vector2(5, 6), r, Color(0, 0, 0, .18 * a)); draw_circle(o, r, Color(.78, .05, .06, .82 * a) if gedrueckt else Color(.03, .03, .03, .46 * a)); draw_arc(o, r - 3., 0., TAU, 48, Color(.96, .955, .945, .85 * a), 5., true)
	var g := 30 if r > 70. else 23; while g > 14 and laut.get_string_size(Deutsch.t(name_), HORIZONTAL_ALIGNMENT_LEFT, -1, g).x > r * 1.75: g -= 1
	var b := laut.get_string_size(Deutsch.t(name_), HORIZONTAL_ALIGNMENT_LEFT, -1, g).x; draw_string(laut, o + Vector2(-b * .5, g * .36 + (r * .36 if k != "" else 0.)), Deutsch.t(name_), HORIZONTAL_ALIGNMENT_LEFT, -1, g, Color(.96, .955, .945, a)); if k != "": Knopf.male(self, k, o - Vector2(0, r * .26), r * .27, a)
func _draw() -> void:
	if not an: return
	if da > .01:
		var o := mitte if stick >= 0 else Vector2(250., size.y - 250.); var v := (wo - mitte) if stick >= 0 else Vector2.ZERO; var a := da * (.9 if stick >= 0 else .5)
		if am_ende(): a = 0.
		draw_circle(o, WEIT + 26., Color(.03, .03, .03, .3 * a)); draw_arc(o, WEIT + 24., 0., TAU, 64, Color(.96, .955, .945, .7 * a), 5., true); draw_circle(o + v, 58., Color(.96, .955, .945, .85 * a)); draw_arc(o + v, 58., 0., TAU, 40, Color(.03, .03, .03, a), 6., true)
		for k: String in KNOEPFE: if _gibt(k): _rund(_ort(k), KNOEPFE[k][2], KNOEPFE[k][0], sp.anzeige.pad(Tasten.name(k, 1)), halt.values().any(func(x: Array) -> bool: return x[0] == k), da)
	if braucht_zurueck() and da < .5: _rund(_zurueck(), 62., "Back", "", halt.values().any(func(x: Array) -> bool: return x[0] == "zurueck"), 1. - da * 2.)
# Ein kleiner Schirm: dort faengt das Spiel mit grosser Schrift an
static func klein() -> bool: return OS.get_environment("SteamDeck") == "1" or hand()
static func hand() -> bool: return OS.has_feature("web") and str(JavaScriptBridge.eval("matchMedia('(pointer: coarse)').matches && !matchMedia('(any-pointer: fine)').matches ? 'ja' : 'nein'")) == "ja"
