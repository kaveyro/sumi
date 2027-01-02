class_name Waffenwahl extends Control
# Die Waffenkammer als Seite: links die Waffe gross, rechts was sie kann, beide Haltungen und wie The Inkstone sie umschmieden wuerde. Unten alle
const SCHWARZ := Color(.03, .03, .03); const HELL := Color(.96, .955, .945); const ROT := Color(.8, .02, .04); const GRAU := Color(.36, .35, .34); const JADE := Color(.05, .62, .45)
# Was die Balken zeigen: [Name, Schluessel, kleinster, groesster Wert]
const WERTE := [["Damage", "schaden", .4, 1.75], ["Speed", "tempo", .6, 1.45], ["Reach", "weite", .6, 1.8], ["Breaks stances", "bruch", .5, 2.6], ["Deflect window", "fenster", .55, 1.15]]
# Ein Satz dazu, fuer wen sie taugt
const RAT := {"katana": "Start here. It forgives, and it teaches the parry.", "nodachi": "For crowds and shields. Commit, or do not swing.", "kodachi": "Stay close, dash often, finish often.", "kusarigama": "Keep them at arm's length, then pull one in.", "faecher": "Archers hate it. So does anyone who throws things.", "pinsel": "Draw first, then let them come to you.", "bogen": "Keep your distance, and let go when it flashes."}
var sp: Spiel; var offen := false; var t := 0.; var wahl := 0; var form := 0; var laut := Bilder.schrift("laut"); var wort := Bilder.schrift("wort"); var W: Array = Werk.WAFFEN.keys(); var _halt := false; var dreh := 0.; var wt := 0.
var bilder: Array[SubViewport] = []; var gelenk: Array[Node3D] = []; var zeichen := Control.new(); var vorn := Control.new(); var oben := Control.new()
func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_IGNORE; visible = false; z_index = 6
	zeichen.material = Bilder.stoff("tusche2d", 0, {"rausch": Bilder.hol("rausch")}); vorn.material = Bilder.stoff("waffenbild")
	for c: Control in [zeichen, vorn, oben]: c.set_anchors_and_offsets_preset(PRESET_FULL_RECT); c.mouse_filter = MOUSE_FILTER_IGNORE; add_child(c)
	zeichen.draw.connect(_zeichen); vorn.draw.connect(_waffen); oben.draw.connect(_oben)
func _baue() -> void:
	if not bilder.is_empty(): return
	for w: String in W:
		var v := SubViewport.new(); v.own_world_3d = true; v.transparent_bg = true; v.size = Vector2i(1000, 1000); v.msaa_3d = Viewport.MSAA_4X; v.render_target_update_mode = SubViewport.UPDATE_DISABLED; add_child(v); var k := Camera3D.new(); k.projection = Camera3D.PROJECTION_ORTHOGONAL; k.size = 2.15; k.cull_mask = 0x7ffff; k.position = Vector3(0, 0, 4); v.add_child(k); var l := DirectionalLight3D.new(); l.rotation = Vector3(-.7, .6, 0); v.add_child(l)
		var g := Node3D.new(); v.add_child(g); var m := MeshInstance3D.new(); var n: String = Werk.WAFFEN[w]["netz"]; m.mesh = Modell.netz(n, Modell.lade(n)); m.material_override = Koerper.material(); var a := m.mesh.get_aabb(); var s := 1.9 / maxf(a.size.z, maxf(a.size.y, a.size.x)); m.scale = Vector3.ONE * s; m.position = -(a.position + a.size * .5) * s; g.add_child(m); bilder.append(v); gelenk.append(g)
func auf(w := "") -> void:
	_baue(); offen = true; visible = true; t = 0.; wt = 0.; wahl = maxi(0, W.find(w if w != "" else Werk.waffe)); form = Werk.form(W[wahl]); get_tree().paused = true; sp.klang.spiel("zieh", Vector3.ZERO, -8., .9); for i in bilder.size(): bilder[i].render_target_update_mode = SubViewport.UPDATE_ALWAYS if i == wahl else SubViewport.UPDATE_ONCE; _stelle(i)
func zu() -> void:
	if not offen: return
	offen = false; visible = false; get_tree().paused = false; sp.klang.spiel("blink", Vector3.ZERO, -14.); for v in bilder: v.render_target_update_mode = SubViewport.UPDATE_DISABLED
func _stelle(i: int) -> void: gelenk[i].basis = Basis(Vector3.BACK, .62) * Basis(Vector3.UP, -PI / 2.) * Basis(Vector3.BACK, sin(dreh) * .5 + .35)
func waffe() -> String: return W[wahl]
func _ruecke(d: int) -> void: _waehle(posmod(wahl + d, W.size()))
func _waehle(i: int) -> void:
	if i == wahl: return
	bilder[wahl].render_target_update_mode = SubViewport.UPDATE_ONCE; wahl = i; bilder[i].render_target_update_mode = SubViewport.UPDATE_ALWAYS; form = Werk.form(W[i]); wt = 0.; sp.klang.spiel("blink", Vector3.ZERO, -12.)
func _haltung(f: int) -> void: if f != form: form = f; sp.klang.spiel("blink", Vector3.ZERO, -12., 1.2)
# Nehmen, freischalten oder die Haltung wechseln
func nimm() -> void:
	var w := waffe(); var L := sp.lauf
	if not Werk.darf(w):
		if not Werk.kaufe(w): sp.klang.spiel("leer", Vector3.ZERO, -4.); wt = 0.; return
		sp.klang.spiel("bruch", Vector3.ZERO, -6.); sp.anzeige.meldung(Werk.WAFFEN[w]["name"], "Yours now.", true)
	if form == 1 and not Werk.form_frei(w): sp.klang.spiel("leer", Vector3.ZERO, -4.); return
	if form == 1: Werk.formen[w] = true
	else: Werk.formen.erase(w)
	Werk.waffe = w; Werk.sichere(); sp.ninja.ruestung(w); sp.klang.spiel("zieh", Vector3.ZERO); sp.funke(sp.ninja.global_position + Vector3(0, 1.2, 0), 1.6, Spiel.JADE); L.neue_orte(); zu()
# Was unter dem Knopf passiert: [Wort, geht es, Grund]
func lage() -> Array:
	var w := waffe()
	if not Werk.darf(w):
		var p := int(Werk.WERKE[w][2])
		if not Werk.offen(w): return ["LOCKED", false, "Unlock the %s first." % Werk.braucht(w) if Werk.WERKE.has(Werk.WERKE[w][3]) else "The Painter still holds it. Bring him to his knees."]
		return ["UNLOCK  %d" % p, Werk.pigment >= p, "You have %d pigment." % Werk.pigment if Werk.pigment >= p else "You have %d pigment, %d short. Every run brings some." % [Werk.pigment, p - Werk.pigment]]
	if form == 1 and not Werk.form_frei(w): return ["SEALED", false, "Win a boss duel with it to learn this stance."]
	if sp.ninja.waffe == w and Werk.form(w) == form: return ["KEEP IT", true, "This is what you carry."]
	return ["TAKE IT" if sp.ninja.waffe != w else "CHANGE STANCE", true, ""]
func wert(k: String, f: int) -> float: var w := waffe(); var H: Dictionary = Formen.HALTUNG[w]; return float(H[k]) if f == 1 and H.has(k) else float(Werk.WAFFEN[w][k])
func ereignis(e: InputEvent) -> void:
	if t < .15: return
	if e.is_action_pressed("pause"): zu(); return
	if e is InputEventJoypadButton and e.is_pressed():
		match (e as InputEventJoypadButton).button_index:
			JOY_BUTTON_B: zu()
			JOY_BUTTON_A, JOY_BUTTON_X: nimm()
			JOY_BUTTON_DPAD_LEFT, JOY_BUTTON_LEFT_SHOULDER: _ruecke(-1)
			JOY_BUTTON_DPAD_RIGHT, JOY_BUTTON_RIGHT_SHOULDER: _ruecke(1)
			JOY_BUTTON_DPAD_UP: _haltung(0)
			JOY_BUTTON_DPAD_DOWN: _haltung(1)
			JOY_BUTTON_Y: _haltung(1 - form)
		return
	if e is InputEventJoypadMotion:
		var m := e as InputEventJoypadMotion; if m.axis not in [JOY_AXIS_LEFT_Y, JOY_AXIS_LEFT_X]: return
		if absf(m.axis_value) < .35: _halt = false
		elif absf(m.axis_value) > .6 and not _halt:
			_halt = true; if m.axis == JOY_AXIS_LEFT_X: _ruecke(1 if m.axis_value > 0. else -1)
			else: _haltung(1 if m.axis_value > 0. else 0)
		return
	if e is InputEventMouseButton:
		if not e.is_pressed(): return
		var b := (e as InputEventMouseButton).button_index; var p := (e as InputEventMouseButton).position
		if b in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]: _ruecke(-1 if b == MOUSE_BUTTON_WHEEL_UP else 1)
		elif b == MOUSE_BUTTON_LEFT:
			for i in W.size(): if _feld(i).has_point(p): _waehle(i); return
			for i in 2: if _karte(i).has_point(p): _haltung(i); return
			if _knopf().has_point(p): nimm()
		return
	if e is InputEventKey and (e as InputEventKey).pressed:
		match (e as InputEventKey).physical_keycode:
			KEY_ENTER, KEY_SPACE, KEY_E: if not e.is_echo(): nimm()
			KEY_TAB: if not e.is_echo(): _haltung(1 - form)
			KEY_UP, KEY_W: _haltung(0)
			KEY_DOWN, KEY_S: _haltung(1)
			KEY_LEFT, KEY_A: _ruecke(-1)
			KEY_RIGHT, KEY_D: _ruecke(1)
func _rechts() -> float: return size.x * .46
func _feld(i: int) -> Rect2: var b := (size.x * .46 - 130.) / float(W.size()); return Rect2(70. + i * b, size.y - 250., b - 12., 130.)
func _karte(i: int) -> Rect2: var b := (size.x - _rechts() - 90.) * .5; return Rect2(_rechts() + i * b, 468., b - 18., 176.)
func _knopf() -> Rect2: return Rect2(_rechts(), size.y - 172., 360., 66.)
func _process(dt: float) -> void:
	if not offen: return
	var e := minf(dt / maxf(Engine.time_scale, .001), .05); t += e; wt += e; dreh += e * .8; _stelle(wahl); queue_redraw(); for c: Control in [zeichen, vorn, oben]: c.queue_redraw()
func _s(f: Font, o: Vector2, s: String, g: int, c: Color, lage_ := HORIZONTAL_ALIGNMENT_LEFT, b := -1.) -> void: draw_string(f, o, Deutsch.t(s), lage_, b, g, c)
func _absatz(o: Vector2, s: String, g: int, c: Color, b: float, n := 3) -> float: draw_multiline_string(wort, o, Deutsch.t(s), HORIZONTAL_ALIGNMENT_LEFT, b, g, n, c); return wort.get_multiline_string_size(Deutsch.t(s), HORIZONTAL_ALIGNMENT_LEFT, b, g, n).y
func _bild(i: int, r: Rect2, grau: bool) -> void: vorn.draw_texture_rect(bilder[i].get_texture(), r, false, Color(.3, .3, .3) if grau else Color.WHITE)
func _blatt(a: float) -> Rect2: return Rect2(70. - (1. - a) * 900., 120., size.x * .46 - 142., size.y - 400.)
func _zug() -> float: return 1. - pow(1. - clampf(t / .22, 0., 1.), 3.)
func _zeichen() -> void:
	if not offen: return
	var m := _blatt(_zug()).get_center() - Vector2(0., 92.); var nr: int = Werk.WAFFEN[waffe()]["zeichen"]; zeichen.draw_texture_rect_region(Bilder.hol("zeichen"), Rect2(m - Vector2(270., 270.), Vector2(540., 540.)), Rect2((nr % 4) * 256, (nr / 4) * 256, 256, 256), Color(.9, .74, .7))
func _waffen() -> void:
	if not offen: return
	var P := _blatt(_zug()); var m := P.get_center() - Vector2(0., 92.); var c := 1. - pow(1. - clampf(wt / .2, 0., 1.), 3.); var g := (P.size.y - 190.) * (1.12 + .06 * (1. - c)); var da := Werk.darf(waffe()); _bild(wahl, Rect2(m - Vector2(g, g) * .5 + Vector2((1. - c) * 130., 0.), Vector2(g, g)), not da)
	for i in W.size(): var r := _feld(i); r.position.y += (1. - _zug()) * 300.; var k := minf(r.size.x, r.size.y) * 1.06; _bild(i, Rect2(r.get_center() - Vector2(k, k) * .5, Vector2(k, k)), not Werk.darf(W[i]))
func _oben() -> void:
	if not offen: return
	var a := _zug(); var P := _blatt(a); var da := Werk.darf(waffe())
	if not da: var s0 := "UNLOCK IT TO CARRY IT"; var b0 := laut.get_string_size(Deutsch.t(s0), HORIZONTAL_ALIGNMENT_LEFT, -1, 26).x; Bilder.kasten(oben, Rect2(P.end.x - b0 - 66., P.position.y + 20., b0 + 40., 42.), ROT, 3., SCHWARZ, .2); _o(laut, Vector2(P.end.x - b0 - 46., P.position.y + 50.), s0, 26, HELL)
	# Drei Aufgaben, drei Schlaege
	for i in 3:
		var A: Array = Waffenprobe.ALLE[waffe()][i]; var fr := Waffenprobe.frei(waffe(), i); var r := Rect2(P.position.x + 18., P.end.y - 204. + i * 62., P.size.x - 36., 56.); Bilder.kasten(oben, r, SCHWARZ, 0., SCHWARZ, .04); Bilder.raute(oben, r.position + Vector2(24., 28.), 10., fr, Spiel_gold(), HELL)
		_o(laut, r.position + Vector2(48., 25.), str(A[0]).to_upper(), 23, HELL if fr else Color(.8, .79, .77)); var l2: String = str(A[1]) if fr else str(A[5]); _o(wort, r.position + Vector2(48., 47.), l2, _gr(l2, 20, r.size.x - 62.), Color(.86, .855, .84))
		var re: String = {"pause": "AFTER A PAUSE", "antwort": "AFTER A DEFLECT", "siegel": "AFTER A SEAL DASH"}[A[2]] if fr else "%d / %d" % [Waffenprobe.zahl(waffe(), i), A[4]]; var rb := laut.get_string_size(Deutsch.t(re), HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x; _o(laut, r.position + Vector2(r.size.x - rb - 16., 25.), re, 20, Color(.1, .85, .6) if fr else Color(.95, .72, .2))
	for i in W.size():
		var r := _feld(i); r.position.y += (1. - a) * 300.; var frei := Werk.darf(W[i])
		if sp.ninja.waffe == W[i]: Bilder.raute(oben, r.position + Vector2(r.size.x - 10., 12.), 11., true, JADE)
		if not frei: var ps := str(Werk.WERKE[W[i]][2]) if Werk.offen(W[i]) else "-"; var pb := laut.get_string_size(Deutsch.t(ps), HORIZONTAL_ALIGNMENT_LEFT, -1, 23).x; Bilder.kasten(oben, Rect2(r.end.x - pb - 24., r.end.y - 32., pb + 18., 28.), Color(.95, .72, .2), 0., HELL, .15); _o(laut, Vector2(r.end.x - pb - 15., r.end.y - 10.), ps, 23, SCHWARZ)
func Spiel_gold() -> Color: return Color(.95, .72, .2)
func _gr(s: String, g: int, b: float) -> int:
	while g > 14 and wort.get_string_size(Deutsch.t(s), HORIZONTAL_ALIGNMENT_LEFT, -1, g).x > b: g -= 1
	return g
func _o(f: Font, o: Vector2, s: String, g: int, c: Color) -> void: oben.draw_string(f, o, Deutsch.t(s), HORIZONTAL_ALIGNMENT_LEFT, -1, g, c)
func _draw() -> void:
	if not offen: return
	var a := 1. - pow(1. - clampf(t / .22, 0., 1.), 3.); var c := 1. - pow(1. - clampf(wt / .2, 0., 1.), 3.); var w := waffe(); var D: Dictionary = Werk.WAFFEN[w]; draw_rect(Rect2(Vector2.ZERO, size), Color(SCHWARZ, .95))
	# Die Waffe auf hellem Papier, dahinter ihr Zeichen und Strahlen
	var P := _blatt(a); Bilder.kasten(self, P, HELL, 6., ROT, .03); var m := P.get_center() - Vector2(0., 92.); for i in 26:
		var v := Vector2.from_angle(i * TAU / 26. + .04 * sin(i * 7.)); var l0 := 300. + 40. * sin(i * 3.3); var l1 := minf(P.size.x * .49 / maxf(absf(v.x), .001), (P.size.y * .49 - 92.) / maxf(absf(v.y), .001)); var q := v.orthogonal(); if l1 > l0: draw_colored_polygon(PackedVector2Array([m + v * l0, m + v * l1 + q * 7., m + v * l1 - q * 7.]), Color(SCHWARZ, .13))
	# Alle unten
	for i in W.size():
		var r := _feld(i); r.position.y += (1. - a) * 300.; var an := i == wahl; var frei := Werk.darf(W[i]); Bilder.kasten(self, r, HELL if an else Color(.74, .735, .72) if frei else Color(.3, .3, .3), 5. if an else 0., ROT, .08)
	# Was sie kann
	var x := _rechts() + (1. - a) * 900.; var br := size.x - _rechts() - 90.; _s(laut, Vector2(x, 176.), str(D["name"]).to_upper(), 76, HELL); var nb := laut.get_string_size(Deutsch.t(str(D["name"]).to_upper()), HORIZONTAL_ALIGNMENT_LEFT, -1, 76).x
	var n := (Formen.HALTUNG[w]["folge"] as Array).size() if form == 1 else (D["folge"] as Array).size(); _s(wort, Vector2(x + nb + 26., 172.), "%d-blow chain" % n, 26, Color(.72, .71, .69)); _absatz(Vector2(x, 216.), str(D["zeile"]), 28, HELL, br, 2)
	for i in WERTE.size():
		var y := 292. + i * 32.; var f := clampf((wert(WERTE[i][1], form) - float(WERTE[i][2])) / (float(WERTE[i][3]) - float(WERTE[i][2])), .04, 1.); var f0 := clampf((wert(WERTE[i][1], 0) - float(WERTE[i][2])) / (float(WERTE[i][3]) - float(WERTE[i][2])), .04, 1.); _s(wort, Vector2(x, y), WERTE[i][0], 24, Color(.86, .855, .84)); var R := Rect2(x + 230., y - 17., br - 250., 15.); Bilder.kasten(self, R, Color(.24, .24, .24), 0., HELL, .6); Bilder.kasten(self, Rect2(R.position, Vector2(R.size.x * f * c, R.size.y)), HELL if absf(f - f0) < .01 else (Color(.1, .8, .58) if f > f0 else Color(.9, .25, .2)), 0., HELL, .6)
		if form == 1 and absf(f - f0) > .01: draw_rect(Rect2(R.position.x + R.size.x * f0, R.position.y - 5., 3., R.size.y + 10.), HELL)
	for i in 2:
		var r := _karte(i); r.position.x += (1. - a) * 900.; var an := i == form; var frei := i == 0 or Werk.form_frei(w); Bilder.kasten(self, r, HELL if an else Color(.15, .15, .15), 4. if an else 2., ROT if an else Color(.4, .4, .4), .05); var f := SCHWARZ if an else Color(.86, .855, .84); _s(laut, r.position + Vector2(22., 42.), "FIRST STANCE" if i == 0 else str(Formen.HALTUNG[w]["haltung"]).to_upper(), 30, f)
		if not frei: _s(laut, r.position + Vector2(0., 40.), "SEALED", 22, ROT if an else Color(1., .36, .3), HORIZONTAL_ALIGNMENT_RIGHT, r.size.x - 22.)
		_absatz(r.position + Vector2(22., 76.), RAT[w] if i == 0 else str(Formen.HALTUNG[w]["satz"]) + ("" if frei else " Win a boss duel with it."), 23, f, r.size.x - 48., 4)
	# Wie man sie unterwegs umschmieden kann
	_s(laut, Vector2(x, 690.), "REFORGED ON THE ROAD", 24, Color(.95, .72, .2)); var y := 726.
	for id: String in Lauf.GABEN:
		var G: Array = Lauf.GABEN[id]; if G[0] != Lauf.UMBAU or G.size() < 6 or G[5] != w: continue
		Bilder.raute(self, Vector2(x + 10., y - 8.), 8., false, HELL, SCHWARZ); _s(laut, Vector2(x + 30., y), str(G[1]).to_upper(), 24, HELL); var gb := laut.get_string_size(Deutsch.t(str(G[1]).to_upper()), HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x; var gr := 23; while gr > 17 and wort.get_string_size(Deutsch.t(G[3]), HORIZONTAL_ALIGNMENT_LEFT, -1, gr).x > br - gb - 52.: gr -= 1
		_s(wort, Vector2(x + 48. + gb, y), G[3], gr, Color(.8, .795, .78)); y += 38.
	var La := lage(); var K := _knopf(); K.position.x += (1. - a) * 900.; Bilder.kasten(self, K, (HELL if La[1] else Color(.34, .34, .34)), 5., ROT if La[1] else Color(.5, .5, .5), .2); _s(laut, K.position + Vector2(0., 46.), La[0], 36, SCHWARZ, HORIZONTAL_ALIGNMENT_CENTER, K.size.x); _s(wort, K.position + Vector2(K.size.x + 34., 43.), La[2], 25, HELL)
	sp.anzeige.tasten(self, [["D-pad" if sp.stick else "A  D", "weapon"], [sp.anzeige.pad("Y") if sp.stick else "Tab", "stance"], [sp.anzeige.pad("A") if sp.stick else "E", "choose"], [sp.anzeige.pad("B") if sp.stick else "Esc", "close"]], Vector2(size.x * .5, size.y - 46.), a)
