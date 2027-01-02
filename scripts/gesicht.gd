class_name Gesicht extends Control
# Das eigene Gesicht: unter der Maske ist nur Papier. Fuer jedes erreichte Ende malt man einen Strich, gewaehlt aus drei Entwuerfen.
# ZUEGE: je Strich die Entwuerfe [Name, Satz, Pinselzuege]. Zug = [Punkte, groesste Breite], x nach aussen gerechnet, das zweite Auge wird gespiegelt
const SCHWARZ := Color(.03, .03, .03); const HELL := Color(.96, .955, .945); const ROT := Color(.8, .02, .04)
const STILL := [[[Vector2(-.17, -.01), Vector2(-.08, -.045), Vector2(.05, -.05), Vector2(.19, .0)], .034], [[Vector2(-.1, .03), Vector2(.0, .055), Vector2(.11, .035)], .012], [[Vector2(.005, -.03), Vector2(.015, .025)], .06]]
const SCHARF := [[[Vector2(-.19, .065), Vector2(-.06, .0), Vector2(.08, -.06), Vector2(.25, -.135)], .042], [[Vector2(-.1, .07), Vector2(.03, .055), Vector2(.14, -.01)], .014], [[Vector2(.02, -.01), Vector2(.03, .035)], .05]]
const WEIT := [[[Vector2(-.15, .04), Vector2(-.09, -.07), Vector2(.03, -.115), Vector2(.14, -.07), Vector2(.18, .03)], .03], [[Vector2(-.11, .09), Vector2(.01, .125), Vector2(.13, .085)], .013], [[Vector2(.015, -.045), Vector2(.02, .05)], .1]]
const LACHT := [[[Vector2(-.17, .05), Vector2(-.08, -.035), Vector2(.02, -.06), Vector2(.12, -.03), Vector2(.2, .055)], .038], [[Vector2(.2, .05), Vector2(.25, .01)], .014]]
# Brauen, Nase, Mund und das rote Zeichen auf der Wange
const B_RUHIG := [[[Vector2(-.17, .02), Vector2(-.03, -.03), Vector2(.19, .0)], .05]]
const B_HART := [[[Vector2(-.17, .07), Vector2(.0, -.01), Vector2(.2, -.08)], .066], [[Vector2(-.13, .09), Vector2(.02, .03)], .016]]
const B_HOCH := [[[Vector2(-.16, .05), Vector2(-.05, -.06), Vector2(.07, -.07), Vector2(.2, .03)], .04]]
const B_KURZ := [[[Vector2(-.08, .0), Vector2(.02, -.025), Vector2(.1, .005)], .085]]
const B_NARBE := [[[Vector2(-.17, .03), Vector2(-.08, -.01), Vector2(.02, -.03)], .056], [[Vector2(.09, -.03), Vector2(.21, .02)], .05], [[Vector2(.03, -.1), Vector2(.08, .09)], .012]]
const N_STRICH := [[[Vector2(.02, -.13), Vector2(-.02, .02), Vector2(-.05, .09), Vector2(.03, .1)], .022]]
const N_PUNKTE := [[[Vector2(-.05, .07), Vector2(-.035, .095)], .03], [[Vector2(.05, .07), Vector2(.035, .095)], .03]]
const N_KRUMM := [[[Vector2(.0, -.16), Vector2(.05, -.04), Vector2(-.02, .02), Vector2(.07, .1), Vector2(-.03, .12)], .026]]
const M_STILL := [[[Vector2(-.14, .005), Vector2(.0, -.012), Vector2(.14, .005)], .03], [[Vector2(-.04, .065), Vector2(.05, .065)], .013]]
const M_LACHT := [[[Vector2(-.17, -.03), Vector2(-.06, .035), Vector2(.07, .04), Vector2(.2, -.05)], .034], [[Vector2(.19, -.07), Vector2(.22, -.02)], .016]]
const M_OFFEN := [[[Vector2(-.1, -.01), Vector2(.0, -.04), Vector2(.1, -.01), Vector2(.06, .07), Vector2(-.05, .075), Vector2(-.1, .0)], .026], [[Vector2(-.05, .02), Vector2(.05, .02)], .03]]
const Z_TROPFEN := [[[Vector2(.0, -.12), Vector2(.01, .0), Vector2(.0, .1)], .07]]
const Z_DREI := [[[Vector2(-.09, -.07), Vector2(.07, -.1)], .026], [[Vector2(-.08, .0), Vector2(.09, -.03)], .026], [[Vector2(-.06, .07), Vector2(.09, .045)], .026]]
const Z_KREIS := [[[Vector2(.07, -.05), Vector2(-.02, -.09), Vector2(-.08, .0), Vector2(-.01, .08), Vector2(.08, .03)], .03]]
const ZUEGE := [[["Calm", "It has seen this before.", STILL], ["Sharp", "It looks for the opening.", SCHARF], ["Wide", "It does not want to miss anything.", WEIT]], [["Calm", "It can wait.", STILL], ["Sharp", "It is already moving.", SCHARF], ["Smiling", "It knows something the other one does not.", LACHT]],
	[["Level", "Nothing surprises it for long.", B_RUHIG], ["Drawn", "It has made up its mind.", B_HART], ["Raised", "Really?", B_HOCH]], [["Short", "He would have said: enough.", B_KURZ], ["Split", "From before you can remember.", B_NARBE], ["Drawn", "Twice as sure.", B_HART]],
	[["One Line", "You can smell the rain now.", N_STRICH], ["Two Dots", "The least a nose can be.", N_PUNKTE], ["Broken", "Somebody won that one.", N_KRUMM]], [["Closed", "It will speak when it has to.", M_STILL], ["Crooked", "It has thought of something.", M_LACHT], ["Open", "It was about to say a name.", M_OFFEN]],
	[["A Tear", "His, or yours.", Z_TROPFEN], ["Three Marks", "One for each road.", Z_DREI], ["A Circle", "Not quite closed.", Z_KREIS]]]
const ORT := [Vector2(-.33, -.02), Vector2(.33, -.02), Vector2(-.34, -.2), Vector2(.34, -.2), Vector2(.0, .22), Vector2(.0, .54), Vector2(.43, .24)]; const FEHLT := ["The First Eye", "The Second Eye", "The First Brow", "The Second Brow", "The Nose", "The Mouth", "The Mark"]; const LINKS := [0, 2]      # was links sitzt, wird gespiegelt
static func farbe(welcher: int) -> Color: return ROT if welcher == 6 else SCHWARZ
var sp: Spiel; var offen := false; var nr := 0; var wahl := 1; var t := 0.; var maltT := -1.; var danach := Callable(); var nur_sehen := false; var laut := Bilder.schrift("laut"); var wort := Bilder.schrift("wort"); var _halt := false; var maus := Vector2.ZERO
func _ready() -> void: set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_IGNORE; visible = false; z_index = 4
func auf(danach_ := Callable(), sehen := false) -> void: nur_sehen = sehen; nr = Stimmen.striche.size(); wahl = 1; t = 0.; maltT = -1.; danach = danach_; offen = true; visible = true; maus = get_local_mouse_position(); sp.klang.spiel("zieh", Vector3.ZERO, -8.)
func zu() -> void: offen = false; visible = false; var d := danach; danach = Callable(); if d.is_valid(): d.call()
func leere() -> void: danach = Callable(); offen = false; visible = false
func nimm(i: int) -> void:
	if maltT >= 0. or t < .4 or nur_sehen: return
	wahl = i; maltT = 0.; sp.klang.spiel("wirbel", Vector3.ZERO, -8., .7); Stimmen.male(i)
func _feld(i: int) -> Rect2: return Rect2(size.x * .56, size.y * .24 + i * 190., size.x * .36, 164.)
func ereignis(e: InputEvent) -> void:
	if t < .35: return
	if nur_sehen:
		if Tasten.ja(e): zu(); return
		for a: String in ["iai", "pause"]: if e.is_action_pressed(a): zu(); return
		return
	if maltT >= 0.: return
	if e is InputEventMouseButton:
		if (e as InputEventMouseButton).pressed and (e as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT: for i in 3: if _feld(i).has_point((e as InputEventMouseButton).position): nimm(i)
		return
	if e is InputEventJoypadMotion:
		if (e as InputEventJoypadMotion).axis != JOY_AXIS_LEFT_Y: return
		var y := (e as InputEventJoypadMotion).axis_value; if absf(y) < .35: _halt = false
		elif absf(y) > .55 and not _halt: _halt = true; _rueck(1 if y > 0. else -1)
		return
	if e is InputEventJoypadButton and e.is_pressed() and (e as InputEventJoypadButton).button_index in [JOY_BUTTON_DPAD_UP, JOY_BUTTON_DPAD_DOWN]: _rueck(1 if (e as InputEventJoypadButton).button_index == JOY_BUTTON_DPAD_DOWN else -1); return
	if e is InputEventKey and (e as InputEventKey).pressed and not e.is_echo():
		var k := (e as InputEventKey).physical_keycode; if k >= KEY_1 and k <= KEY_3: nimm(k - KEY_1); return
		if k == KEY_ENTER: nimm(wahl); return
	if e.is_action_pressed("vor"): _rueck(-1)
	elif e.is_action_pressed("zurueck"): _rueck(1)
	elif Tasten.ja(e): nimm(wahl)
func _rueck(d: int) -> void: wahl = posmod(wahl + d, 3); sp.klang.spiel("blink", Vector3.ZERO, -12.)
func _process(dt: float) -> void:
	if not offen: return
	var e := minf(dt / maxf(Engine.time_scale, .001), .05); t += e
	if maltT >= 0.:
		maltT += e; if maltT > 2.6: zu(); return
	elif not sp.stick and not nur_sehen: var p := get_local_mouse_position(); if p.distance_to(maus) > 2.: maus = p; for i in 3: if _feld(i).has_point(p) and i != wahl: wahl = i; sp.klang.spiel("blink", Vector3.ZERO, -14.)
	queue_redraw()
# Ein Pinselzug mit an- und abschwellender Breite, bis zum Anteil u gemalt
static func zug(c: CanvasItem, P: Array, breite: float, o: Vector2, g: float, spiegel: float, u: float, ton: Color) -> void:
	if u <= 0.: return
	var k := Curve2D.new()
	for i in P.size(): var d: Vector2 = ((P[mini(i + 1, P.size() - 1)] as Vector2) - (P[maxi(i - 1, 0)] as Vector2)) / 6.; k.add_point((P[i] as Vector2) * 100., -d * 100., d * 100.)
	var l := k.get_baked_length(); var n := 30; var A := PackedVector2Array(); var B := PackedVector2Array()
	for i in n + 1:
		var w := float(i) / n * minf(u, 1.); var p := k.sample_baked(w * l) / 100.; var q := k.sample_baked(minf(w * l + .5, l)) / 100. - k.sample_baked(maxf(w * l - .5, 0.)) / 100.; var s := Vector2(-q.y, q.x).normalized(); var b := breite * .5 * (pow(sin(PI * clampf(.1 + .86 * w, 0., 1.)), .7)) * (1. + .07 * sin(w * 37.))
		A.append(o + (p + s * b) * Vector2(spiegel, 1.) * g); B.append(o + (p - s * b) * Vector2(spiegel, 1.) * g)
	for i in n: for d: PackedVector2Array in [PackedVector2Array([A[i], A[i + 1], B[i + 1]]), PackedVector2Array([A[i], B[i + 1], B[i]])]: if absf((d[1] - d[0]).cross(d[2] - d[0])) > .02: c.draw_colored_polygon(d, ton)
static func strich(c: CanvasItem, welcher: int, entwurf: int, o: Vector2, g: float, u: float, ton: Color) -> void:
	var Z: Array = ZUEGE[welcher][entwurf][2]; for i in Z.size(): zug(c, Z[i][0], Z[i][1], o + (ORT[welcher] as Vector2) * g, g * 1.4, -1. if welcher in LINKS else 1., clampf(u * Z.size() - i, 0., 1.), ton)
# Kopf ohne Maske: weisses Papier, Haar, Hut, die Baender der Maske haengen herunter
static func kopf(c: CanvasItem, o: Vector2, g: float) -> void:
	var P := PackedVector2Array(); var R := PackedVector2Array(); var H := PackedVector2Array()
	for i in 49: var w := TAU * i / 48.; var s := sin(w); var x := cos(w) * .68 * (1. - .3 * pow(maxf(s, 0.), 2.1)); var p := Vector2(x, s * (.96 if s > 0. else .8)); P.append(o + p * g); R.append(o + p * g * 1.022)
	for x: Array in [[Vector2(-.6, -.5), Vector2(-.95, .2), Vector2(-.82, 1.1)], [Vector2(-.55, -.4), Vector2(-.8, .3), Vector2(-.6, .95)], [Vector2(.6, -.5), Vector2(.98, .1), Vector2(.9, 1.0)], [Vector2(.55, -.4), Vector2(.8, .3), Vector2(.64, 1.15)]]: zug(c, x, .26, o, g, 1., 1., SCHWARZ)
	c.draw_colored_polygon(R, SCHWARZ); c.draw_colored_polygon(P, Color(.985, .98, .965))
	for i in 9: var y := -.35 + i * .13; c.draw_line(o + Vector2(-.5 + .05 * sin(i * 3.), y) * g, o + Vector2(.3 + .2 * sin(i * 5.), y + .02) * g, Color(.5, .46, .4, .1), 2.)      # Papierfasern
	for x: Array in [[Vector2(-.4, -.75), Vector2(-.3, -.5), Vector2(-.44, -.25)], [Vector2(-.2, -.8), Vector2(-.08, -.5), Vector2(-.2, -.22)], [Vector2(.15, -.8), Vector2(.12, -.5), Vector2(.26, -.2)], [Vector2(.4, -.75), Vector2(.42, -.5), Vector2(.56, -.3)]]: zug(c, x, .15, o, g, 1., 1., SCHWARZ)
	H = PackedVector2Array([o + Vector2(-1.35, -.34) * g, o + Vector2(-.5, -1.02) * g, o + Vector2(.02, -1.52) * g, o + Vector2(.5, -1.) * g, o + Vector2(1.35, -.42) * g, o + Vector2(.62, -.6) * g, o + Vector2(.28, -.54) * g, o + Vector2(.2, -.68) * g, o + Vector2(-.1, -.6) * g, o + Vector2(-.7, -.52) * g]); c.draw_colored_polygon(H, HELL); H.append(H[0]); c.draw_polyline(H, SCHWARZ, g * .022, true)
	for i in 11: var w := -1.2 + i * .24; c.draw_line(o + Vector2(w * .12 + .01, -1.4) * g, o + Vector2(w * .8, -.66 - .1 * absf(cos(w * 2.))) * g, Color(SCHWARZ, .35), g * .008, true)
	zug(c, [Vector2(-.66, -.3), Vector2(-.74, .4), Vector2(-.5, 1.3)], .035, o, g, 1., 1., ROT); zug(c, [Vector2(.66, -.3), Vector2(.72, .5), Vector2(.56, 1.45)], .035, o, g, 1., 1., ROT)
func _draw() -> void:
	if not offen: return
	var a := 1. - pow(1. - clampf(t / .25, 0., 1.), 3.); draw_rect(Rect2(Vector2.ZERO, size), Color(SCHWARZ, .86 * a)); var g := size.y * .31; var o := Vector2(size.x * (.3 if not nur_sehen else .5) - (1. - a) * 700., size.y * .56)
	draw_texture_rect_region(Bilder.hol("spritzer"), Rect2(o - Vector2(g, g) * 1.9, Vector2(g, g) * 3.8), Rect2(512, 0, 512, 512), Color(.5, .01, .03, .0)); kopf(self, o, g)
	for i in Stimmen.striche.size(): if i < nr: strich(self, i, Stimmen.striche[i], o, g, 1., farbe(i))
	if nur_sehen:
		var s := "NOBODY YET" if nr == 0 else ("A FACE. YOURS." if nr >= 7 else "%d OF 7 STROKES" % nr); Bilder.kasten(self, Rect2(size.x * .5 - 260., 60., 520., 74.), HELL, 0.); draw_string(laut, Vector2(size.x * .5 - 260., 115.), Deutsch.t(s), HORIZONTAL_ALIGNMENT_CENTER, 520., 46, SCHWARZ); sp.anzeige.tasten(self, [[sp.anzeige.pad("X") if sp.stick else "Left mouse", "put the mask back on"]], Vector2(size.x * .5, size.y - 46.), a); return
	strich(self, nr, wahl, o, g, clampf(maltT / 1.3, 0., 1.) if maltT >= 0. else 1., farbe(nr) if maltT >= 0. else Color(farbe(nr), .22 + .08 * sin(t * 4.)))
	if maltT > 1.3: var f := clampf((maltT - 1.3) / .5, 0., 1.); draw_arc(o + (ORT[nr] as Vector2) * g, g * (.2 + .5 * f), 0., TAU, 48, Color(ROT, 1. - f), 10. * (1. - f) + 1., true)
	var x0 := size.x * .56 + (1. - a) * 900.; draw_string(laut, Vector2(x0, size.y * .15), Deutsch.t((FEHLT[nr] as String).to_upper()), HORIZONTAL_ALIGNMENT_LEFT, -1, 62, HELL); draw_string(wort, Vector2(x0, size.y * .15 + 44.), Deutsch.t("One stroke. It stays."), HORIZONTAL_ALIGNMENT_LEFT, -1, 28, Color(HELL, .75))
	for i in 3:
		var r := _feld(i); r.position.x += (1. - a) * 900.; var an := i == wahl; if maltT >= 0. and not an: continue
		Bilder.kasten(self, r, HELL if an else Color(.2, .2, .2), 5. if an else 0., ROT, .2); var ton := SCHWARZ if an else HELL; var E: Array = ZUEGE[nr][i]; for z: Array in E[2]: zug(self, z[0], z[1], r.position + Vector2(128., 86.), 320., -1. if nr in LINKS else 1., 1., ton if nr != 6 else ROT)
		draw_string(laut, r.position + Vector2(250., 74.), Deutsch.t((E[0] as String).to_upper()), HORIZONTAL_ALIGNMENT_LEFT, -1, 42, ton); draw_multiline_string(wort, r.position + Vector2(246., 110.), Deutsch.t(E[1]), HORIZONTAL_ALIGNMENT_LEFT, r.size.x - 290., 26, 2, ton)
	if maltT < 0.: sp.anzeige.tasten(self, [[("Stick" if sp.stick else "W  S"), "choose"], sp.anzeige._t("hieb", "paint")], Vector2(x0 + size.x * .18, size.y - 46.), a)
