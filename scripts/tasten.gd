class_name Tasten
# Tastenbelegung. Codes: Taste = ihr physischer Code, Maus = -Knopf, Controllerknopf = Nummer, Abzug = 100 + Achse. Die erste Belegung ist die, die in den Hinweisen steht
const NAMEN := {"hieb": "Strike", "wache": "Guard and deflect", "sprung": "Dash", "iai": "Seal", "zweit": "Second weapon", "trank": "Drink", "ruf": "Call companion", "daemon": "Ink demon", "rolle": "Map and gifts", "vor": "Up", "zurueck": "Down", "links": "Left", "rechts": "Right"}
const VOR := {"hieb": [[-1, KEY_J], [JOY_BUTTON_X, JOY_BUTTON_RIGHT_SHOULDER]], "wache": [[-2, KEY_CTRL, KEY_I], [JOY_BUTTON_LEFT_SHOULDER]], "sprung": [[KEY_SPACE, KEY_SHIFT, KEY_K], [JOY_BUTTON_A, JOY_BUTTON_B]], "iai": [[KEY_E, KEY_L, -3], [JOY_BUTTON_Y]],
	"zweit": [[KEY_Q, -8], [104]], "trank": [[KEY_R], [JOY_BUTTON_DPAD_UP]], "ruf": [[KEY_G, KEY_C], [JOY_BUTTON_DPAD_LEFT]], "daemon": [[KEY_F, KEY_X], [105]], "rolle": [[KEY_TAB, KEY_M], [JOY_BUTTON_BACK]], "pause": [[KEY_ESCAPE], [JOY_BUTTON_START]],
	"links": [[KEY_A, KEY_LEFT], []], "rechts": [[KEY_D, KEY_RIGHT], []], "vor": [[KEY_W, KEY_UP], []], "zurueck": [[KEY_S, KEY_DOWN], []]}
const STICK := {"links": [JOY_AXIS_LEFT_X, -1.], "rechts": [JOY_AXIS_LEFT_X, 1.], "vor": [JOY_AXIS_LEFT_Y, -1.], "zurueck": [JOY_AXIS_LEFT_Y, 1.]}
const KNOPF := {JOY_BUTTON_A: "A", JOY_BUTTON_B: "B", JOY_BUTTON_X: "X", JOY_BUTTON_Y: "Y", JOY_BUTTON_BACK: "View", JOY_BUTTON_START: "Start", JOY_BUTTON_LEFT_STICK: "LS", JOY_BUTTON_RIGHT_STICK: "RS", JOY_BUTTON_LEFT_SHOULDER: "LB", JOY_BUTTON_RIGHT_SHOULDER: "RB", JOY_BUTTON_DPAD_UP: "D-pad up", JOY_BUTTON_DPAD_DOWN: "D-pad down", JOY_BUTTON_DPAD_LEFT: "D-pad left", JOY_BUTTON_DPAD_RIGHT: "D-pad right", 104: "LT", 105: "RT"}
static var ohnePad := false      # Testlaeufe: ein angeschlossener Controller spielt nicht mit
static var jetzt := {}
static var suf := ""; static var zweiter := -1      # zu zweit: die zweite Person hat eigene Handlungen mit _2 und ihren eigenen Controller, siehe koop.gd
static func bau() -> void:
	jetzt = VOR.duplicate(true); var W: Dictionary = Einst.w["tasten"]
	for a: String in W: if VOR.has(a) and W[a] is Array and (W[a] as Array).size() == 2: jetzt[a] = (W[a] as Array).duplicate(true)
	if not W.has("zweit"): for i in 2: for a: String in W: if jetzt.has(a) and a != "zweit": for c: Variant in jetzt[a][i]: (jetzt["zweit"][i] as Array).erase(c)      # wer seine Tasten selbst gelegt hat, behaelt sie
	for a: String in jetzt:
		if not InputMap.has_action(a): InputMap.add_action(a, .25 if STICK.has(a) else .5)
		if zweiter >= 0: _zu_zweit(a); continue
		if InputMap.has_action(a + "_2"): InputMap.erase_action(a + "_2")
		InputMap.action_erase_events(a); for k: int in jetzt[a][0] + ([] if ohnePad else jetzt[a][1].map(func(c: int) -> int: return c + 100000)): InputMap.action_add_event(a, _ereignis(k))
		if STICK.has(a) and not ohnePad: InputMap.action_add_event(a, _achse(STICK[a][0], STICK[a][1]))
# Jeder Controller gehoert genau einer Person, Tastatur und Maus immer der ersten
static func _zu_zweit(a: String) -> void:
	InputMap.action_erase_events(a); for k: int in jetzt[a][0]: InputMap.action_add_event(a, _ereignis(k))
	if not InputMap.has_action(a + "_2"): InputMap.add_action(a + "_2", .25 if STICK.has(a) else .5)
	InputMap.action_erase_events(a + "_2")
	for g: int in range(Koop.FERN) + [zweiter] if zweiter >= Koop.FERN else range(Koop.FERN):
		var wem := a + "_2" if g == zweiter else a; if ohnePad and g != zweiter and g != Finger.GERAET: continue
		for k: int in jetzt[a][1]: var e := _ereignis(k + 100000); e.device = g; InputMap.action_add_event(wem, e)
		if STICK.has(a): var s := _achse(STICK[a][0], STICK[a][1]); s.device = g; InputMap.action_add_event(wem, s)
static func _achse(achse: int, wert: float) -> InputEvent: var j := InputEventJoypadMotion.new(); j.device = -1; j.axis = achse as JoyAxis; j.axis_value = wert; return j
static func _ereignis(k: int) -> InputEvent:
	if k >= 100000 and k < 100200:
		k -= 100000; if k >= 100: return _achse(k - 100, 1.)
		var b := InputEventJoypadButton.new(); b.device = -1; b.button_index = k as JoyButton; return b
	if k < 0: var m := InputEventMouseButton.new(); m.device = -1; m.button_index = -k as MouseButton; return m
	var e := InputEventKey.new(); e.device = -1; e.physical_keycode = k as Key; return e
# Was gedrueckt wurde: [Geraet, Code], leer = nichts Brauchbares. Geraet 0 = Tastatur und Maus, 1 = Controller
static func lies(e: InputEvent) -> Array:
	if e is InputEventKey: return [0, int((e as InputEventKey).physical_keycode)] if e.is_pressed() and not e.is_echo() and (e as InputEventKey).physical_keycode != 0 else []
	if e is InputEventMouseButton: var b := (e as InputEventMouseButton).button_index; return [0, -b] if e.is_pressed() and not b in [4, 5, 6, 7] else []
	if e is InputEventJoypadButton: return [1, int((e as InputEventJoypadButton).button_index)] if e.is_pressed() and KNOPF.has((e as InputEventJoypadButton).button_index) else []
	if e is InputEventJoypadMotion: var j := e as InputEventJoypadMotion; return [1, 100 + j.axis] if j.axis in [4, 5] and j.axis_value > .6 else []
	return []
# Legt code auf a. Wem er vorher gehoerte, der bekommt den bisherigen von a: keine Handlung bleibt ohne Taste
static func lege(a: String, geraet: int, code: int) -> void:
	var alt: Array = jetzt[a][geraet]; if STICK.has(a) and geraet == 1: return
	if code in alt: alt.erase(code); alt.push_front(code)      # schon seine: rueckt nur nach vorn
	else:
		for b: String in jetzt:
			if b == a or not code in (jetzt[b][geraet] as Array): continue
			if b == "pause": return
			(jetzt[b][geraet] as Array).erase(code); if (jetzt[b][geraet] as Array).is_empty() and not alt.is_empty(): (jetzt[b][geraet] as Array).append(alt[0])
		jetzt[a][geraet] = [code]
	var W := {}; for b: String in jetzt: if jetzt[b] != VOR[b]: W[b] = jetzt[b].duplicate(true)
	Einst.w["tasten"] = W; bau()
static func name(a: String, geraet: int) -> String:
	if geraet == 1 and STICK.has(a): return "Stick"
	var L: Array = jetzt[a][geraet]; if L.is_empty(): return "-"
	var k: int = L[0]; if geraet == 1: return KNOPF.get(k, "?")
	if k < 0: return {-1: "Left mouse", -2: "Right mouse", -3: "Middle mouse", -8: "Mouse 4", -9: "Mouse 5"}.get(k, "Mouse %d" % -k)
	if k in [KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN]: return {KEY_LEFT: "Left", KEY_RIGHT: "Right", KEY_UP: "Up", KEY_DOWN: "Down"}[k]
	var s := ""; if DisplayServer.get_name() not in ["headless", "web"]: s = OS.get_keycode_string(DisplayServer.keyboard_get_label_from_physical(k as Key))      # was auf der Taste steht, auch auf deutschen Tastaturen
	return s if s != "" else OS.get_keycode_string(k as Key)
static func wege() -> String:
	var T := [name("vor", 0), name("links", 0), name("zurueck", 0), name("rechts", 0)]; return "".join(PackedStringArray(T)) if T.all(func(s: String) -> bool: return s.length() == 1) else " ".join(PackedStringArray(T))
# Bestaetigen in Auswahlmenues: Schlag und Dash, dazu Enter und immer der untere und linke Knopf, auch wenn sie im Kampf etwas anderes tun
static func ja(e: InputEvent) -> bool:
	if zweiter >= 0 and e is InputEventJoypadButton and e.device == zweiter: return false
	if e.is_action_pressed("hieb") or e.is_action_pressed("sprung"): return true
	return (e is InputEventKey and e.is_pressed() and not e.is_echo() and (e as InputEventKey).physical_keycode in [KEY_ENTER, KEY_KP_ENTER]) or (e is InputEventJoypadButton and e.is_pressed() and (e as InputEventJoypadButton).button_index in [JOY_BUTTON_A, JOY_BUTTON_X])
