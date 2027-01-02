class_name Knopf
# Controllerknoepfe als gezeichnete Symbole. kennt(s) sagt, ob es fuer den Namen eins gibt, in Saetzen steht der Name in geschweiften Klammern: "{Cross}  take"
const DUNKEL := Color(.1, .1, .115); const HELL := Color(.96, .955, .945)
const TON := {"A": Color(.5, .86, .38), "B": Color(1., .4, .35), "X": Color(.42, .7, 1.), "Y": Color(1., .82, .28), "Cross": Color(.56, .73, 1.), "Circle": Color(1., .45, .42), "Square": Color(1., .64, .86), "Triangle": Color(.42, .9, .72)}
# Steuerkreuz links oder rechts gedrueckt: -1, 1, sonst 0
static func seitlich(e: InputEvent) -> int:
	if not e is InputEventJoypadButton or not e.is_pressed(): return 0
	return {JOY_BUTTON_DPAD_LEFT: -1, JOY_BUTTON_DPAD_RIGHT: 1}.get((e as InputEventJoypadButton).button_index, 0)
const SCHULTER := ["L1", "R1", "LB", "RB", "L2", "R2", "LT", "RT", "L3", "R3", "LS", "RS"]; const KREUZ := ["D-pad", "D-pad up", "D-pad down", "D-pad left", "D-pad right", "D-pad side"]; const SONST := ["Stick", "Right stick", "Start", "View", "Options", "Create"]
static func kennt(s: String) -> bool: return TON.has(s) or s in SCHULTER or s in KREUZ or s in SONST
static func breite(s: String, g: float) -> float: return g * (2.7 if s in SCHULTER else 2.)
# o = Mitte, g = halbe Hoehe
static func male(c: CanvasItem, s: String, o: Vector2, g: float, a := 1.) -> void:
	var d := Color(DUNKEL, a); var h := Color(HELL, a); var st := maxf(2., g * .17)
	if TON.has(s):
		_scheibe(c, o, g, d, h); var t := Color(TON[s], a); var r := g * .5
		match s:
			"Cross": for k: float in [-1., 1.]: c.draw_line(o + Vector2(-r, -r * k) * .88, o + Vector2(r, r * k) * .88, t, st, true)
			"Circle": c.draw_arc(o, r * 1.02, 0., TAU, 32, t, st, true)
			"Square": _zug(c, [o + Vector2(-r, -r) * .88, o + Vector2(r, -r) * .88, o + Vector2(r, r) * .88, o + Vector2(-r, r) * .88], t, st)
			"Triangle": _zug(c, [o + Vector2(0, -r * 1.14), o + Vector2(r * 1.04, r * .68), o + Vector2(-r * 1.04, r * .68)], t, st)
			_: _wort(c, s, o, g * 1.42, t)
	elif s in SCHULTER:
		# Schultertaste flach und breit, der Abzug (2, T) oben rund
		var b := g * 1.35; var hoch := s.ends_with("2") or s.ends_with("T")
		var form := func(x: float) -> PackedVector2Array:
			var P := PackedVector2Array(); var ru := (g * .95 if hoch else g * .55) + x; var ru2 := g * .22 + x
			for e: Array in [[Vector2(-b - x + ru, -g - x + ru), ru, PI], [Vector2(b + x - ru, -g - x + ru), ru, PI * 1.5], [Vector2(b + x - ru2, g * .92 + x - ru2), ru2, 0.], [Vector2(-b - x + ru2, g * .92 + x - ru2), ru2, PI * .5]]:
				for k in 7: P.append(o + (e[0] as Vector2) + Vector2.from_angle(float(e[2]) + k * PI / 12.) * float(e[1]))
			return P
		c.draw_colored_polygon(form.call(0.), h); c.draw_colored_polygon(form.call(-g * .13), d); _wort(c, s, o + Vector2(0, g * .03), g * 1.08, h)
	elif s in KREUZ:
		var w := g * .4; var kreuz := func(x: float) -> void: var f := h if x > 0. else d; var y := maxf(x, 0.); c.draw_rect(Rect2(o - Vector2(w + y, g - 2. + y), Vector2(w + y, g - 2. + y) * 2.), f); c.draw_rect(Rect2(o - Vector2(g - 2. + y, w + y), Vector2(g - 2. + y, w + y) * 2.), f)
		kreuz.call(2.); kreuz.call(0.)
		for k: Vector2 in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]:
			var an := s == "D-pad" or (s == "D-pad up" and k == Vector2.UP) or (s == "D-pad down" and k == Vector2.DOWN) or (s == "D-pad left" and k == Vector2.LEFT) or (s == "D-pad right" and k == Vector2.RIGHT) or (s == "D-pad side" and k.y == 0.); var q := k.orthogonal()
			c.draw_colored_polygon(PackedVector2Array([o + k * g * .84, o + k * g * .42 + q * g * .32, o + k * g * .42 - q * g * .32]), h if an else Color(HELL, .16 * a))
	elif s in ["Stick", "Right stick"]:
		_scheibe(c, o, g, d, h); c.draw_circle(o, g * .44, h); if s != "Stick": _wort(c, "R", o, g * .95, d)
		for k: Vector2 in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]: var q := k.orthogonal(); c.draw_colored_polygon(PackedVector2Array([o + k * g * .82, o + k * g * .58 + q * g * .17, o + k * g * .58 - q * g * .17]), h)
	else:
		_scheibe(c, o, g, d, h); var r := g * .44; st = maxf(2., g * .14)
		if s in ["Start", "Options"]:
			for k in 3: var y := (k - 1) * g * .31; c.draw_line(o + Vector2(-r, y), o + Vector2(r, y), h, st)
		elif s == "View": c.draw_rect(Rect2(o + Vector2(-g * .5, -g * .42), Vector2(g * .78, g * .52)), h, false, st); c.draw_rect(Rect2(o + Vector2(-g * .14, -g * .1), Vector2(g * .78, g * .52)), d); c.draw_rect(Rect2(o + Vector2(-g * .14, -g * .1), Vector2(g * .78, g * .52)), h, false, st)
		else:
			for k in 3: var v := Vector2.from_angle(-PI * .5 + (k - 1) * .62); var u := o + Vector2(0, g * .46); c.draw_line(u + v * g * .38, u + v * g * .98, h, st)
static func _scheibe(c: CanvasItem, o: Vector2, g: float, d: Color, h: Color) -> void: c.draw_circle(o, g, h, true, -1., true); c.draw_circle(o, g * .87, d, true, -1., true)
static func _zug(c: CanvasItem, P: Array, t: Color, st: float) -> void:
	var z := PackedVector2Array(P); z.append(P[0]); z.append((P[0] as Vector2).lerp(P[1], .3)); c.draw_polyline(z, t, st, true)
static func _wort(c: CanvasItem, s: String, o: Vector2, g: float, t: Color) -> void:
	var f := Bilder.schrift("laut"); var n := int(g); c.draw_string(f, o + Vector2(-f.get_string_size(Deutsch.t(s), HORIZONTAL_ALIGNMENT_LEFT, -1, n).x * .5, g * .36), Deutsch.t(s), HORIZONTAL_ALIGNMENT_LEFT, -1, n, t)

# ---- Saetze mit Symbolen darin
static func _teile(s: String) -> Array:
	var r := []; for x in s.split("{"):
		if r.is_empty() and not s.begins_with("{"): r.append([false, x]); continue
		if x.contains("}"): r.append([true, x.get_slice("}", 0)]); r.append([false, x.get_slice("}", 1)])
	return r
static func satzbreite(f: Font, s: String, g: int) -> float:
	s = Deutsch.t(s); var b := 0.; for x: Array in _teile(s): b += breite(x[1], g * .78) if x[0] and kennt(x[1]) else f.get_string_size(Deutsch.t(x[1]), HORIZONTAL_ALIGNMENT_LEFT, -1, g).x
	return b
static func satz(c: CanvasItem, f: Font, o: Vector2, s: String, g: int, t: Color) -> void:
	s = Deutsch.t(s); for x: Array in _teile(s):
		if x[0] and kennt(x[1]): var b := breite(x[1], g * .78); male(c, x[1], o + Vector2(b * .5, -g * .35), g * .78, t.a); o.x += b
		else: c.draw_string(f, o, Deutsch.t(x[1]), HORIZONTAL_ALIGNMENT_LEFT, -1, g, t); o.x += f.get_string_size(Deutsch.t(x[1]), HORIZONTAL_ALIGNMENT_LEFT, -1, g).x
