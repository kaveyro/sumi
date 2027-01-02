class_name Waffenwahl extends Control
# Die Waffenkammer als Seite: links die Waffe gross, rechts was sie kann, beide Haltungen und wie The Inkstone sie umschmieden wuerde. Unten alle
const SCHWARZ := Color(.03, .03, .03); const HELL := Color(.96, .955, .945); const ROT := Color(.8, .02, .04); const GRAU := Color(.36, .35, .34); const JADE := Color(.05, .62, .45)
# Was die Balken zeigen: [Name, Schluessel, kleinster, groesster Wert]
const WERTE := [["Damage", "schaden", .4, 1.75], ["Speed", "tempo", .6, 1.45], ["Reach", "weite", .6, 1.8], ["Breaks stances", "bruch", .5, 2.6], ["Deflect window", "fenster", .55, 1.15]]
# Ein Satz dazu, fuer wen sie taugt
const RAT := {"katana": "Start here. It forgives, and it teaches the parry.", "nodachi": "For crowds and shields. Commit, or do not swing.", "kodachi": "Stay close, dash often, finish often.", "kusarigama": "Keep them at arm's length, then pull one in.", "faecher": "Archers hate it. So does anyone who throws things.", "pinsel": "Draw first, then let them come to you."}
var sp: Spiel; var offen := false; var t := 0.; var wahl := 0; var form := 0; var laut := Bilder.schrift("laut"); var wort := Bilder.schrift("wort"); var K_: Array = Werk.WAFFEN.keys(); var W: Array = K_ + Zweit.ARTEN.keys() + ["daemon"]; var umbauten := false; var spielart := 0; var _halt := false; var dreh := 0.; var wt := 0.
var bilder: Array[SubViewport] = []; var gelenk: Array[Node3D] = []; var zeichen := Control.new(); var vorn := Control.new(); var oben := Control.new()
func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_IGNORE; visible = false; z_index = 6
	zeichen.material = Bilder.stoff("tusche2d", 0, {"rausch": Bilder.hol("rausch")}); vorn.material = Bilder.stoff("waffenbild")
	for c: Control in [zeichen, vorn, oben]: c.set_anchors_and_offsets_preset(PRESET_FULL_RECT); c.mouse_filter = MOUSE_FILTER_IGNORE; add_child(c)
	zeichen.draw.connect(_zeichen); vorn.draw.connect(_waffen); oben.draw.connect(_oben)
func _baue() -> void:
	if not bilder.is_empty(): return
	for w: String in W + K_.map(_mein):
		var v := SubViewport.new(); v.own_world_3d = true; v.transparent_bg = true; v.size = Vector2i(1000, 1000); v.msaa_3d = Viewport.MSAA_4X; v.render_target_update_mode = SubViewport.UPDATE_DISABLED; add_child(v); var k := Camera3D.new(); k.projection = Camera3D.PROJECTION_ORTHOGONAL; k.size = 2.15; k.cull_mask = 0x7ffff; k.position = Vector3(0, 0, 4); v.add_child(k); var l := DirectionalLight3D.new(); l.rotation = Vector3(-.7, .6, 0); v.add_child(l)
		var g := Node3D.new(); v.add_child(g); var n: String = _daten(w)["netz"]; var faecher := 3 if w == "nadel" else 1
		for j in faecher:
			var m := MeshInstance3D.new(); m.mesh = Modell.netz(n, Modell.lade(n)); m.material_override = Koerper.material(); var a := m.mesh.get_aabb(); var s := (1.7 if w != "stern" else 1.25) / maxf(a.size.z, maxf(a.size.y, a.size.x)); var b := Basis(Vector3.RIGHT, (j - 1) * .22 if faecher > 1 else 0.) * (Basis(Vector3.BACK, PI / 2.) if w == "stern" else Basis())
			if not klein(w) or w.begins_with("2"): s *= 1.9 / 1.7
			m.transform = Transform3D(b.scaled(Vector3.ONE * s), -(b * (a.position + a.size * .5)) * s + Vector3(0, (1 - j) * .34 if faecher > 1 else 0., 0)); g.add_child(m)
		bilder.append(v); gelenk.append(g)
# W und dahinter je Klinge noch einmal das, was ein Endmeister hinterlassen hat
func _zeigt() -> int: return W.size() + wahl if form == 2 and not klein() else wahl
func _mein(w: String) -> String: return "2" + w
static func _daten(w: String) -> Dictionary: return Meisterwaffe.ALLE[w.substr(1)] if w.begins_with("2") else Ausbau.DAEMON if w == "daemon" else Zweit.ARTEN[w] if Zweit.ARTEN.has(w) else Werk.WAFFEN[w]
func klein(w := "") -> bool: return not Werk.WAFFEN.has(w if w != "" else waffe())      # fuer den Aermel oder der Daemon, keine Klinge
func _form(w: String) -> int: return 0 if klein(w) else Werk.form(w)
func _reihe(unten: bool) -> void:
	if unten == klein(): return
	_waehle(W.find(Werk.zweit if unten else sp.ninja.waffe))
func auf(w := "") -> void:
	_baue(); offen = true; visible = true; t = 0.; wt = 0.; wahl = maxi(0, W.find(w if w != "" else Werk.waffe)); form = _form(W[wahl]); _merkt(); get_tree().paused = true; sp.klang.spiel("zieh", Vector3.ZERO, -8., .9); for i in bilder.size(): bilder[i].render_target_update_mode = SubViewport.UPDATE_ALWAYS if i == _zeigt() else SubViewport.UPDATE_ONCE; _stelle(i)
func zu() -> void:
	if not offen: return
	offen = false; visible = false; get_tree().paused = false; sp.klang.spiel("blink", Vector3.ZERO, -14.); for v in bilder: v.render_target_update_mode = SubViewport.UPDATE_DISABLED
func _stelle(i: int) -> void: gelenk[i].basis = Basis(Vector3.BACK, .62) * Basis(Vector3.UP, -PI / 2.) * Basis(Vector3.BACK, sin(dreh) * .5 + .35)
func waffe() -> String: return W[wahl]
func _ruecke(d: int) -> void: var n0 := K_.size(); _waehle(n0 + posmod(wahl - n0 + d, W.size() - n0) if klein() else posmod(wahl + d, n0))
func _waehle(i: int) -> void:
	if i == wahl: return
	bilder[_zeigt()].render_target_update_mode = SubViewport.UPDATE_ONCE; wahl = i; form = _form(W[i]); bilder[_zeigt()].render_target_update_mode = SubViewport.UPDATE_ALWAYS; _merkt(); wt = 0.; sp.klang.spiel("blink", Vector3.ZERO, -12.)
func _haltung(f: int) -> void: if f != form and not klein(): bilder[_zeigt()].render_target_update_mode = SubViewport.UPDATE_ONCE; form = f; bilder[_zeigt()].render_target_update_mode = SubViewport.UPDATE_ALWAYS; wt = 0.; sp.klang.spiel("blink", Vector3.ZERO, -12., 1.2)
# ---- Unten rechts: Raenge der Klinge oder ihre Umbauten, beim Aermel und beim Daemon die Spielarten
func _arten() -> Array: return (Ausbau.ART[waffe()] as Dictionary).keys()
func _merkt() -> void: umbauten = false; spielart = _arten().find(Ausbau.art(waffe())) if klein() else 0
func _weiter() -> void:
	if klein(): spielart = (spielart + 1) % _arten().size()
	else: umbauten = not umbauten
	sp.klang.spiel("blink", Vector3.ZERO, -12., 1.2)
# Was der kleine Knopf tut: [Wort, geht es]
func handel() -> Array:
	var w := waffe()
	if not klein():
		if Ausbau.r(w) >= 4: return ["COMPLETE", false]
		return ["ENGRAVE  %d" % Ausbau.rangpreis(w), Werk.darf(w) and Werk.pigment >= Ausbau.rangpreis(w)]
	var k: String = _arten()[spielart]; if Ausbau.hat_art(w, k): return ["CHOSEN", false] if Ausbau.art(w) == k else ["CHOOSE", Werk.darf(w)]
	return ["LEARN  %d" % Ausbau.ART[w][k][1], Werk.darf(w) and Werk.pigment >= int(Ausbau.ART[w][k][1])]
func handle() -> void:
	var w := waffe(); var ja := false
	if not klein(): umbauten = false; ja = Ausbau.kaufe_rang(w)
	else: var k: String = _arten()[spielart]; ja = Ausbau.waehle_art(w, k) if Ausbau.hat_art(w, k) else Ausbau.kaufe_art(w, k)
	if not ja: sp.klang.spiel("leer", Vector3.ZERO, -4.); return
	sp.klang.spiel("bruch", Vector3.ZERO, -6.); sp.klang.spiel("ting", Vector3.ZERO, -5., .7); if klein(): sp.zweit.neu()
func _unten() -> float: return 690. if not klein() else 592.
func _kaufknopf() -> Rect2: var b := 236.; return Rect2(size.x - 90. - b, _unten() - 27., b, 38.)
func _zeile(i: int) -> Rect2: return Rect2(_rechts(), _unten() + 12. + i * 38., size.x - _rechts() - 90., 38.)
# Nehmen, freischalten oder die Haltung wechseln
func nimm() -> void:
	var w := waffe(); var L := sp.lauf; if w == "daemon": handle(); return
	if not Werk.darf(w):
		if not Werk.kaufe(w): sp.klang.spiel("leer", Vector3.ZERO, -4.); wt = 0.; return
		sp.klang.spiel("bruch", Vector3.ZERO, -6.); sp.anzeige.meldung(_daten(w)["name"], "Yours now.", true)
	if klein(): Werk.zweit = w; Werk.sichere(); sp.zweit.neu(); sp.klang.spiel("zieh", Vector3.ZERO, 0., 1.4); sp.funke(sp.ninja.global_position + Vector3(0, 1.2, 0), 1.3, Spiel.JADE); L.neue_orte(); zu(); return
	if not _frei(w, form): sp.klang.spiel("leer", Vector3.ZERO, -4.); return
	Werk.stelle(w, form)
	Werk.waffe = w; Werk.sichere(); sp.ninja.ruestung(w); sp.klang.spiel("zieh", Vector3.ZERO); sp.funke(sp.ninja.global_position + Vector3(0, 1.2, 0), 1.6, Spiel.JADE); L.neue_orte(); zu()
static func _frei(w: String, f: int) -> bool: return f == 0 or f == 1 and Werk.form_frei(w) or f == 2 and Meisterwaffe.frei(w)
# Was unter dem Knopf passiert: [Wort, geht es, Grund]
func lage() -> Array:
	var w := waffe(); if w == "daemon": var H := handel(); return [H[0] if H[0] != "CHOSEN" else "IT LISTENS", H[1] or H[0] == "CHOSEN", "You have %d pigment." % Werk.pigment if str(H[0]).begins_with("LEARN") else "This is how it will come out."]
	if not Werk.darf(w):
		var p := int(Werk.WERKE[w][2])
		if not Werk.offen(w): return ["LOCKED", false, "Unlock the %s first." % Werk.braucht(w) if Werk.WERKE.has(Werk.WERKE[w][3]) else "The Painter still holds it. Bring him to his knees."]
		return ["UNLOCK  %d" % p, Werk.pigment >= p, "You have %d pigment." % Werk.pigment if Werk.pigment >= p else "You have %d pigment, %d short. Every run brings some." % [Werk.pigment, p - Werk.pigment]]
	if klein(): return ["KEEP IT", true, "This is what you carry."] if Werk.zweit == w else ["TAKE IT", true, "It goes with every blade."]
	if not _frei(w, form): return ["SEALED", false, "Win a boss duel with it to learn this stance." if form == 1 else "%s still holds it. Win it." % Meisterwaffe.ALLE[w]["von"]]
	if sp.ninja.waffe == w and Werk.form(w) == form: return ["KEEP IT", true, "This is what you carry."]
	return ["TAKE IT" if sp.ninja.waffe != w else "CHANGE STANCE", true, ""]
func wert(k: String, f: int) -> float: var w := waffe(); var H := Formen.wie(w, f); return float(H[k]) if H.has(k) else float(Werk.WAFFEN[w][k])
func ereignis(e: InputEvent) -> void:
	if t < .15: return
	if e.is_action_pressed("pause"): zu(); return
	if e is InputEventJoypadButton and e.is_pressed():
		match (e as InputEventJoypadButton).button_index:
			JOY_BUTTON_B: zu()
			JOY_BUTTON_A: nimm()
			JOY_BUTTON_X: handle()
			JOY_BUTTON_RIGHT_STICK: _weiter()
			JOY_BUTTON_DPAD_LEFT, JOY_BUTTON_LEFT_SHOULDER: _ruecke(-1)
			JOY_BUTTON_DPAD_RIGHT, JOY_BUTTON_RIGHT_SHOULDER: _ruecke(1)
			JOY_BUTTON_DPAD_UP: _reihe(false)
			JOY_BUTTON_DPAD_DOWN: _reihe(true)
			JOY_BUTTON_Y: _haltung((form + 1) % 3)
		return
	if e is InputEventJoypadMotion:
		var m := e as InputEventJoypadMotion; if m.axis not in [JOY_AXIS_LEFT_Y, JOY_AXIS_LEFT_X]: return
		if absf(m.axis_value) < .35: _halt = false
		elif absf(m.axis_value) > .6 and not _halt:
			_halt = true; if m.axis == JOY_AXIS_LEFT_X: _ruecke(1 if m.axis_value > 0. else -1)
			else: _reihe(m.axis_value > 0.)
		return
	if e is InputEventMouseButton:
		if not e.is_pressed(): return
		var b := (e as InputEventMouseButton).button_index; var p := (e as InputEventMouseButton).position
		if b in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]: _ruecke(-1 if b == MOUSE_BUTTON_WHEEL_UP else 1)
		elif b == MOUSE_BUTTON_LEFT:
			for i in W.size(): if _feld(i).has_point(p): _waehle(i); return
			for i in 3: if _karte(i).has_point(p): _haltung(i); return
			if _knopf().has_point(p): nimm(); return
			if _kaufknopf().has_point(p): handle(); return
			if not klein(): if Rect2(_rechts(), _unten() - 27., 460., 38.).has_point(p): _weiter()
			if klein(): for i in _arten().size(): if _zeile(i).has_point(p): spielart = i; sp.klang.spiel("blink", Vector3.ZERO, -12., 1.2); return
		return
	if e is InputEventKey and (e as InputEventKey).pressed:
		match (e as InputEventKey).physical_keycode:
			KEY_ENTER, KEY_SPACE, KEY_E: if not e.is_echo(): nimm()
			KEY_Q: if not e.is_echo(): handle()
			KEY_R: if not e.is_echo(): _weiter()
			KEY_TAB: if not e.is_echo(): _haltung((form + 1) % 3)
			KEY_UP, KEY_W: _reihe(false)
			KEY_DOWN, KEY_S: _reihe(true)
			KEY_LEFT, KEY_A: _ruecke(-1)
			KEY_RIGHT, KEY_D: _ruecke(1)
func _rechts() -> float: return size.x * .46
func _feld(i: int) -> Rect2:
	var n0 := K_.size(); var g := size.x * .46 - 130.; if i < n0: var b := g / n0; return Rect2(70. + i * b, size.y - 322., b - 12., 112.)
	var b2 := (g - 210.) / (W.size() - n0); return Rect2(280. + (i - n0) * b2, size.y - 194., b2 - 12., 94.)
func _karte(i: int) -> Rect2: var b := (size.x - _rechts() - 76.) / 3.; return Rect2(_rechts() + i * b, 460., b - 14., 192.)
func _knopf() -> Rect2: return Rect2(_rechts(), size.y - 172., 360., 66.)
func _process(dt: float) -> void:
	if not offen: return
	var e := minf(dt / maxf(Engine.time_scale, .001), .05); t += e; wt += e; dreh += e * .8; _stelle(_zeigt()); queue_redraw(); for c: Control in [zeichen, vorn, oben]: c.queue_redraw()
func _s(f: Font, o: Vector2, s: String, g: int, c: Color, lage_ := HORIZONTAL_ALIGNMENT_LEFT, b := -1.) -> void: draw_string(f, o, Deutsch.t(s), lage_, b, g, c)
func _absatz(o: Vector2, s: String, g: int, c: Color, b: float, n := 3) -> float: draw_multiline_string(wort, o, Deutsch.t(s), HORIZONTAL_ALIGNMENT_LEFT, b, g, n, c); return wort.get_multiline_string_size(Deutsch.t(s), HORIZONTAL_ALIGNMENT_LEFT, b, g, n).y
func _bild(i: int, r: Rect2, grau: bool) -> void: vorn.draw_texture_rect(bilder[i].get_texture(), r, false, Color(.3, .3, .3) if grau else Color.WHITE)
func _blatt(a: float) -> Rect2: return Rect2(70. - (1. - a) * 900., 120., size.x * .46 - 142., size.y - 466.)
func _zug() -> float: return 1. - pow(1. - clampf(t / .22, 0., 1.), 3.)
func _zeichen() -> void:
	if not offen: return
	if klein(): return
	var m := _blatt(_zug()).get_center() - Vector2(0., 92.); var nr: int = Werk.WAFFEN[waffe()]["zeichen"]; zeichen.draw_texture_rect_region(Bilder.hol("zeichen"), Rect2(m - Vector2(270., 270.), Vector2(540., 540.)), Rect2((nr % 4) * 256, (nr / 4) * 256, 256, 256), Color(.9, .74, .7))
func _waffen() -> void:
	if not offen: return
	var P := _blatt(_zug()); var m := P.get_center() - Vector2(0., 92.); var c := 1. - pow(1. - clampf(wt / .2, 0., 1.), 3.); var g := (P.size.y - 190.) * (1.12 + .06 * (1. - c)); var da := Werk.darf(waffe()) and (klein() or _frei(waffe(), form) or form == 1); _bild(_zeigt(), Rect2(m - Vector2(g, g) * .5 + Vector2((1. - c) * 130., 0.), Vector2(g, g)), not da)
	for i in W.size(): var r := _feld(i); r.position.y += (1. - _zug()) * 300.; var k := minf(r.size.x, r.size.y) * (1.06 if i < K_.size() else 1.25); _bild(i, Rect2(r.get_center() - Vector2(k, k) * .5, Vector2(k, k)), not Werk.darf(W[i]))
func _oben() -> void:
	if not offen: return
	var a := _zug(); var P := _blatt(a); var da := Werk.darf(waffe())
	if not da: var s0 := "UNLOCK IT TO CARRY IT"; var b0 := laut.get_string_size(Deutsch.t(s0), HORIZONTAL_ALIGNMENT_LEFT, -1, 26).x; Bilder.kasten(oben, Rect2(P.end.x - b0 - 66., P.position.y + 20., b0 + 40., 42.), ROT, 3., SCHWARZ, .2); _o(laut, Vector2(P.end.x - b0 - 46., P.position.y + 50.), s0, 26, HELL)
	# Drei Aufgaben, drei Schlaege
	for i in 3:
		if klein(): _drei(P, i); continue
		var A: Array = Waffenprobe.ALLE[waffe()][i]; var fr := Waffenprobe.frei(waffe(), i); var r := Rect2(P.position.x + 18., P.end.y - 204. + i * 62., P.size.x - 36., 56.); Bilder.kasten(oben, r, SCHWARZ, 0., SCHWARZ, .04); Bilder.raute(oben, r.position + Vector2(24., 28.), 10., fr, Spiel_gold(), HELL)
		_o(laut, r.position + Vector2(48., 25.), str(A[0]).to_upper(), 23, HELL if fr else Color(.8, .79, .77)); var l2: String = str(A[1]) if fr else str(A[5]); _o(wort, r.position + Vector2(48., 47.), l2, _gr(l2, 20, r.size.x - 62.), Color(.86, .855, .84))
		var re: String = {"pause": "AFTER A PAUSE", "antwort": "AFTER A DEFLECT", "siegel": "AFTER A SEAL DASH"}[A[2]] if fr else "%d / %d" % [Waffenprobe.zahl(waffe(), i), A[4]]; var rb := laut.get_string_size(Deutsch.t(re), HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x; _o(laut, r.position + Vector2(r.size.x - rb - 16., 25.), re, 20, Color(.1, .85, .6) if fr else Color(.95, .72, .2))
	for i in W.size():
		var r := _feld(i); r.position.y += (1. - a) * 300.; var frei := Werk.darf(W[i])
		for k in Ausbau.r(W[i]): Bilder.raute(oben, r.position + Vector2(14. + k * 15., r.size.y - 13.), 6., true, Color(.95, .72, .2))
		if W[i] in [sp.ninja.waffe, Werk.zweit]: Bilder.raute(oben, r.position + Vector2(r.size.x - 10., 12.), 11., true, JADE)
		if not frei: var ps := str(Werk.WERKE[W[i]][2]) if Werk.offen(W[i]) else "-"; var pb := laut.get_string_size(Deutsch.t(ps), HORIZONTAL_ALIGNMENT_LEFT, -1, 23).x; Bilder.kasten(oben, Rect2(r.end.x - pb - 24., r.end.y - 32., pb + 18., 28.), Color(.95, .72, .2), 0., HELL, .15); _o(laut, Vector2(r.end.x - pb - 15., r.end.y - 10.), ps, 23, SCHWARZ)
# Was eine Waffe fuer den Aermel kann
func _drei(P: Rect2, i: int) -> void:
	var A: Array = _daten(waffe())["rat"][i]; var r := Rect2(P.position.x + 18., P.end.y - 204. + i * 62., P.size.x - 36., 56.); Bilder.kasten(oben, r, SCHWARZ, 0., SCHWARZ, .04); Bilder.raute(oben, r.position + Vector2(24., 28.), 10., true, JADE, HELL); _o(laut, r.position + Vector2(48., 25.), str(A[0]).to_upper(), 23, HELL); _o(wort, r.position + Vector2(48., 47.), A[1], _gr(A[1], 20, r.size.x - 62.), Color(.86, .855, .84))
# Rechts daneben: wie man sie wirft
func _gebrauch(x: float, br: float) -> void:
	var w := waffe(); var b := w == "bogen"; var y := 267.; var T := [["Right stick", "Push it where you want to hit. Your feet keep running wherever they like." if not b else "Push to draw, let it spring back to shoot. Your feet keep running wherever they like."], [sp.anzeige.pad(Tasten.name("zweit", 1)), "Without the stick it finds the nearest foe by itself."]] if sp.stick else [[Tasten.name("zweit", 0), "Goes where the pointer is, no matter where you run." if not b else "Hold to draw, let go to shoot. It goes where the pointer is, no matter where you run."], [Tasten.name("zweit", 0), "Near enough is enough: it finds the foe beside the pointer."]]
	if w == "daemon": T = [[sp.anzeige.pad(Tasten.name("daemon", 1)) if sp.stick else Tasten.name("daemon", 0), "Call it when the horned bar is full."], [sp.anzeige.pad(Tasten.name("daemon", 1)) if sp.stick else Tasten.name("daemon", 0), "Once more while it is awake, and it leaves with a burst."]]
	T.append(["", "Blood fills the bar: pools, hits, finishers, and whoever falls." if w == "daemon" else "Cuts, deflections and finishers fill your sleeve again." if w != "stern" else "A caught star is blunt for three seconds. Cuts and deflections sharpen it sooner."])
	for i in T.size():
		var r := Rect2(x, y + i * 98., br, 88.); Bilder.kasten(self, r, Color(.15, .15, .15), 2., Color(.4, .4, .4), .04); var q := 150.; var k: String = T[i][0]
		if k == "": Bilder.raute(self, r.position + Vector2(q * .5, 44.), 15., true, JADE, HELL)
		elif sp.stick and Knopf.kennt(k): Knopf.male(self, k, r.position + Vector2(q * .5, 44.), 26.)
		else: _s(laut, r.position + Vector2(8., 55.), k, 30, Color(.95, .72, .2), HORIZONTAL_ALIGNMENT_CENTER, q - 16.)
		var ein := wort.get_string_size(Deutsch.t(T[i][1]), HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x < br - q - 24.; _absatz(r.position + Vector2(q, 52. if ein else 37.), T[i][1], 24, HELL, br - q - 24., 2)
	_ueberschrift(x, ["HOW IT COMES OUT" if w == "daemon" else "WAYS TO THROW" if not b else "WAYS TO SHOOT"]); var K := _arten()
	for i in K.size():
		var A: Array = Ausbau.ART[w][K[i]]; var r := _zeile(i); r.position.x = x; var an := i == spielart; var hat_ := Ausbau.hat_art(w, K[i]); if an: Bilder.kasten(self, r, HELL, 3., ROT, .1)
		Bilder.raute(self, Vector2(x + 22., r.position.y + 20.), 9., Ausbau.art(w) == K[i], JADE, SCHWARZ if an else HELL); _s(laut, Vector2(x + 44., r.position.y + 28.), str(A[0]).to_upper(), 24, SCHWARZ if an else HELL if hat_ else Color(.66, .65, .63)); var nb := laut.get_string_size(Deutsch.t(str(A[0]).to_upper()), HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x
		var ps := "" if hat_ else str(A[1]); _s(wort, Vector2(x + 62. + nb, r.position.y + 28.), A[2], _gr(A[2], 22, br - nb - 130.), Color(.2, .2, .2) if an else Color(.8, .795, .78)); _s(laut, Vector2(x, r.position.y + 28.), ps, 23, ROT if an else Color(.95, .72, .2), HORIZONTAL_ALIGNMENT_RIGHT, br - 14.)
	_s(laut, Vector2(x, 794.), "FOUND ON THE ROAD", 24, Color(.95, .72, .2)); if w == "daemon": _gabe("t_daemon", x, 830., br)
	else: _gabe("z_mehr", x, 830., br); _gabe("z_" + w, x, 868., br)
# Zeile ueber der Liste: ein oder zwei Namen, der gewaehlte leuchtet. Rechts der kleine Knopf
func _ueberschrift(x: float, N_: Array, an := 0) -> void:
	var o := x; for i in N_.size(): _s(laut, Vector2(o, _unten()), N_[i], 24, Color(.95, .72, .2) if i == an else Color(.5, .5, .49)); o += laut.get_string_size(Deutsch.t(N_[i]), HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x + 28.
	var H := handel(); var K := _kaufknopf(); K.position.x += x - _rechts(); Bilder.kasten(self, K, Color(.95, .72, .2) if H[1] else Color(.3, .3, .3), 3., HELL if H[1] else Color(.45, .45, .45), .15); _s(laut, K.position + Vector2(0., 28.), H[0], 23, SCHWARZ if H[1] else Color(.75, .74, .73), HORIZONTAL_ALIGNMENT_CENTER, K.size.x)
func _raenge(w: String, x: float, br: float) -> void:
	for i in 4:
		var R: Array = Ausbau.RANG[w][i]; var da := Ausbau.r(w) > i; var y := _unten() + 40. + i * 38.; Bilder.raute(self, Vector2(x + 10., y - 8.), 9., da, JADE, HELL if da or Ausbau.r(w) == i else Color(.45, .45, .45)); var f := HELL if da else Color(.72, .71, .69) if Ausbau.r(w) == i else Color(.5, .5, .49)
		_s(laut, Vector2(x + 30., y), str(R[0]).to_upper(), 24, f); var b := laut.get_string_size(Deutsch.t(str(R[0]).to_upper()), HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x; _s(wort, Vector2(x + 48. + b, y), R[1], _gr(R[1], 23, br - b - 52.), f)
func Spiel_gold() -> Color: return Color(.95, .72, .2)
func _gr(s: String, g: int, b: float) -> int:
	while g > 14 and wort.get_string_size(Deutsch.t(s), HORIZONTAL_ALIGNMENT_LEFT, -1, g).x > b: g -= 1
	return g
func _o(f: Font, o: Vector2, s: String, g: int, c: Color) -> void: oben.draw_string(f, o, Deutsch.t(s), HORIZONTAL_ALIGNMENT_LEFT, -1, g, c)
func _draw() -> void:
	if not offen: return
	var a := 1. - pow(1. - clampf(t / .22, 0., 1.), 3.); var c := 1. - pow(1. - clampf(wt / .2, 0., 1.), 3.); var w := waffe(); var D: Dictionary = _daten(w); draw_rect(Rect2(Vector2.ZERO, size), Color(SCHWARZ, .95))
	# Die Waffe auf hellem Papier, dahinter ihr Zeichen und Strahlen
	var P := _blatt(a); Bilder.kasten(self, P, HELL, 6., ROT, .03); var m := P.get_center() - Vector2(0., 92.); for i in 26:
		var v := Vector2.from_angle(i * TAU / 26. + .04 * sin(i * 7.)); var l0 := 300. + 40. * sin(i * 3.3); var l1 := minf(P.size.x * .49 / maxf(absf(v.x), .001), (P.size.y * .49 - 92.) / maxf(absf(v.y), .001)); var q := v.orthogonal(); if l1 > l0: draw_colored_polygon(PackedVector2Array([m + v * l0, m + v * l1 + q * 7., m + v * l1 - q * 7.]), Color(SCHWARZ, .13))
	# Alle unten
	for i in W.size():
		var r := _feld(i); r.position.y += (1. - a) * 300.; var an := i == wahl; var frei := Werk.darf(W[i]); Bilder.kasten(self, r, HELL if an else Color(.74, .735, .72) if frei else Color(.3, .3, .3), 5. if an else 0., ROT, .08)
	var ys := "AT YOUR SIDE"; _s(laut, Vector2(70. - (1. - a) * 900., size.y - 138.), ys, 27, Color(.95, .72, .2)); _s(wort, Vector2(70. - (1. - a) * 900., size.y - 112.), "with any blade", 21, Color(.72, .71, .69))
	# Was sie kann
	var x := _rechts() + (1. - a) * 900.; var br := size.x - _rechts() - 90.; var titel := str(Formen.wie(w, 2)["haltung"] if form == 2 and not klein() else D["name"]).to_upper(); _s(laut, Vector2(x, 176.), titel, 76, HELL); var nb := laut.get_string_size(Deutsch.t(titel), HORIZONTAL_ALIGNMENT_LEFT, -1, 76).x
	_s(wort, Vector2(x + nb + 26., 172.), "in your blood" if w == "daemon" else "at your side", 26, Color(.72, .71, .69)) if klein() else _klinge(w, D, x, nb, br, a, c); _absatz(Vector2(x, 216.), str(D["zeile"]), 28, HELL, br, 2) if form != 2 or klein() else _absatz(Vector2(x, 212.), str(Formen.wie(w, 2)["satz"]), 24, HELL, br, 2)
	if klein(): _gebrauch(x, br)
	var La := lage(); var K := _knopf(); K.position.x += (1. - a) * 900.; Bilder.kasten(self, K, (HELL if La[1] else Color(.34, .34, .34)), 5., ROT if La[1] else Color(.5, .5, .5), .2); _s(laut, K.position + Vector2(0., 46.), La[0], 36, SCHWARZ, HORIZONTAL_ALIGNMENT_CENTER, K.size.x); _s(wort, K.position + Vector2(K.size.x + 34., 43.), La[2], 25, HELL)
	sp.anzeige.tasten(self, [["D-pad side" if sp.stick else "A  D", "weapon"], ["D-pad up" if sp.stick else "W  S", "blade or sleeve"]] + ([] if klein() else [[sp.anzeige.pad("Y") if sp.stick else "Tab", "stance"]]) + [[sp.anzeige.pad("RS") if sp.stick else "R", "ways" if klein() else "ranks, reforgings"], [sp.anzeige.pad("X") if sp.stick else "Q", "choose way" if klein() else "engrave"]] + [ [sp.anzeige.pad("A") if sp.stick else "E", "choose"], [sp.anzeige.pad("B") if sp.stick else "Esc", "close"]], Vector2(size.x * .5, size.y - 46.), a)
func _klinge(w: String, D: Dictionary, x: float, nb: float, br: float, a: float, c: float) -> void:
	var n := (Formen.wie(w, form).get("folge", D["folge"]) as Array).size(); _s(wort, Vector2(x + nb + 26., 172.), "%d-blow chain" % n, 26, Color(.72, .71, .69));
	for i in WERTE.size():
		var y := 292. + i * 32.; var f := clampf((wert(WERTE[i][1], form) - float(WERTE[i][2])) / (float(WERTE[i][3]) - float(WERTE[i][2])), .04, 1.); var f0 := clampf((wert(WERTE[i][1], 0) - float(WERTE[i][2])) / (float(WERTE[i][3]) - float(WERTE[i][2])), .04, 1.); _s(wort, Vector2(x, y), WERTE[i][0], 24, Color(.86, .855, .84)); var R := Rect2(x + 230., y - 17., br - 250., 15.); Bilder.kasten(self, R, Color(.24, .24, .24), 0., HELL, .6); Bilder.kasten(self, Rect2(R.position, Vector2(R.size.x * f * c, R.size.y)), HELL if absf(f - f0) < .01 else (Color(.1, .8, .58) if f > f0 else Color(.9, .25, .2)), 0., HELL, .6)
		if form > 0 and absf(f - f0) > .01: draw_rect(Rect2(R.position.x + R.size.x * f0, R.position.y - 5., 3., R.size.y + 10.), HELL)
	for i in 3:
		var r := _karte(i); r.position.x += (1. - a) * 900.; var an := i == form; var frei := _frei(w, i); Bilder.kasten(self, r, HELL if an else Color(.15, .15, .15), 4. if an else 2., ROT if an else Color(.4, .4, .4), .05); var f := SCHWARZ if an else Color(.86, .855, .84)
		var kopf := "FIRST STANCE" if i == 0 else str(Formen.wie(w, i)["haltung"]).to_upper(); var g := 27; while g > 16 and laut.get_string_size(Deutsch.t(kopf), HORIZONTAL_ALIGNMENT_LEFT, -1, g).x > r.size.x - 40.: g -= 1
		_s(laut, r.position + Vector2(20., 36.), kopf, g, f); var s: String = RAT[w] if i == 0 else Formen.wie(w, i)["satz"] if i == 1 else "Left behind by %s." % Meisterwaffe.ALLE[w]["von"]
		if not frei: s = "Win a boss duel with it." if i == 1 else "%s still holds it." % Meisterwaffe.ALLE[w]["von"]; _s(laut, r.position + Vector2(20., r.size.y - 18.), "SEALED", 22, ROT if an else Color(1., .36, .3))
		var gr := 21; while gr > 15 and wort.get_multiline_string_size(Deutsch.t(s), HORIZONTAL_ALIGNMENT_LEFT, r.size.x - 38., gr).y > r.size.y - 52.: gr -= 1
		_absatz(r.position + Vector2(20., 62.), s, gr, f, r.size.x - 38., 7)
	# Raenge aus Pigment, oder wie man sie unterwegs umschmieden kann
	_ueberschrift(x, ["RANKS", "REFORGED ON THE ROAD"], int(umbauten)); if not umbauten: _raenge(w, x, br); return
	var y := _unten() + 36.
	for id: String in Lauf.GABEN:
		var G: Array = Lauf.GABEN[id]; if G[0] != Lauf.UMBAU or G.size() < 6 or G[5] != w: continue
		_gabe(id, x, y, br); y += 38.
func _gabe(id: String, x: float, y: float, br: float) -> void:
	Bilder.raute(self, Vector2(x + 10., y - 8.), 8., false, HELL, SCHWARZ); _s(laut, Vector2(x + 30., y), str(Lauf.GABEN[id][1]).to_upper(), 24, HELL); var gb := laut.get_string_size(Deutsch.t(str(Lauf.GABEN[id][1]).to_upper()), HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x; var gr := 23; while gr > 17 and wort.get_string_size(Deutsch.t(Lauf.GABEN[id][3]), HORIZONTAL_ALIGNMENT_LEFT, -1, gr).x > br - gb - 52.: gr -= 1
	_s(wort, Vector2(x + 48. + gb, y), Lauf.GABEN[id][3], gr, Color(.8, .795, .78))
