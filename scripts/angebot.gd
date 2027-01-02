class_name Angebot extends Control
# Das Blatt auf dem Titelbild, wenn es eine neue Fassung gibt: was neu ist, Jetzt oder Spaeter, dann der Ladebalken. Spaeter heisst: erst beim naechsten Start wieder
const SCHWARZ := Color(.03, .03, .03); const HELL := Color(.96, .955, .945); const ROT := Color(.8, .02, .04)
var sp: Spiel; var offen := false; var t := 0.; var wahl := 0; var gefragt := false; var _halt := false; var laut := Bilder.schrift("laut"); var wort := Bilder.schrift("wort")
func _ready() -> void: set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_IGNORE; visible = false
func auf() -> void: offen = true; visible = true; gefragt = true; t = 0.; wahl = 0; sp.klang.spiel("zieh", Vector3.ZERO, -8.)
func zu() -> void: offen = false; visible = false; sp.klang.spiel("blink", Vector3.ZERO, -12.)
# Die Knoepfe von links nach rechts: [Wort, was passiert]
func knoepfe() -> Array:
	var F := sp.frisch
	match F.zustand:
		Auffrischung.NEU: return [["UPDATE NOW", F.hole], ["LATER", zu]]
		Auffrischung.LAEDT: return [["CANCEL", F.brich_ab]]
		Auffrischung.FEHLER: return [["OPEN THE PAGE", func() -> void: OS.shell_open(Auffrischung.SEITE); zu()], ["LATER", zu]]
	return []
func _druecke(i: int) -> void:
	var K := knoepfe(); if i < 0 or i >= K.size(): return
	wahl = 0; sp.klang.spiel("ting", Vector3.ZERO, -8.); (K[i][1] as Callable).call()
func _rueck(d: int) -> void: var n := knoepfe().size(); if n > 1: wahl = posmod(wahl + d, n); sp.klang.spiel("blink", Vector3.ZERO, -12.)
func ereignis(e: InputEvent) -> void:
	if t < .25: return
	if e is InputEventJoypadMotion:
		var m := e as InputEventJoypadMotion; if m.axis != JOY_AXIS_LEFT_X: return
		if absf(m.axis_value) < .35: _halt = false
		elif absf(m.axis_value) > .6 and not _halt: _halt = true; _rueck(1 if m.axis_value > 0. else -1)
	elif e is InputEventJoypadButton and e.is_pressed():
		match (e as InputEventJoypadButton).button_index:
			JOY_BUTTON_DPAD_LEFT, JOY_BUTTON_DPAD_UP: _rueck(-1)
			JOY_BUTTON_DPAD_RIGHT, JOY_BUTTON_DPAD_DOWN: _rueck(1)
			JOY_BUTTON_A, JOY_BUTTON_X: _druecke(wahl)
			JOY_BUTTON_B: _druecke(knoepfe().size() - 1)
	elif e is InputEventMouseButton and e.is_pressed() and (e as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		for i in knoepfe().size(): if _knopf(i).has_point((e as InputEventMouseButton).position): _druecke(i); return
	elif e is InputEventKey and e.is_pressed() and not e.is_echo():
		match (e as InputEventKey).physical_keycode:
			KEY_LEFT, KEY_A, KEY_UP, KEY_W: _rueck(-1)
			KEY_RIGHT, KEY_D, KEY_DOWN, KEY_S, KEY_TAB: _rueck(1)
			KEY_ENTER, KEY_KP_ENTER, KEY_SPACE, KEY_E: _druecke(wahl)
			KEY_ESCAPE: _druecke(knoepfe().size() - 1)
func _blatt() -> Rect2: return Rect2(size.x * .5 - 470., size.y * .5 - 250., 940., 500.)
func _knopf(i: int) -> Rect2: var b := _blatt(); return Rect2(b.position.x + 60. + i * 350., b.end.y - 104., 320., 62.)
func _process(dt: float) -> void:
	if not offen: return
	t += minf(dt / maxf(Engine.time_scale, .001), .05); wahl = clampi(wahl, 0, maxi(0, knoepfe().size() - 1)); queue_redraw(); if sp.stick: return
	for i in knoepfe().size(): if _knopf(i).has_point(get_local_mouse_position()) and Input.get_last_mouse_velocity().length() > 1.: wahl = i
func _draw() -> void:
	if not offen: return
	var F := sp.frisch; var a := 1. - pow(1. - clampf(t / .22, 0., 1.), 3.); draw_rect(Rect2(Vector2.ZERO, size), Color(SCHWARZ, .6 * a)); var B := _blatt(); draw_set_transform(Vector2(0., (1. - a) * 90.)); Bilder.kasten(self, B, HELL, 6., ROT, .03); var x := B.position.x + 60.; var y := B.position.y
	var kopf := "SUMI %s IS HERE" % F.neu if F.zustand in [Auffrischung.NEU, Auffrischung.LAEDT] else ("STARTING AGAIN" if F.zustand == Auffrischung.BEREIT else "THE UPDATE FAILED"); draw_string(laut, Vector2(x, y + 86.), Deutsch.t(kopf), HORIZONTAL_ALIGNMENT_LEFT, -1, 58, SCHWARZ)
	draw_string(wort, Vector2(x, y + 130.), Deutsch.t(("You have %s. The download is %d MB, your profile stays as it is." % [Auffrischung.version(), ceili(F.groesse / 1000000.)]) if F.zustand != Auffrischung.FEHLER else "You still have %s, and it still works." % Auffrischung.version()), HORIZONTAL_ALIGNMENT_LEFT, B.size.x - 110., 25, Color(.25, .25, .25))
	if F.zustand == Auffrischung.LAEDT:
		var r := Rect2(x, y + 220., B.size.x - 120., 34.); Bilder.kasten(self, r, Color(.8, .79, .77), 4., SCHWARZ, .3); Bilder.kasten(self, Rect2(r.position, Vector2(r.size.x * F.anteil(), r.size.y)), ROT, 0., HELL, .3); draw_string(wort, Vector2(x, y + 300.), Deutsch.t("%d%%. The game starts again by itself when it is done." % roundi(F.anteil() * 100.)), HORIZONTAL_ALIGNMENT_LEFT, -1, 27, SCHWARZ)
	elif F.zustand == Auffrischung.FEHLER: draw_string(wort, Vector2(x, y + 220.), Deutsch.t("%s. You can also get it from the page." % (F.grund.left(1).to_upper() + F.grund.substr(1))), HORIZONTAL_ALIGNMENT_LEFT, B.size.x - 110., 27, SCHWARZ)
	elif F.zustand == Auffrischung.NEU: for i in F.neues.size(): Bilder.raute(self, Vector2(x + 12., y + 191. + i * 42.), 8., true, ROT, HELL); draw_string(wort, Vector2(x + 36., y + 200. + i * 42.), Deutsch.t(F.neues[i]), HORIZONTAL_ALIGNMENT_LEFT, B.size.x - 150., 28, SCHWARZ)
	var K := knoepfe()
	for i in K.size(): var an := i == wahl; var r := _knopf(i); Bilder.kasten(self, r, SCHWARZ if an else Color(.86, .855, .84), 4., ROT if an else SCHWARZ, .2); draw_string(laut, r.position + Vector2(0., 43.), Deutsch.t(K[i][0]), HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 32, HELL if an else SCHWARZ)
	draw_set_transform(Vector2.ZERO)
