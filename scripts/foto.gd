class_name Foto extends Control
# Fotomodus: das Spiel steht, die Kamera fliegt frei. Mit film laeuft dabei der letzte Finisher in Zeitlupe, immer wieder, und laesst sich anhalten.
const BLICKE := [["as played", -1., 0.], ["white paper", 0., 0.], ["old paper", 1., 0.], ["negative", -1., 1.]]
var sp: Spiel; var offen := false; var film := false; var o := Vector3.ZERO; var w := 0.; var n := 0.; var fov := 27.; var t := 0.; var still := false; var selbst := false; var blick := 0; var gesagt := ""; var gesagtT := 9.; var _alt := {}; var zieht := false; var nimmt := false; var letztesBild: Image
func _ready() -> void: set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_IGNORE; visible = false; process_mode = PROCESS_MODE_ALWAYS
func auf(mitFilm := false) -> void:
	offen = true; visible = true; film = mitFilm; t = 0.; still = false; selbst = film; blick = 0; gesagtT = 9.; var k := sp.kam; _alt = friere(sp)
	if film: sp.film.los(); w = float(sp.film.band["yaw"]); n = -.2; fov = 30.; _umkreise(0.)
	else: o = k.global_position; var e := k.global_basis.get_euler(); w = e.y; n = e.x; fov = k.fov
	_lege()
func zu() -> void:
	if not offen: return
	offen = false; visible = false; if film: sp.film.schluss()
	_faerbe(0); taue(sp, _alt); sp.klang.spiel("blink", Vector3.ZERO, -14.)
# Spiel anhalten und nur noch die Kamera gelten lassen, nachher alles wie vorher (auch fuer mangaseite.gd)
static func friere(s: Spiel) -> Dictionary:
	var k := s.kam; var a := {"x": k.global_transform, "fov": k.fov, "near": k.near, "farbe": 1. if Einst.w["pergament"] or s.argumente.has("pergament") else 0., "umkehr": s.blatt.get_shader_parameter("umkehr")}
	s.get_tree().paused = true; s.anzeige.visible = true; s.anzeige.nurFoto(true); k.near = .25; s.blatt.set_shader_parameter("umkehr", 0.); s.blatt.set_shader_parameter("fokus", 0.); for v in s.verdeck: v.set_shader_parameter("spieler", Vector3(0, -50, 0))
	return a
static func taue(s: Spiel, a: Dictionary) -> void:
	var k := s.kam; k.global_transform = a["x"]; k.fov = a["fov"]; k.near = a["near"]; s.blatt.set_shader_parameter("umkehr", a["umkehr"]); s.anzeige.nurFoto(false); s.get_tree().paused = false
func _umkreise(dt: float) -> void: w += dt * .16; var m := sp.film.mitte(); var b := Basis(Vector3.UP, w) * Basis(Vector3.RIGHT, n); o = m + b.z * 6.4
func _lege() -> void: o.x = clampf(o.x, -17., 17.); o.z = clampf(o.z, -17., 20.); o.y = clampf(o.y, .25, 16.); n = clampf(n, -1.5, 1.2); sp.kam.global_transform = Transform3D(Basis(Vector3.UP, w) * Basis(Vector3.RIGHT, n), o); sp.kam.fov = fov
func _faerbe(i: int) -> void: blick = i; var B: Array = BLICKE[i]; RenderingServer.global_shader_parameter_set("farbe", float(B[1]) if float(B[1]) >= 0. else float(_alt["farbe"])); sp.blatt.set_shader_parameter("umkehr", B[2])
static func _ax(a: JoyAxis) -> float:
	var s := 0.
	for p in Input.get_connected_joypads():
		var x := Input.get_joy_axis(p, a); if absf(x) > absf(s): s = x
	return s if absf(s) > .18 else 0.
func _process(dt: float) -> void:
	if not offen: return
	var e := minf(dt / maxf(Engine.time_scale, .001), .05); t += e; gesagtT += e; if film: sp.film.lauf(dt); sp.klang.dumpf = 0.
	var v := Vector3(Input.get_axis("links", "rechts"), 0, Input.get_axis("vor", "zurueck")); var h := float(Input.is_physical_key_pressed(KEY_E)) - float(Input.is_physical_key_pressed(KEY_Q)) + _knopf(JOY_BUTTON_RIGHT_SHOULDER) - _knopf(JOY_BUTTON_LEFT_SHOULDER); var z := _ax(JOY_AXIS_TRIGGER_LEFT) - _ax(JOY_AXIS_TRIGGER_RIGHT); var d := Vector2(_ax(JOY_AXIS_RIGHT_X), _ax(JOY_AXIS_RIGHT_Y))
	if v.length() > .1 or absf(h) > .1 or d.length() > .1: selbst = false
	if selbst: _umkreise(e)
	else: var s := 5.5 * (2.2 if Input.is_physical_key_pressed(KEY_SHIFT) else 1.); o += (Basis(Vector3.UP, w) * v + Vector3(0, h, 0)) * s * e; w -= d.x * 1.8 * e; n -= d.y * 1.4 * e
	fov = clampf(fov + z * 26. * e, 10., 70.); _lege(); queue_redraw()
static func _knopf(b: JoyButton) -> float:
	for p in Input.get_connected_joypads(): if Input.is_joy_button_pressed(p, b): return 1.
	return 0.
func ereignis(e: InputEvent) -> void:
	if t < .15: return
	var k := (e as InputEventKey).physical_keycode if e is InputEventKey and e.is_pressed() and not e.is_echo() else KEY_NONE; var b := (e as InputEventJoypadButton).button_index if e is InputEventJoypadButton and e.is_pressed() else JOY_BUTTON_INVALID
	if e is InputEventMouseButton:
		var m := e as InputEventMouseButton
		match m.button_index:
			MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT: zieht = m.pressed
			MOUSE_BUTTON_WHEEL_UP: fov = maxf(10., fov - 2.)
			MOUSE_BUTTON_WHEEL_DOWN: fov = minf(70., fov + 2.)
	elif e is InputEventMouseMotion and zieht: selbst = false; var r := (e as InputEventMouseMotion).relative * .0032 * fov / 30.; w += r.x; n += r.y
	elif k == KEY_ESCAPE or b in [JOY_BUTTON_B, JOY_BUTTON_START]: zu()
	elif k in [KEY_SPACE, KEY_ENTER] or b == JOY_BUTTON_A: knipse()
	elif k == KEY_F or b == JOY_BUTTON_Y: _faerbe((blick + 1) % BLICKE.size()); sage("look: " + str(BLICKE[blick][0]))
	elif k == KEY_H or b == JOY_BUTTON_BACK: still = not still
	elif film and (k == KEY_R or b == JOY_BUTTON_X): sp.film.halte(not sp.film.haelt)
func sage(s: String) -> void: gesagt = s; gesagtT = 0.
# Ein Bild ohne Schrift, dann auf die Platte oder als Herunterladen im Browser
func knipse() -> void:
	if nimmt: return
	nimmt = true; visible = false
	if DisplayServer.get_name() == "headless": await get_tree().process_frame; await get_tree().process_frame
	else: await RenderingServer.frame_post_draw; await RenderingServer.frame_post_draw; letztesBild = get_viewport().get_texture().get_image()
	visible = offen; nimmt = false; sage(sichere(sp, letztesBild)); if letztesBild == null: return
	sp.klang.spiel("ting", Vector3.ZERO, -6., 1.3)
# Auf die Platte oder als Herunterladen im Browser. Zurueck kommt, was dazu zu sagen ist
static func sichere(s: Spiel, b: Image) -> String:
	if b == null: return "no picture here"
	var z := Time.get_datetime_string_from_system().replace(":", "-").replace("T", "_"); var n_ := "sumi_%s_%03d.png" % [z, Time.get_ticks_msec() % 1000]
	if OS.has_feature("web"): JavaScriptBridge.download_buffer(b.save_png_to_buffer(), n_, "image/png"); return "saved to your downloads"
	var d := OS.get_system_dir(OS.SYSTEM_DIR_PICTURES) if not s.pruefung else ""; d = (d + "/Sumi") if d != "" else "user://bilder"; DirAccess.make_dir_recursive_absolute(d); return "saved to Pictures / Sumi" if b.save_png(d + "/" + n_) == OK else "could not save the picture"
func _draw() -> void:
	if gesagtT < 2.4: var f := Bilder.schrift("wort"); var b := f.get_string_size(Deutsch.t(gesagt), HORIZONTAL_ALIGNMENT_LEFT, -1, 28).x; var a := 1. - smoothstep(2., 2.4, gesagtT); Bilder.kasten(self, Rect2(size.x * .5 - b * .5 - 26., 46., b + 52., 54.), Color(.03, .03, .03, .9 * a), 3., Color(.96, .955, .945, a), .3); draw_string(f, Vector2(size.x * .5 - b * .5, 82.), Deutsch.t(gesagt), HORIZONTAL_ALIGNMENT_LEFT, -1, 28, Color(.96, .955, .945, a))
	if still: return
	var A := sp.anzeige; var S := sp.stick; var L: Array = [[A.pad("Stick") if S else Tasten.wege(), "move"], [A.pad("RS") if S else "Drag", "turn"], [A.pad("RB") if S else "E Q", "up, down"], [A.pad("RT") if S else "Wheel", "zoom"]]
	var M: Array = [[A.pad("A") if S else "Space", "take picture"], [A.pad("Y") if S else "F", "look"]]; if film: M.append([A.pad("X") if S else "R", "play" if sp.film.haelt else "freeze"])
	M.append_array([[A.pad("View") if S else "H", "hide this"], [A.pad("B") if S else "Esc", "back"]]); A.tasten(self, L, Vector2(size.x * .5, size.y - 122.)); A.tasten(self, M, Vector2(size.x * .5, size.y - 50.))
	if film: var r := Rect2(size.x * .5 - 260., size.y - 186., 520., 8.); draw_rect(r.grow(3.), Color(.03, .03, .03, .9)); draw_rect(Rect2(r.position, Vector2(r.size.x * clampf(sp.film.t / sp.film.dauer(), 0., 1.), 8.)), Color(.86, .05, .05))
