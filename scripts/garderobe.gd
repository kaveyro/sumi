class_name Garderobe extends Control
# Die Kleidertruhe als Seite: links dreht sich der Ninja in dem, was gerade gewaehlt ist, rechts fuenf Reihen. Was dir gehoert, ziehst du beim Blaettern gleich an, den Rest zeigt nur die Vorschau
const SCHWARZ := Color(.03, .03, .03); const HELL := Color(.96, .955, .945); const ROT := Color(.8, .02, .04); const GELB := Color(.95, .72, .2); const JADE := Color(.05, .62, .45)
var sp: Spiel; var offen := false; var t := 0.; var wt := 9.; var reihe := 0; var schau := {}; var dreh := 0.; var _halt := false; var laut := Bilder.schrift("laut"); var wort := Bilder.schrift("wort")
var raum: SubViewport; var puppe: Koerper; var schal: Schal; var haar: Schal; var vorn := Control.new(); var geist := Gefolge.new()
var selbst := false; var schwung := 0.; var nah := 0.; var neig := 0.; var zieht := false; var stab := Vector2.ZERO; var satz := 0; var ab := {}; var kam: Camera3D      # selbst: die Vorschau gehoert deiner Hand und dreht sich nicht mehr von allein
const FENSTER := 10
func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_IGNORE; visible = false; z_index = 6; process_mode = PROCESS_MODE_ALWAYS
	vorn.material = Bilder.stoff("waffenbild"); vorn.set_anchors_and_offsets_preset(PRESET_FULL_RECT); vorn.mouse_filter = MOUSE_FILTER_IGNORE; add_child(vorn); vorn.draw.connect(_figur)
func _baue() -> void:
	if raum != null: return
	raum = SubViewport.new(); raum.own_world_3d = true; raum.transparent_bg = true; raum.size = Vector2i(1100, 1100); raum.msaa_3d = Viewport.MSAA_4X; raum.render_target_update_mode = SubViewport.UPDATE_DISABLED; add_child(raum)
	var k := Camera3D.new(); kam = k; k.projection = Camera3D.PROJECTION_ORTHOGONAL; k.size = 2.5; k.cull_mask = 0x7ffff; k.position = Vector3(0, 1.75, 4); raum.add_child(k); k.look_at(Vector3(0, .98, 0)); var l := DirectionalLight3D.new(); l.rotation = Vector3(-.75, .6, 0); raum.add_child(l)
	puppe = Koerper.new(); raum.add_child(puppe); puppe.bau("leib_ninja", "hut_kasa"); schal = Schal.new(); haar = Schal.new(); haar.haar = true; haar.laenge = [.92, .74]; raum.add_child(haar); raum.add_child(schal); raum.add_child(geist); puppe.setze("glut", Vector3(.05, 1., .62))
func auf() -> void:
	_baue(); offen = true; visible = true; t = 0.; wt = 9.; reihe = 0; dreh = -.5; selbst = false; schwung = 0.; nah = 0.; neig = 0.; zieht = false; stab = Vector2.ZERO; schau = Tracht.jetzt(); var n: String = Werk.WAFFEN[Werk.waffe]["netz"]; puppe.schwert.mesh = Modell.netz(n, Modell.lade(n)); Tracht.kleide(puppe, schal, haar, schau); schal.fuss = Vector3.INF; haar.fuss = Vector3.INF; raum.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	get_tree().paused = true; sp.klang.spiel("zieh", Vector3.ZERO, -9.)
func zu() -> void:
	if not offen: return
	offen = false; visible = false; get_tree().paused = false; raum.render_target_update_mode = SubViewport.UPDATE_DISABLED; sp.klang.spiel("blink", Vector3.ZERO, -14.); sp.ninja.farbe(); sp.lauf.neue_orte()
func im_satz() -> bool: return reihe == Tracht.TEILE.size()      # unterste Reihe: drei gemerkte Aufzuege und der Zufall
func teil() -> String: return Tracht.TEILE[mini(reihe, Tracht.TEILE.size() - 1)]
func stueck() -> String: return schau[teil()]
func dreh_mit(x: float, y := 0.) -> void: selbst = true; dreh += x; neig = clampf(neig + y, -.25, .6)
func zoome(d: float) -> void: nah = clampf(nah + d, 0., 1.)
func _reihe(d: int) -> void: reihe = posmod(reihe + d, Tracht.TEILE.size() + 1); sp.klang.spiel("blink", Vector3.ZERO, -14., .9)
func _blaettere(d: int) -> void:
	if im_satz(): satz = posmod(satz + d, 4); sp.klang.spiel("blink", Vector3.ZERO, -12., 1.15); return
	var L := Tracht.liste(teil()); _waehle(reihe, L[posmod(L.find(stueck()) + d, L.size())])
func _waehle(r: int, k: String) -> void:
	reihe = r; if stueck() == k: return
	schau[teil()] = k; wt = 0.; Tracht.zieh(teil(), k); Tracht.kleide(puppe, schal, haar, schau); sp.klang.spiel("blink", Vector3.ZERO, -12., 1.15)
func _zieh_an(w: Dictionary) -> void: Tracht.trage(w); schau = Tracht.jetzt(); wt = 0.; Tracht.kleide(puppe, schal, haar, schau); sp.klang.spiel("zieh", Vector3.ZERO)
func merke() -> void:
	if not im_satz() or satz > 2: return
	Tracht.merke(satz); schau = Tracht.jetzt(); Tracht.kleide(puppe, schal, haar, schau); sp.klang.spiel("ting", Vector3.ZERO, -6.)
func nimm() -> void:
	if im_satz():
		if satz == 3: _zieh_an(Tracht.irgendwas())
		elif (Tracht.saetze[satz] as Dictionary).is_empty(): merke()
		else: _zieh_an(Tracht.saetze[satz])
		return
	var g := teil(); var k := stueck()
	if Tracht.frei(g, k): zu(); return
	if not Tracht.kaufe(g, k): sp.klang.spiel("leer", Vector3.ZERO, -4.); return
	Tracht.zieh(g, k); wt = 0.; sp.klang.spiel("muenze", Vector3.ZERO, -4.); sp.klang.spiel("zieh", Vector3.ZERO)
# Was unter dem Knopf passiert: [Wort, geht es, Grund]
func lage() -> Array:
	if im_satz(): return ["SURPRISE ME", true, "Something from everything you own."] if satz == 3 else ["KEEP THIS", true, "An empty hook. What you wear now goes on it."] if (Tracht.saetze[satz] as Dictionary).is_empty() else ["WEAR IT", true, "Press %s to hang up what you wear now instead." % (sp.anzeige.pad("Y") if sp.stick else "F")]
	var g := teil(); var k := stueck(); var w := Tracht.tat(g, k)
	if Tracht.frei(g, k): return ["DONE", true, "Yours. You are already wearing it."]
	if w != "": return ["LOCKED", false, "%s: %s" % [Werk.TATEN[w][0], Werk.TATEN[w][1]]]
	var p := Tracht.preis(g, k); return ["UNLOCK  %d" % p, Werk.pigment >= p, "You have %d pigment." % Werk.pigment if Werk.pigment >= p else "You have %d pigment, %d short. Every run brings some." % [Werk.pigment, p - Werk.pigment]]
func ereignis(e: InputEvent) -> void:
	if t < .15: return
	if e.is_action_pressed("pause"): zu(); return
	if e is InputEventJoypadButton and e.is_pressed():
		match (e as InputEventJoypadButton).button_index:
			JOY_BUTTON_B: zu()
			JOY_BUTTON_A, JOY_BUTTON_X: nimm()
			JOY_BUTTON_Y: merke()
			JOY_BUTTON_DPAD_LEFT, JOY_BUTTON_LEFT_SHOULDER: _blaettere(-1)
			JOY_BUTTON_DPAD_RIGHT, JOY_BUTTON_RIGHT_SHOULDER: _blaettere(1)
			JOY_BUTTON_DPAD_UP: _reihe(-1)
			JOY_BUTTON_DPAD_DOWN: _reihe(1)
		return
	if e is InputEventJoypadMotion:
		var m := e as InputEventJoypadMotion; if m.axis == JOY_AXIS_RIGHT_X: stab.x = m.axis_value
		if m.axis == JOY_AXIS_RIGHT_Y: stab.y = m.axis_value
		if m.axis not in [JOY_AXIS_LEFT_Y, JOY_AXIS_LEFT_X]: return
		if absf(m.axis_value) < .35: _halt = false
		elif absf(m.axis_value) > .6 and not _halt:
			_halt = true; if m.axis == JOY_AXIS_LEFT_X: _blaettere(1 if m.axis_value > 0. else -1)
			else: _reihe(1 if m.axis_value > 0. else -1)
		return
	if e is InputEventMouseMotion:
		if zieht: var r := (e as InputEventMouseMotion).relative; dreh_mit(r.x * .0095, r.y * .0035); schwung = lerpf(schwung, r.x * .0095 * 60., .5)
		return
	if e is InputEventMouseButton:
		if not e.is_pressed():
			if (e as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT: zieht = false
			return
		var b := (e as InputEventMouseButton).button_index; var p := (e as InputEventMouseButton).position
		if b in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN] and _blatt().has_point(p): zoome(.15 if b == MOUSE_BUTTON_WHEEL_UP else -.15)
		elif b in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]: _blaettere(-1 if b == MOUSE_BUTTON_WHEEL_UP else 1)
		elif b == MOUSE_BUTTON_LEFT:
			if _knopf().has_point(p): nimm(); return
			if _blatt().has_point(p): zieht = true; schwung = 0.; selbst = true; return
			for i in 4: if _haken(i).has_point(p): reihe = Tracht.TEILE.size(); satz = i; nimm(); return
			for r in Tracht.TEILE.size():
				var L := Tracht.liste(Tracht.TEILE[r]); for i in L.size(): if _feld(r, i).has_point(p): _waehle(r, L[i]); return
				if _zeile(r).has_point(p): if r != reihe: _reihe(r - reihe)
		return
	if e is InputEventKey and (e as InputEventKey).pressed:
		match (e as InputEventKey).physical_keycode:
			KEY_ENTER, KEY_SPACE, KEY_E: if not e.is_echo(): nimm()
			KEY_F: if not e.is_echo(): merke()
			KEY_UP, KEY_W: _reihe(-1)
			KEY_DOWN, KEY_S: _reihe(1)
			KEY_LEFT, KEY_A: _blaettere(-1)
			KEY_RIGHT, KEY_D: _blaettere(1)
static func spalten(n: int) -> int: return ceili(n * .5)
func _rechts() -> float: return size.x * .46
func _zeile(r: int) -> Rect2: return Rect2(_rechts(), 278. + r * 84., size.x - _rechts() - 90., 76.)
func _feld(r: int, i: int) -> Rect2:      # hoechstens zehn auf einmal, der Rest liegt daneben
	var z := _zeile(r); var n := Tracht.liste(Tracht.TEILE[r]).size(); var k := i - _ab(r)
	if Tracht.TEILE[r] == "farbe": var sp_ := spalten(n); return Rect2(z.end.x - 40. - (sp_ - i % sp_) * 46., z.position.y + 6. + 34. * floorf(float(i) / sp_), 40., 29.)      # die Farben liegen in zwei Reihen, alle auf einmal sichtbar
	return Rect2(z.end.x - 40. - (mini(n, FENSTER) - k) * 46., z.position.y + 18., 40., 40.) if k >= 0 and k < FENSTER else Rect2(-999., -999., 0., 0.)
func _ab(r: int) -> int:
	var L := Tracht.liste(Tracht.TEILE[r]); if L.size() <= FENSTER or Tracht.TEILE[r] == "farbe": return 0
	var w := L.find(schau[Tracht.TEILE[r]]); var a: int = clampi(ab.get(r, 0), w - FENSTER + 1, w); ab[r] = clampi(a, 0, L.size() - FENSTER); return ab[r]
func _haken(i: int) -> Rect2: var z := _zeile(Tracht.TEILE.size()); return Rect2(z.end.x - 24. - (4 - i) * 150., z.position.y + 13., 138., 50.)
func _knopf() -> Rect2: return Rect2(_rechts(), size.y - 196., 360., 66.)
func _process(dt: float) -> void:
	if not offen: return
	var e := minf(dt / maxf(Engine.time_scale, .001), .05); t += e; wt += e; if absf(stab.x) > .2: dreh_mit(stab.x * e * 3.2); schwung = 0.
	if absf(stab.y) > .3: zoome(-stab.y * e * 1.4)
	var ta := float(Input.is_physical_key_pressed(KEY_R)) - float(Input.is_physical_key_pressed(KEY_Q)); if ta != 0.: dreh_mit(ta * e * 2.8); schwung = 0.
	if not selbst: dreh += e * .55
	elif not zieht: dreh += schwung * e; schwung *= exp(-e * 2.6)
	else: schwung *= exp(-e * 9.)
	var nz := smoothstep(0., 1., nah); kam.size = lerpf(2.5, 1.05, nz); var zi := Vector3(0, lerpf(.98, 1.5, nz), 0); kam.position = zi + Vector3(0, sin(.19 + neig), cos(.19 + neig)) * 4.; kam.look_at(zi); queue_redraw(); vorn.queue_redraw()
	var q: PackedFloat32Array = (Posen.ninja["ruhe"] as PackedFloat32Array).duplicate(); q[Posen.KN] += .03 * sin(t * 1.6); q[Posen.KW] += .1 * sin(t * .7); puppe.rotation.y = PI + dreh; puppe.stelle(q); geist.zeige(schau["geist"], schau["farbe"]); geist.folge(Vector3.ZERO, puppe.rotation.y, Vector3.ZERO, e, (puppe.skel.global_transform * puppe.D[Koerper.KOPF]).origin)
	var hk := puppe.skel.global_transform * puppe.D[Koerper.KOPF]; schal.folge(hk * Transform3D(Basis(), Vector3(0, -.01, 0)), .0, e); haar.folge(hk * Transform3D(Basis(), Vector3(0, .1, 0)), 0., e)
func _s(f: Font, o: Vector2, s: String, g: int, c: Color, lage_ := HORIZONTAL_ALIGNMENT_LEFT, b := -1.) -> void: draw_string(f, o, Deutsch.t(s), lage_, b, g, c)
func _zug() -> float: return 1. - pow(1. - clampf(t / .22, 0., 1.), 3.)
func _blatt() -> Rect2: return Rect2(70. - (1. - _zug()) * 900., 120., size.x * .46 - 142., size.y - 250.)
func _figur() -> void:
	if not offen: return
	var P := _blatt(); var g := minf(P.size.x * 1.12, P.size.y); vorn.draw_texture_rect(raum.get_texture(), Rect2(P.get_center() - Vector2(g, g) * .5, Vector2(g, g)), false)
func _draw() -> void:
	if not offen: return
	var a := _zug(); draw_rect(Rect2(Vector2.ZERO, size), Color(SCHWARZ, .95)); var P := _blatt(); Bilder.kasten(self, P, HELL, 6., ROT, .03); var m := P.get_center() + Vector2(0., -20.)
	var f: Vector3 = Werk.SCHALE[schau["farbe"]][1]; draw_circle(m, P.size.x * .36, Color(Color(f.x, f.y, f.z).lerp(HELL, .68)))
	var x := _rechts() + (1. - a) * 900.; var br := size.x - _rechts() - 90.; var g := teil(); var k := stueck(); _s(laut, Vector2(x, 172.), Tracht.name_(g, k).to_upper(), 72, HELL)
	_s(wort, Vector2(x, 222.), Tracht.STUECKE[g][k][3] if g != "farbe" else "The dye for your scarf, your sash and the edge of your blade.", 27, Color(.86, .855, .84)); _s(wort, Vector2(x, 260.), "None of this changes a fight.", 23, Color(.62, .61, .59))
	_saetze(a)
	if not selbst: _s(wort, Vector2(P.position.x, P.end.y - 26.), "Drag to turn, scroll to look closer." if not sp.stick else "Drag to turn." if Finger.an else "Right stick: turn, and look closer.", 23, SCHWARZ, HORIZONTAL_ALIGNMENT_CENTER, P.size.x)
	for r in Tracht.TEILE.size():
		var z := _zeile(r); z.position.x += (1. - a) * 900.; var an := r == reihe; var gt: String = Tracht.TEILE[r]; var L := Tracht.liste(gt); Bilder.kasten(self, z, HELL if an else Color(.15, .15, .15), 5. if an else 2., ROT if an else Color(.4, .4, .4), .03); var v := SCHWARZ if an else Color(.86, .855, .84)
		_s(laut, z.position + Vector2(24., 28.), Tracht.WORT[gt], 22, ROT if an else Color(.62, .61, .59)); var nb := z.size.x - 100. - (spalten(L.size()) if gt == "farbe" else mini(L.size(), FENSTER)) * 46.; var gr := 32; while gr > 20 and laut.get_string_size(Deutsch.t(Tracht.name_(gt, schau[gt]).to_upper()), HORIZONTAL_ALIGNMENT_LEFT, -1, gr).x > nb: gr -= 1
		_s(laut, z.position + Vector2(24., 62.), Tracht.name_(gt, schau[gt]).to_upper(), gr, v)
		if L.size() > FENSTER and gt != "farbe":      # Pfeile: links oder rechts liegt noch mehr
			for s in [-1, 1]: if (s < 0 and _ab(r) > 0) or (s > 0 and _ab(r) + FENSTER < L.size()): var pf := Vector2(z.end.x - 52. - FENSTER * 46. if s < 0 else z.end.x - 24., z.position.y + 38.); draw_colored_polygon(PackedVector2Array([pf + Vector2(s * 9., 0), pf + Vector2(-s * 5., -11.), pf + Vector2(-s * 5., 11.)]), ROT if an else Color(.62, .61, .59))
		for i in range(_ab(r), L.size() if gt == "farbe" else mini(L.size(), _ab(r) + FENSTER)):
			var c := _feld(r, i); c.position.x += (1. - a) * 900.; var da := Tracht.frei(gt, L[i]); var hier: bool = schau[gt] == L[i]; var ton := Color(.3, .3, .3) if da else Color(.55, .55, .55)
			if gt == "farbe": var w: Vector3 = Werk.SCHALE[L[i]][1]; ton = Color(w.x, w.y, w.z); ton = ton if da else ton.lerp(Color(.5, .5, .5), .6)
			elif hier and da: ton = JADE
			Bilder.kasten(self, c, ton, 4. if hier else 0., ROT if an else HELL, .12)
			if not da: draw_line(c.position + Vector2(8., c.size.y - 7.), c.position + Vector2(32., 7.), SCHWARZ, 4.)
			if Tracht.traegt(gt) == L[i]: Bilder.raute(self, c.get_center(), 9., true, HELL, SCHWARZ)
	var La := lage(); var K := _knopf(); K.position.x += (1. - a) * 900.; Bilder.kasten(self, K, HELL if La[1] else Color(.34, .34, .34), 5., ROT if La[1] else Color(.5, .5, .5), .2); _s(laut, K.position + Vector2(0., 46.), La[0], 36, SCHWARZ, HORIZONTAL_ALIGNMENT_CENTER, K.size.x)
	var hb := br - K.size.x - 34.; var hg := 25; while hg > 19 and wort.get_string_size(Deutsch.t(La[2]), HORIZONTAL_ALIGNMENT_LEFT, -1, hg).x > hb: hg -= 1
	_s(wort, K.position + Vector2(K.size.x + 34., 43.), La[2], hg, HELL)
	sp.anzeige.tasten(self, [["D-pad" if sp.stick else "W  S", "row"], ["D-pad" if sp.stick else "A  D", "change"], [sp.anzeige.pad("A") if sp.stick else "E", "done" if La[0] == "DONE" else "unlock"], ["R stick" if sp.stick else "Q  R", "turn"], [sp.anzeige.pad("B") if sp.stick else "Esc", "close"]], Vector2(size.x * .5, size.y - 46.), a)
func _saetze(a: float) -> void:
	var r := Tracht.TEILE.size(); var z := _zeile(r); z.position.x += (1. - a) * 900.; var an := reihe == r; Bilder.kasten(self, z, HELL if an else Color(.15, .15, .15), 5. if an else 2., ROT if an else Color(.4, .4, .4), .03); _s(laut, z.position + Vector2(24., 47.), "OUTFITS", 28, ROT if an else Color(.62, .61, .59))
	for i in 4:
		var h := _haken(i); h.position.x += (1. - a) * 900.; var hier := an and satz == i; var leer: bool = i < 3 and (Tracht.saetze[i] as Dictionary).is_empty(); Bilder.kasten(self, h, SCHWARZ if hier else Color(.3, .3, .3) if not leer else Color(.55, .55, .55), 4. if hier else 0., ROT, .1)
		_s(laut, h.position + Vector2(0., 34.), "RANDOM" if i == 3 else "EMPTY" if leer else str(i + 1), 24, HELL if not leer or hier else SCHWARZ, HORIZONTAL_ALIGNMENT_CENTER, h.size.x if i == 3 or leer else h.size.x - 44.)
		if i < 3 and not leer: var f: Vector3 = Werk.SCHALE[Tracht.saetze[i]["farbe"]][1]; draw_circle(h.position + Vector2(h.size.x - 38., 25.), 12., Color(f.x, f.y, f.z)); draw_arc(h.position + Vector2(h.size.x - 38., 25.), 12., 0., TAU, 24, HELL, 2.5, true)
