class_name Chronik extends Control
# Das Buch im Studio: links die letzten zwanzig Laeufe, rechts der gewaehlte mit Waffe, Gaben und Ende. Zweites Blatt: die gefundenen Bilder
const SCHWARZ := Color(.03, .03, .03); const HELL := Color(.96, .955, .945); const ROT := Color(.8, .02, .04); const GRAU := Color(.42, .41, .4); const REIHEN := 10; const MERKT := 20
const WEGE := ["The Drowned Village", "The White Pass", "The Shadow Theatre", "The Burning Library", "The Court of Masks", "The Ink Sea"]
var sp: Spiel; var offen := false; var t := 0.; var wahl := 0; var blatt := 0; var bild := 0; var fund := 0; var laut := Bilder.schrift("laut"); var wort := Bilder.schrift("wort"); var _halt := false; var maus := Vector2.ZERO
func _ready() -> void: set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_IGNORE; visible = false; z_index = 6
func auf(b := 0) -> void: offen = true; visible = true; t = 0.; wahl = 0; blatt = b; get_tree().paused = true; maus = get_local_mouse_position(); sp.klang.spiel("zieh", Vector3.ZERO, -9., .8)
func zu() -> void: if offen: offen = false; visible = false; get_tree().paused = false; sp.klang.spiel("blink", Vector3.ZERO, -14.)

# ---- Was von einem Lauf bleibt
static func merke(L: Lauf) -> void:
	var n := L.sp.ninja; var g := {}; for k: String in L.gaben: g[k] = int(L.gaben[k])
	Werk.chronik.push_front({"tag": Time.get_date_string_from_system(), "modus": L.modus, "weg": L.weg if L.stufe > Lauf.TOR1 else -1, "sieg": L.sieg, "stufe": L.stufe, "raum": L.raum, "durch": "" if L.sieg else L.sp.taeter, "waffe": n.waffe, "netsuke": Netsuke.haengt if Netsuke.gilt(L) else "", "gaben": g, "tote": L.sp.getoetet_n, "paraden": n.paraden, "finisher": n.finisher, "erlitten": n.erlitten, "kette": L.sp.besteKombo, "zeit": L.zeit, "schwur": Werk.schwur.size(), "lohn": L.lohn, "extra": L.ausgang})
	if Werk.chronik.size() > MERKT: Werk.chronik.resize(MERKT)
# Wer hat getroffen?  Der Gegner, der dem Ausgangspunkt des Schlags am naechsten steht
static func taeter(sp_: Spiel, von: Vector3) -> String:
	if sp_.glut != null and sp_.uhr - sp_.glut.traf < .05: return "the fire"
	if sp_.uhr - sp_.meer.traf < .05: return "the tide"
	var best := wer(sp_, von); return nenne(best) if best != null else "something thrown"
static func wer(sp_: Spiel, von: Vector3) -> Samurai:
	var best: Samurai = null; var l := 2.4; for g in sp_.gegner: if is_instance_valid(g): var d := Vector2(g.global_position.x - von.x, g.global_position.z - von.z).length(); if d < l: l = d; best = g
	return best
static func nenne(g: Samurai) -> String:
	if not g.bei.is_empty(): return Beiname.heisst(g.bei)
	if g.boss or g.rang > 0:
		var r := PackedStringArray(); for x in g.titel.to_lower().split(" "): r.append(x.capitalize() if x != "of" else x)
		return " ".join(r) if r[0] == "The" else "an " + " ".join(r)
	if g is Laeufer: return "a Snow Runner"
	if g is Aschehund: return "an Ash Hound"
	if g is Wolf: return "a Wolf"
	if g is Traeger: return "an Avalanche Bearer"
	if g is Entwurf: return "a draft"
	if g is Puppe: return "a Puppet"
	if g is Leser: return "a Reader"
	if g is Hoefling: return "a Courtier" if (g as Hoefling).maske != "" else "an Empty Robe"
	if g is Taenzerin: return "a Fan Dancer"
	if g is Taucher: return "a Pearl Diver"
	if g is Harpunier: return "The Helmsman" if (g as Harpunier).meister else "a Harpooner"
	if g is Ertrunkener: return "one of the Drowned"
	if g is Moench: return "a Bell Monk"
	if g is Krieger: return ["a Spearman", "an Archer", "a Gate Shield"][clampi((g as Krieger).typ, 0, 2)]
	return ["an Oni", "a Ronin", "a Tengu"][clampi(g.wer, 0, 2)]
static func art(x: Dictionary) -> String: return {"tag": "Daily Scroll", "woche": "Weekly Scroll", "bosse": "Trial of Masters", "duo": "Two at Once", "rolle": "The Long Scroll"}.get(x["modus"], "")
static func ende(x: Dictionary) -> String:
	if str(x.get("extra", "")) != "": return str(x["extra"])
	if x["sieg"]: return "Reached the end of the scroll" if x["modus"] in ["", "tag", "woche"] else "Won"
	return "Fell to %s" % x["durch"] if str(x["durch"]) != "" else "Fell"

# ---- Bedienung
func _zahl() -> int: return 1 if blatt == 3 else Werk.chronik.size() if blatt == 0 else Bildrolle.ALLE.size() if blatt == 1 else Fund.ALLE.size()
func _ruecke(d: int) -> void:
	if blatt == 1: bild = posmod(bild + d, _zahl())
	elif blatt == 2: fund = posmod(fund + d, _zahl())
	elif _zahl() > 0: wahl = posmod(wahl + d, _zahl())
	sp.klang.spiel("blink", Vector3.ZERO, -13.)
func _blaettere(d := 1) -> void: blatt = posmod(blatt + d, 4); t = minf(t, .1); sp.klang.spiel("zieh", Vector3.ZERO, -14., 1.3)
func ereignis(e: InputEvent) -> void:
	if t < .15: return
	if e.is_action_pressed("pause"): zu(); return
	if e is InputEventJoypadButton and e.is_pressed():
		match (e as InputEventJoypadButton).button_index:
			JOY_BUTTON_B: zu()
			JOY_BUTTON_LEFT_SHOULDER: _blaettere(-1)
			JOY_BUTTON_RIGHT_SHOULDER, JOY_BUTTON_X, JOY_BUTTON_A, JOY_BUTTON_Y: _blaettere()
			JOY_BUTTON_DPAD_UP: _ruecke(-1 if blatt != 1 else -4)
			JOY_BUTTON_DPAD_DOWN: _ruecke(1 if blatt != 1 else 4)
			JOY_BUTTON_DPAD_LEFT: _ruecke(-1)
			JOY_BUTTON_DPAD_RIGHT: _ruecke(1)
		return
	if e is InputEventJoypadMotion:
		var m := e as InputEventJoypadMotion; if m.axis not in [JOY_AXIS_LEFT_Y, JOY_AXIS_LEFT_X]: return
		if absf(m.axis_value) < .35: _halt = false
		elif absf(m.axis_value) > .6 and not _halt: _halt = true; _ruecke((1 if m.axis_value > 0. else -1) * (4 if blatt == 1 and m.axis == JOY_AXIS_LEFT_Y else 1))
		return
	if e is InputEventMouseButton:
		if not e.is_pressed(): return
		var b := (e as InputEventMouseButton).button_index
		if b in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]: _ruecke(-1 if b == MOUSE_BUTTON_WHEEL_UP else 1)
		elif b == MOUSE_BUTTON_LEFT:
			var p := (e as InputEventMouseButton).position
			for i in 4: if _lasche(i).has_point(p) and i != blatt: _blaettere(i - blatt); return
			_zeigt(p)
		return
	if e is InputEventKey and (e as InputEventKey).pressed:
		match (e as InputEventKey).physical_keycode:
			KEY_TAB, KEY_ENTER, KEY_SPACE, KEY_E: if not e.is_echo(): _blaettere()
			KEY_UP, KEY_W: _ruecke(-1 if blatt != 1 else -4)
			KEY_DOWN, KEY_S: _ruecke(1 if blatt != 1 else 4)
			KEY_LEFT, KEY_A: _ruecke(-1)
			KEY_RIGHT, KEY_D: _ruecke(1)
func _lasche(i: int) -> Rect2: return Rect2(96. + i * 352., 62., 336., 62.)
func _zeile(i: int) -> Rect2: return Rect2(96., 176. + (i - _ab()) * 76., size.x * .42, 68.)
func _feld(i: int) -> Rect2: var b := (size.x * .5 - 96.) / 4.; var h := b * .6; return Rect2(96. + (i % 4) * b, 172. + (i / 4) * h, b - 14., h - 14.)
func _ab() -> int: return clampi(wahl - REIHEN / 2, 0, maxi(0, Werk.chronik.size() - REIHEN))
func _zeigt(p: Vector2) -> void:
	for i in _zahl():
		if blatt == 0 and i >= _ab() and i < _ab() + REIHEN and _zeile(i).has_point(p): if i != wahl: wahl = i; sp.klang.spiel("blink", Vector3.ZERO, -14.); return
		if blatt == 2 and _fzeile(i).has_point(p) and i != fund: fund = i; sp.klang.spiel("blink", Vector3.ZERO, -14.); return
		if blatt == 1 and _feld(i).has_point(p) and i != bild: bild = i; sp.klang.spiel("blink", Vector3.ZERO, -14.); return
func _process(dt: float) -> void: if offen: t += minf(dt / maxf(Engine.time_scale, .001), .05); queue_redraw()

func _glyph(nr: int, o: Vector2, g: float, f: Color) -> void: draw_circle(o, g * .6, SCHWARZ); draw_texture_rect_region(Bilder.hol("zeichen"), Rect2(o - Vector2(g, g) * .5, Vector2(g, g)), Rect2((nr % 4) * 256, (nr / 4) * 256, 256, 256), f)
func _s(f: Font, o: Vector2, s: String, g: int, c: Color, lage := HORIZONTAL_ALIGNMENT_LEFT, b := -1.) -> void: draw_string(f, o, Deutsch.t(s), lage, b, g, c)
func _draw() -> void:
	scheibe.visible = false
	if not offen: return
	var a := 1. - pow(1. - clampf(t / .2, 0., 1.), 3.); draw_rect(Rect2(Vector2.ZERO, size), Color(SCHWARZ, .93))
	for i in 4: var r := _lasche(i); Bilder.kasten(self, r, HELL if i == blatt else Color(.17, .17, .17), 3. if i == blatt else 0., ROT, .2); _s(laut, r.position + Vector2(26., 43.), ["THE LAST RUNS", "FOUND PICTURES", "LOST THINGS", "THE LEDGER"][i], 34, SCHWARZ if i == blatt else Color(.62, .61, .6))
	var z := "%d of %d" % [Werk.bilder.size(), Bildrolle.ALLE.size()] if blatt == 1 else "%d of %d returned" % [Fund.zahl(), Fund.ALLE.size()] if blatt == 2 else "%d runs" % Statistik.laeufe if blatt == 3 else "%d kept" % Werk.chronik.size(); _s(wort, Vector2(1540., 104.), z, 26, Color(.7, .69, .67))
	if blatt == 0: _laeufe(a)
	elif blatt == 1: _bilder(a)
	elif blatt == 3: _zahlen(a)
	else: _funde(a)
	sp.anzeige.tasten(self, ([["D-pad" if sp.stick else "W  S", "choose"]] if blatt != 3 else []) + [[sp.anzeige.pad("RB") if sp.stick else "Tab", "other page"], [sp.anzeige.pad("B") if sp.stick else "Esc", "close"]], Vector2(size.x * .5, size.y - 46.), a)
func _laeufe(a: float) -> void:
	var C := Werk.chronik; if C.is_empty(): _s(wort, Vector2(110., 250.), "Nothing is written here yet. Go and give it something to write.", 30, HELL); return
	for i in range(_ab(), mini(_ab() + REIHEN, C.size())):
		var x := C[i]; var r := _zeile(i); r.position.x -= (1. - a) * 700.; var an := i == wahl; var c := SCHWARZ if an else HELL; if an: Bilder.kasten(self, r, HELL, 4., ROT, .16)
		else: draw_rect(r, Color(.11, .11, .11))
		_glyph(24 if x["sieg"] else 11, r.position + Vector2(42., 34.), 48., Color(1., .72, .25) if x["sieg"] else ROT); _s(laut, r.position + Vector2(84., 32.), (str(Werk.WAFFEN[x["waffe"]]["name"]) + ("" if art(x) == "" else "  -  " + art(x))).to_upper(), 26, c); _s(wort, r.position + Vector2(84., 57.), ende(x), 21, c if an else Color(.72, .71, .69))
		_s(laut, r.position + Vector2(r.size.x - 190., 32.), "ROOM %d" % x["stufe"], 24, c, HORIZONTAL_ALIGNMENT_RIGHT, 170.); _s(wort, r.position + Vector2(r.size.x - 190., 57.), str(x["tag"]), 19, c if an else Color(.6, .59, .57), HORIZONTAL_ALIGNMENT_RIGHT, 170.)
	if C.size() > REIHEN: var h := REIHEN * 76.; draw_rect(Rect2(78., 176., 5., h), Color(.2, .2, .2)); draw_rect(Rect2(78., 176. + h * _ab() / C.size(), 5., h * REIHEN / C.size()), ROT)
	# Der gewaehlte Lauf auf einem eigenen Blatt
	var x := C[wahl]; var P := Rect2(size.x * .42 + 150. + (1. - a) * 900., 150., size.x * .58 - 230., size.y - 260.); Bilder.kasten(self, P, HELL, 6., ROT, .05); var o := P.position + Vector2(48., 66.); var W: Dictionary = Werk.WAFFEN[x["waffe"]]; var br := P.size.x - 96.
	_s(laut, o, ende(x).to_upper(), 42 if ende(x).length() < 30 else 34, SCHWARZ); var wo := "in %s, room %d" % [Lauf.RAEUME[x["raum"]][1] if Lauf.RAEUME.has(x["raum"]) else "?", x["stufe"]] + ("" if int(x["weg"]) < 0 else "     by way of %s" % WEGE[x["weg"]]); _s(wort, o + Vector2(0., 38.), wo, 25, GRAU)
	_glyph(int(W["zeichen"]), o + Vector2(24., 88.), 48., HELL); _s(laut, o + Vector2(66., 99.), str(W["name"]).to_upper(), 30, SCHWARZ); var nb := laut.get_string_size(Deutsch.t(str(W["name"]).to_upper()), HORIZONTAL_ALIGNMENT_LEFT, -1, 30).x
	if str(x["netsuke"]) != "" and Netsuke.WERT.has(x["netsuke"]): _s(wort, o + Vector2(90. + nb, 98.), "with %s" % Netsuke.WERT[x["netsuke"]][0], 24, GRAU)
	if int(x["schwur"]) > 0: _s(wort, o + Vector2(0., 98.), "%d vow%s" % [x["schwur"], "" if int(x["schwur"]) == 1 else "s"], 24, ROT, HORIZONTAL_ALIGNMENT_RIGHT, br)
	var Z := [["Slain", str(x["tote"])], ["Deflections", str(x["paraden"])], ["Finishers", str(x["finisher"])], ["Best chain", str(x["kette"])], ["Hits taken", str(x["erlitten"])], ["Time", Endseite.uhr(x["zeit"])]]
	for i in Z.size(): var q := o + Vector2((i % 3) * br / 3., 172. + (i / 3) * 74.); _s(laut, q, Z[i][1], 42, SCHWARZ); _s(wort, q + Vector2(0., 27.), Z[i][0], 22, GRAU)
	var G: Dictionary = x["gaben"]; var oy := o.y + 312.; draw_rect(Rect2(o.x, oy - 14., br, 2.), Color(SCHWARZ, .3)); _s(laut, Vector2(o.x, oy + 24.), "%d GIFTS" % G.size() if G.size() != 1 else "ONE GIFT", 26, SCHWARZ)
	if G.is_empty(): return
	var sp_ := 2 if G.size() <= 16 else 3; var re := ceili(float(G.size()) / sp_); var hoch := minf(46., (P.end.y - oy - 64.) / re); var i := 0
	for id: String in G:
		if not Lauf.GABEN.has(id): continue
		var g: Array = Lauf.GABEN[id]; var q := Vector2(o.x + (i / re) * br / sp_, oy + 56. + (i % re) * hoch); i += 1; _glyph(Lauf.bild(id), q + Vector2(15., -2.), hoch * .62, Rolle.ton(g[0]).lightened(.25)); var s := str(g[1]) + ("" if int(g[2]) < 2 else " " + Lauf.roem(int(G[id]))); var gr := 23 if sp_ == 2 else 20; while gr > 14 and wort.get_string_size(Deutsch.t(s), HORIZONTAL_ALIGNMENT_LEFT, -1, gr).x > br / sp_ - 48.: gr -= 1
		_s(wort, q + Vector2(38., 6.), s, gr, SCHWARZ)
func _bilder(a: float) -> void:
	for i in Bildrolle.ALLE.size():
		var r := _feld(i); r.position.x -= (1. - a) * 800.; var da := Werk.bilder.has(Bildrolle.ALLE[i][0]); draw_rect(r.grow(5.), ROT if i == bild else Color(.2, .2, .2)); draw_rect(r, HELL if da else Color(.1, .1, .1))
		if da: draw_texture_rect(Bildrolle.textur(i), r, false)
		else: _glyph(41, r.get_center(), 54., Color(.26, .26, .26))
	var da := Werk.bilder.has(Bildrolle.ALLE[bild][0]); var B: Array = Bildrolle.ALLE[bild]; var P := Rect2(size.x * .5 + 30. + (1. - a) * 900., 150., size.x * .5 - 110., size.y - 260.); Bilder.kasten(self, P, HELL, 6., ROT, .05); var br := P.size.x - 90.; var o := P.position + Vector2(45., 45.)
	if not da: _glyph(41, P.get_center() - Vector2(0., 60.), 190., Color(.5, .49, .47)); _s(laut, Vector2(o.x, P.get_center().y + 90.), "NOT FOUND YET", 40, SCHWARZ, HORIZONTAL_ALIGNMENT_CENTER, br); draw_multiline_string(wort, Vector2(o.x, P.get_center().y + 132.), Deutsch.t("Something you can cut glints now and then. Look in %s." % B[3]), HORIZONTAL_ALIGNMENT_CENTER, br, 26, 3, GRAU); return
	var h := br * 9. / 16.; draw_rect(Rect2(o - Vector2(6., 6.), Vector2(br + 12., h + 12.)), SCHWARZ); draw_texture_rect(Bildrolle.textur(bild), Rect2(o, Vector2(br, h)), false); _s(laut, o + Vector2(0., h + 62.), str(B[1]).to_upper(), 40, SCHWARZ); draw_multiline_string(wort, o + Vector2(0., h + 106.), Deutsch.t(B[2]), HORIZONTAL_ALIGNMENT_LEFT, br, 27, 3, Color(.16, .16, .16))
	# Unten der Satz, den alle Bilder dieses Gebiets zusammen ergeben
	var ge := Raetsel.gebiet(bild); var voll := Raetsel.ganz(ge); var u := P.end.y - 172.; draw_rect(Rect2(Vector2(o.x, u), Vector2(br, 3.)), SCHWARZ); _s(wort, Vector2(o.x, u + 32.), ("solved: " + str(Lauf.GABEN[Raetsel.ALLE[ge][1]][1]) if Werk.geloest.has(ge) else "on the back, across all pictures of %s" % B[3]), 21, ROT if voll else GRAU)
	draw_multiline_string(wort, Vector2(o.x, u + 68.), Raetsel.satz(ge, true), HORIZONTAL_ALIGNMENT_LEFT, br, 26, 3, SCHWARZ)
func _fzeile(i: int) -> Rect2: return Rect2(96., 172. + i * 78., size.x * .42, 70.)
# Das Ding selbst, langsam gedreht, in einer eigenen kleinen Welt
var vitrine: SubViewport; var stueck: MeshInstance3D; var gelenk := Node3D.new(); var scheibe := Control.new(); var steht := ""
func _stell_aus(k: String, o: Vector2, g: float) -> void:
	if vitrine == null:
		vitrine = SubViewport.new(); vitrine.own_world_3d = true; vitrine.transparent_bg = true; vitrine.size = Vector2i(700, 700); vitrine.msaa_3d = Viewport.MSAA_4X; add_child(vitrine); var c := Camera3D.new(); c.projection = Camera3D.PROJECTION_ORTHOGONAL; c.size = 2.3; c.cull_mask = 0x7ffff; vitrine.add_child(c); c.position = Vector3(0, 3., 2.6); c.rotation.x = -.857; var l := DirectionalLight3D.new(); l.rotation = Vector3(-.9, .6, 0); vitrine.add_child(l)
		stueck = MeshInstance3D.new(); stueck.material_override = Koerper.material(); gelenk.add_child(stueck); vitrine.add_child(gelenk); scheibe.material = Bilder.stoff("waffenbild"); scheibe.mouse_filter = MOUSE_FILTER_IGNORE; add_child(scheibe); scheibe.draw.connect(func() -> void: scheibe.draw_texture_rect(vitrine.get_texture(), Rect2(Vector2.ZERO, scheibe.size), false))
	if steht != k: steht = k; var n := Fund.netz(k); stueck.mesh = Modell.netz(n, Modell.lade(n)); var a := stueck.mesh.get_aabb(); var s := 1.75 / a.size.length() * 1.15; stueck.scale = Vector3.ONE * s; stueck.position = -(a.position + a.size * .5) * s; stueck.set_instance_shader_parameter("akzent", Fund.farbe(k)); stueck.set_instance_shader_parameter("glut", Vector3(1., .74, .3))
	gelenk.rotation.y = .5 * sin(t * .8); vitrine.render_target_update_mode = SubViewport.UPDATE_ONCE; scheibe.position = o - Vector2(g, g) * .5; scheibe.size = Vector2(g, g); scheibe.visible = true; scheibe.queue_redraw()
# Was den Leuten im Studio fehlt, wem es gehoert und wo es zuletzt war
func _funde(a: float) -> void:
	var K: Array = Fund.ALLE.keys()
	for i in K.size():
		var F: Array = Fund.ALLE[K[i]]; var s := int(Fund.stand.get(K[i], 0)); var r := _fzeile(i); r.position.x -= (1. - a) * 700.; var an := i == fund; var c := SCHWARZ if an else HELL; if an: Bilder.kasten(self, r, HELL, 4., ROT, .16)
		else: draw_rect(r, Color(.11, .11, .11))
		var L: Array = Stimmen.LEUTE[F[1]]; _glyph(L[5], r.position + Vector2(42., 35.), 48., L[2] if s > 0 else Color(.4, .4, .4)); _s(laut, r.position + Vector2(84., 33.), (str(F[0]) if s > 0 else "Something of %s's" % L[0]).to_upper(), 26, c); _s(wort, r.position + Vector2(84., 58.), ["somewhere in %s" % Fund.ORTE[F[2]], "in your sleeve. Take it to %s" % L[0], "returned to %s" % L[0]][s], 21, [c if an else Color(.62, .61, .59), ROT if an else Color(1., .72, .25), c if an else Color(.5, .85, .7)][s])
	var k: String = K[fund]; var F: Array = Fund.ALLE[k]; var s := int(Fund.stand.get(k, 0)); var L: Array = Stimmen.LEUTE[F[1]]; var P := Rect2(size.x * .42 + 150. + (1. - a) * 900., 150., size.x * .58 - 230., size.y - 260.); Bilder.kasten(self, P, HELL, 6., ROT, .05); var br := P.size.x - 110.; var o := P.position + Vector2(55., 0.)
	if s > 0: _stell_aus(k, P.get_center() - Vector2(0., 165.), 330.)
	else: draw_texture_rect_region(Bilder.hol("zeichen"), Rect2(P.get_center() - Vector2(110., 270.), Vector2(220., 220.)), Rect2((int(L[5]) % 4) * 256, (int(L[5]) / 4) * 256, 256, 256), Color(.72, .71, .69))
	_s(laut, Vector2(o.x, P.get_center().y + 50.), (str(F[0]) if s > 0 else "Not found yet").to_upper(), 42, SCHWARZ, HORIZONTAL_ALIGNMENT_CENTER, br)
	draw_multiline_string(wort, Vector2(o.x, P.get_center().y + 104.), Deutsch.t(F[3] if s > 0 else "%s is missing something. When a room in %s falls quiet, look for a golden sign on the ground." % [L[0], Fund.ORTE[F[2]]]), HORIZONTAL_ALIGNMENT_CENTER, br, 27, 3, Color(.16, .16, .16)); if s == 2: draw_rect(Rect2(P.get_center().x - 60., P.get_center().y + 190., 120., 3.), ROT); draw_multiline_string(wort, Vector2(o.x, P.get_center().y + 238.), Deutsch.t(F[6]), HORIZONTAL_ALIGNMENT_CENTER, br, 27, 3, SCHWARZ)

# ---- Das vierte Blatt: alle Laeufe zusammen
func _kasten(x: float, y: float, b: float, h: float, s: String, a: float) -> Vector2: Bilder.kasten(self, Rect2(x + (1. - a) * 500., y, b, h), HELL, 5., ROT, .04); _s(laut, Vector2(x + 30. + (1. - a) * 500., y + 48.), s, 30, SCHWARZ); return Vector2(x + 30. + (1. - a) * 500., y + 78.)
func _balken(o: Vector2, b: float, teil: float, s: String, w: String, f: Color, zeichen := -1) -> void:
	var x := o.x + (44. if zeichen >= 0 else 0.); if zeichen >= 0: _glyph(zeichen, Vector2(o.x + 16., o.y + 15.), 32., HELL)
	var gr := 23; while gr > 15 and wort.get_string_size(Deutsch.t(s), HORIZONTAL_ALIGNMENT_LEFT, -1, gr).x > b - (x - o.x) - 92.: gr -= 1
	_s(wort, Vector2(x, o.y + 17.), s, gr, SCHWARZ); _s(laut, Vector2(o.x, o.y + 18.), w, 24, SCHWARZ, HORIZONTAL_ALIGNMENT_RIGHT, b); draw_rect(Rect2(x, o.y + 26., b - (x - o.x), 7.), Color(SCHWARZ, .12)); draw_rect(Rect2(x, o.y + 26., (b - (x - o.x)) * clampf(teil, 0., 1.) * clampf(t * 2.4, 0., 1.), 7.), f)
func _gross_(s: String) -> String: return s.left(1).to_upper() + s.substr(1)
func _zahlen(a: float) -> void:
	var S := Statistik; var B := (size.x - 192. - 48.) / 3.; var X := [96., 96. + B + 24., 96. + 2. * (B + 24.)]; var b := B - 60.; var oben := 152.; var hoch := size.y - 262. - 262.
	var T := S.reihe(S.tode, 6); var H := S.reihe(S.treffer, 6); var o := _kasten(X[0], oben, B, hoch, "WHAT ENDS YOUR RUNS", a); var je := (hoch - 100.) / 6.
	for i in T.size(): _balken(o + Vector2(0., i * je), b, float(T[i][1]) / T[0][1], _gross_(T[i][0]), str(T[i][1]), ROT)
	if T.is_empty(): _s(wort, o + Vector2(0., 22.), "Nobody yet.", 24, GRAU)
	o = _kasten(X[1], oben, B, hoch, "WHAT CUTS YOU MOST", a); for i in H.size(): _balken(o + Vector2(0., i * je), b, float(H[i][1]) / H[0][1], _gross_(H[i][0]), str(H[i][1]), SCHWARZ)
	if H.is_empty(): _s(wort, o + Vector2(0., 22.), "Counted from now on.", 24, GRAU)
	o = _kasten(X[2], oben, B, hoch, "GIFTS YOU REACH FOR", a); var L := S.lieblinge(4); var V := S.lieblinge(2, true); var i_ := 0
	for g: Array in L: _balken(o + Vector2(0., i_ * je), b, g[1], Lauf.GABEN[g[0]][1], "%d of %d" % [g[2], g[3]], Rolle.ton(Lauf.GABEN[g[0]][0]), Lauf.bild(g[0])); i_ += 1
	if not V.is_empty(): _s(laut, o + Vector2(0., i_ * je + 20.), "AND WALK PAST", 24, GRAU); o.y += 34.
	for g: Array in V: _balken(o + Vector2(0., i_ * je), b, g[1], Lauf.GABEN[g[0]][1], "%d of %d" % [g[2], g[3]], GRAU, Lauf.bild(g[0])); i_ += 1
	if L.is_empty() and V.is_empty(): _s(wort, o + Vector2(0., 22.), "Counted from now on.", 24, GRAU)
	# Unten: wo es endet, womit, und ein Satz dazu
	var u := oben + hoch + 24.; var hu := 238.; var B2 := B * 2. + 24.; o = _kasten(X[0], u, B2, hu, "WHERE IT ENDS", a); var m := 1; for w in S.raeume: m = maxi(m, w)
	var n := Statistik.RAUMZAHL - 1; var br := (B2 - 60.) / n
	for i in n:
		var w := S.raeume[i]; var h := 92. * w / m * clampf(t * 2.4, 0., 1.); var q := Vector2(o.x + i * br, u + hu - 44.); draw_rect(Rect2(q.x + 4., q.y - 2., br - 8., 2.), Color(SCHWARZ, .3)); draw_rect(Rect2(q.x + 4., q.y - h, br - 8., h), ROT if w == m and w > 0 else SCHWARZ)
		_s(wort, q + Vector2(0., 26.), str(i + 1), 19, GRAU, HORIZONTAL_ALIGNMENT_CENTER, br); if w > 0: _s(laut, q + Vector2(0., -h - 8.), str(w), 21, SCHWARZ, HORIZONTAL_ALIGNMENT_CENTER, br)
	_s(wort, Vector2(o.x, u + 48.), Deutsch.t("%d of %d won, %s on the road") % [S.siege, S.laeufe, Endseite.uhr(S.zeit)], 23, GRAU, HORIZONTAL_ALIGNMENT_RIGHT, B2 - 60.)
	o = _kasten(X[2], u, B, hu, "THE INKSTONE'S ADVICE", a); draw_multiline_string(wort, o + Vector2(0., 24.), Deutsch.t(S.rat()), HORIZONTAL_ALIGNMENT_LEFT, b, 25, 5, SCHWARZ)
