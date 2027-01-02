class_name Ausklang extends Control
# Die drei Schluesse. Ein einziger Pinselzug laeuft ueber leeres Papier: ein geschlossener Kreis, ein offener, oder einer, aus dem ein neues Gesicht wird
const SCHWARZ := Color(.03, .03, .03); const HELL := Color(.965, .955, .93); const ROT := Color(.78, .02, .04); const TEMPO := 46.
const TEXT := {
	"vollendet": ["THE LAST STROKE", ["You sign in the corner. It turns out you have a name.", "The rain over the village stops in the air. The Heron's foot never touches the water.", "The Ink Seller is holding out a coin. He will always be holding out a coin.", "It is finished. It is beautiful. Nothing in it will ever happen again.", "People stand in front of it for a long time and do not know why they are crying.", "And one evening a child reaches past the rope, and touches the fox."]],
	"offen": ["LEFT OPEN", ["You put the brush down beside his. It is still wet.", "The last corner stays white. Anyone could walk out of it. Anyone could walk in.", "The Shogun takes off his helmet. He has waited a long time for nothing to happen.", "Over the pass it is snowing. It lands, this time.", "In the studio seven old tools are arguing about who talked too much.", "It is not finished. That is how you can tell that it is alive."]],
	"weiter": ["WHOSE HAND", ["The handle is warm. It fits. All the others knew before you did.", "You look up, out of the picture. There is a table. There is a lamp. There is snow on the window.", "On the table lies an empty sheet.", "You do not paint a warrior. You do not paint a gate.", "You paint a fox. It takes all winter. You leave the face for last.", "Somewhere below your hand a road begins, and someone gets up."]]}
var sp: Spiel; var offen := false; var wie := ""; var i := 0; var t := 0.; var zT := 0.; var danach := Callable(); var laut := Bilder.schrift("laut"); var wort := Bilder.schrift("wort")
func _ready() -> void: set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_IGNORE; visible = false; z_index = 5
func auf(w: String, d := Callable()) -> void: wie = w; i = 0; t = 0.; zT = -1.4; danach = d; offen = true; visible = true; sp.klang.spiel("gong", Vector3.ZERO, -2., .7); sp.klang.ziel = 0.; sp.klang.titel = true
func leere() -> void: danach = Callable(); if offen: offen = false; visible = false; sp.klang.titel = false
func zu() -> void:
	if not offen: return
	offen = false; visible = false; sp.klang.titel = false; var d := danach; danach = Callable(); if d.is_valid(): d.call()
func _zeilen() -> Array: return TEXT[wie][1]
func weiter() -> void:
	if t < .8: return
	if i < _zeilen().size() and zT * TEMPO < Deutsch.t(_zeilen()[i]).length(): zT = 99.; return
	if i >= _zeilen().size():
		if zT > .8: zu()
		return
	i += 1; zT = 0.; sp.klang.spiel("blink" if i < _zeilen().size() else "gong", Vector3.ZERO, -12. if i < _zeilen().size() else -3.)
func ereignis(e: InputEvent) -> void:
	if e.is_action_pressed("pause"): zu()
	elif e is InputEventKey and (e as InputEventKey).pressed and not e.is_echo() and (e as InputEventKey).physical_keycode in [KEY_ENTER, KEY_KP_ENTER]: weiter()
	elif Tasten.ja(e) or e.is_action_pressed("iai"): weiter()
func _process(dt: float) -> void:
	if not offen: return
	var e := minf(dt / maxf(Engine.time_scale, .001), .05); t += e; zT += e; queue_redraw()
# Der Kreis waechst mit den Saetzen
func _kreis(o: Vector2, r: float, voll: float) -> void:
	var u := clampf((i + clampf(zT / 2.4, 0., 1.)) / _zeilen().size(), 0., 1.) * voll; var n := maxi(2, int(u * 130)); var A := PackedVector2Array(); var B := PackedVector2Array(); var f := ROT if wie == "weiter" else SCHWARZ
	for k in n + 1:
		var w := float(k) / 130.; if w > u: w = u
		var a := 1.9 + w * TAU; var b := r * .085 * (.35 + 1.1 * pow(sin(PI * clampf(.12 + .8 * w, 0., 1.)), .8)) * (1. + .1 * sin(w * 61.)) * (1. - .55 * smoothstep(.75, 1., w)); var q := Vector2(cos(a), sin(a)) * (1. + .018 * sin(a * 2. + .7)); A.append(o + q * (r + b)); B.append(o + q * (r - b))
	for k in n: for d: PackedVector2Array in [PackedVector2Array([A[k], A[k + 1], B[k + 1]]), PackedVector2Array([A[k], B[k + 1], B[k]])]: if absf((d[1] - d[0]).cross(d[2] - d[0])) > .8: draw_colored_polygon(d, f)
	for k in 5: var w := u * (.3 + .16 * k); var a := 1.9 + w * TAU; var q := Vector2(cos(a), sin(a)); draw_arc(o, r * (1.02 - .025 * k), a, a + .5 * u, 20, Color(HELL, .55), 1.6, true)      # trockene Haare im Strich
func _draw() -> void:
	if not offen: return
	var a := smoothstep(0., 1.1, t); draw_rect(Rect2(Vector2.ZERO, size), Color(HELL, a)); if a < .5: return
	var o := Vector2(size.x * .5, size.y * .39); var r := size.y * .25; _kreis(o, r, {"vollendet": 1.02, "offen": .84, "weiter": 1.}[wie]); var Z := _zeilen(); var fertig_ := i >= Z.size(); var s := clampf((i - 1 + clampf(zT / 1.2, 0., 1.)) / 3., 0., 1.)
	if s > 0. and wie == "weiter": _fuchs(o, r * .8, s)
	elif s > 0.:
		for k in Stimmen.striche.size(): Gesicht.strich(self, k, Stimmen.striche[k], o, r * .82, clampf(s * 7. - k, 0., 1.), Gesicht.farbe(k))      # das eigene Gesicht, Strich um Strich
	if wie == "vollendet" and i >= 3: var g := o + Vector2(r * .95, r * .86); draw_rect(Rect2(g, Vector2(74, 74)), ROT); draw_texture_rect_region(Bilder.hol("zeichen"), Rect2(g + Vector2(5, 5), Vector2(64, 64)), Rect2(2 * 256, 15 * 256, 256, 256), HELL)
	if not fertig_ and zT > 0.:
		var z: String = Deutsch.t(Z[i]); var g := int(Bilder.g(38.)); var P := TextParagraph.new(); P.add_string(z, wort, g); P.width = size.x * .76; var rest := int(zT * TEMPO); var y := size.y * .78
		for k in P.get_line_count(): var b := P.get_line_range(k); var st := z.substr(b.x, b.y - b.x); var br := wort.get_string_size(st, HORIZONTAL_ALIGNMENT_LEFT, -1, g).x; draw_string(wort, Vector2(size.x * .5 - br * .5, y), st.substr(0, clampi(rest - b.x, 0, st.length())), HORIZONTAL_ALIGNMENT_LEFT, -1, g, SCHWARZ); y += g * 1.35
	if fertig_: var f := 1. - pow(1. - clampf(zT / .5, 0., 1.), 3.); var b := laut.get_string_size(Deutsch.t(TEXT[wie][0]), HORIZONTAL_ALIGNMENT_LEFT, -1, 110).x; var x := size.x * .5 - b * .5 + (1. - f) * 900.; Bilder.kasten(self, Rect2(x - 44., size.y * .8 - 104., b + 88., 132.), SCHWARZ, 6., HELL, .2); draw_string(laut, Vector2(x, size.y * .8), Deutsch.t(TEXT[wie][0]), HORIZONTAL_ALIGNMENT_LEFT, -1, 110, HELL)
	sp.anzeige.tasten(self, [sp.anzeige._t("hieb", "next")], Vector2(size.x * .5, size.y - 46.), smoothstep(1.2, 1.8, t))
# Ein Fuchs aus sechs Zuegen, das Gesicht bleibt leer
func _fuchs(o: Vector2, g: float, s: float) -> void:
	var F := [[[Vector2(-.5, -.1), Vector2(-.46, -.72), Vector2(-.16, -.38)], .09], [[Vector2(.16, -.38), Vector2(.46, -.72), Vector2(.5, -.1)], .09], [[Vector2(-.16, -.38), Vector2(0, -.42), Vector2(.16, -.38)], .05], [[Vector2(-.5, -.1), Vector2(-.34, .24), Vector2(-.04, .56)], .08], [[Vector2(.5, -.1), Vector2(.34, .24), Vector2(.04, .56)], .08], [[Vector2(-.05, .5), Vector2(0, .57), Vector2(.05, .5)], .09]]
	for k in F.size(): Gesicht.zug(self, F[k][0], F[k][1], o, g, 1., clampf(s * F.size() - k, 0., 1.), SCHWARZ)
