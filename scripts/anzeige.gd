class_name Anzeige extends CanvasLayer
static var VERSTECKT := Input.MOUSE_MODE_HIDDEN if OS.has_feature("web") else Input.MOUSE_MODE_CONFINED_HIDDEN      # Browser koennen die Maus nicht im Fenster halten
var sp: Spiel; var blatt := Control.new(); var tusche: ShaderMaterial; var bl: ColorRect; var tropfen_: Array[ColorRect] = []; var nach := 1.; var kT := 9.; var kZahl := 0; var kWeg := 0.; var eT := -1.; var hinweis := 1.; var m := Menue.new(); var schrift: Font; var dreh := 0.; var wahl := Wahl.new(); var ende_ := Endseite.new(); var rahmen: Array[ColorRect] = []; var wisch := ColorRect.new(); var schilder := Control.new(); var titelseite := Titel.new(); var einbl := Einblendung.new()

func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS; schrift = Bilder.schrift("wort")
	tusche = Bilder.stoff("tusche2d", 0, {"rausch": Bilder.hol("rausch")}); blatt.set_anchors_preset(Control.PRESET_FULL_RECT); blatt.mouse_filter = Control.MOUSE_FILTER_IGNORE; blatt.material = tusche; blatt.draw.connect(_male); add_child(einbl); wahl.sp = sp; wahl.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); add_child(wahl); schilder.set_anchors_preset(Control.PRESET_FULL_RECT); schilder.mouse_filter = Control.MOUSE_FILTER_IGNORE; schilder.draw.connect(_schilder); add_child(schilder); add_child(blatt); ende_.sp = sp; ende_.z_index = 5; add_child(ende_)
	for x: Array in [[Rect2(30, 22, 530, 100), .62], [Rect2(40, 88, 350, 52), .33]]: rahmen.append(_balken(x[0], x[1])); (rahmen.back().material as ShaderMaterial).set_shader_parameter("farbton", Vector3(.95, .945, .935))
	bl = _balken(Rect2(54, 44, 470, 58), .1); for i in 5: tropfen_.append(_balken(Rect2(64 + i * 104, 100, 96, 30), .3 + i * .23))
	wisch.set_anchors_preset(Control.PRESET_FULL_RECT); wisch.mouse_filter = Control.MOUSE_FILTER_IGNORE; wisch.visible = false; wisch.material = Bilder.stoff("wische", 0, {"rausch": Bilder.hol("rausch"), "pinsel": Bilder.hol("pinsel")}); var cw := CanvasLayer.new(); cw.layer = 4; add_child(cw); cw.add_child(wisch); var ct := CanvasLayer.new(); ct.layer = 2; add_child(ct); titelseite.sp = sp; ct.add_child(titelseite); _menue_bau()
func _balken(r: Rect2, saat: float) -> ColorRect: var c := ColorRect.new(); c.position = r.position; c.size = r.size; c.mouse_filter = Control.MOUSE_FILTER_IGNORE; c.material = Bilder.stoff("balken", 0, {"pinsel": Bilder.hol("pinsel"), "saat": saat}); add_child(c); return c

# Banner quer ueber die Seite: Boss (gross, gold) und Raumname (kleiner, Farbe des Schauplatzes)
var bT := 99.; var bName := ""; var bZeile := ""; var bTon := Color.WHITE; var bG := 118; var bVor := ""
func boss(name: String, zeile: String) -> void: bT = 0.; bName = name; bZeile = zeile; bTon = Color(1., .68, .16); bG = 118; bVor = ""
func _banner(gr: Vector2) -> void:
	var dauer := 2.1 if bG > 100 else 2.4; var ein := 1. - (1. - clampf((bT - .12) / .16, 0., 1.)) ** 3; var aus := smoothstep(dauer, dauer + .25, bT); var f := Bilder.schrift("laut"); var b := f.get_string_size(bName, HORIZONTAL_ALIGNMENT_LEFT, -1, bG).x; var x := lerpf(-b - 300., 150., ein) + bT * 26. - aus * (b + 700.); var m := bG / 118.; var y := gr.y * (.7 if bG > 100 else .73); var schwarz := Color(.03, .03, .03); var hell := Color(.96, .955, .945)
	Bilder.kasten(schilder, Rect2(x - 260., y + 22. * m, b + 420. * m + 60., 26. * m), bTon, 0., bTon, .5); Bilder.kasten(schilder, Rect2(x - 200., y - 108. * m, b + 170. + 120. * m, 134. * m), schwarz, 7., hell, .5); schilder.draw_string(f, Vector2(x, y), bName, HORIZONTAL_ALIGNMENT_LEFT, -1, bG, hell); var g := Bilder.schrift("wort"); var w := g.get_string_size(bZeile, HORIZONTAL_ALIGNMENT_LEFT, -1, 30).x; Bilder.kasten(schilder, Rect2(x + 30., y + 38. * m, w + 50., 46), hell, 4., schwarz); schilder.draw_string(g, Vector2(x + 54., y + 38. * m + 33.), bZeile, HORIZONTAL_ALIGNMENT_LEFT, -1, 30, schwarz)
	if bVor != "": var v := f.get_string_size(bVor, HORIZONTAL_ALIGNMENT_LEFT, -1, 28).x; Bilder.kasten(schilder, Rect2(x + 8., y - 108. * m - 32., v + 36., 40.), Color(.8, .02, .04), 4., hell, .5); schilder.draw_string(f, Vector2(x + 26., y - 108. * m - 2.), bVor, HORIZONTAL_ALIGNMENT_LEFT, -1, 28, hell)
func neu() -> void: bT = 99.; wahl.zu(); einbl.leere(); eT = -1; kT = 9; hinweis = 1.; nach = 1.
func kombo_an() -> void: kT = 0; dreh = randf_range(-.05, .05)
func raum(n: int, name: String, zeile := "", ton := Color.WHITE) -> void: bT = 0.; bName = name.to_upper(); bZeile = zeile; bTon = ton; bG = 84; bVor = "ROOM %d OF %d" % [n, Lauf.LAENGE]
# Reihe aus Tastenkappen mit Erklaerung auf dunklem Grund, mittig um o
func tasten(c: Control, L: Array, o: Vector2, a := 1.) -> void:
	if a <= .01 or L.is_empty(): return
	var f := Bilder.schrift("wort"); var g := 25; var br := 0.; var W: Array[float] = []; var V: Array[float] = []; var schwarz := Color(.03, .03, .03, a); var hell := Color(.96, .955, .945, a)
	for x: Array in L: var w := maxf(38., f.get_string_size(x[0], HORIZONTAL_ALIGNMENT_LEFT, -1, g).x + 24.); var v := f.get_string_size(x[1], HORIZONTAL_ALIGNMENT_LEFT, -1, g).x; W.append(w); V.append(v); br += w + v + 50.
	br -= 38.; var x0 := o.x - br * .5; Bilder.kasten(c, Rect2(x0 - 30., o.y - 31., br + 60., 62.), Color(schwarz, .9 * a), 3., hell, .3)
	for i in L.size():
		var s: String = L[i][0]; var r_ := Rect2(x0, o.y - 19., W[i], 38.); var ton: Color = PAD.get(s, hell) if sp.stick else hell; ton.a = a
		Bilder.kasten(c, r_, ton, 0., ton, .12); Bilder.kasten(c, Rect2(r_.position + Vector2(0, 33), Vector2(W[i], 5)), Color(ton.darkened(.35), a), 0., ton, .12); c.draw_string(f, Vector2(x0, o.y + 8.), s, HORIZONTAL_ALIGNMENT_CENTER, W[i], g, schwarz); c.draw_string(f, Vector2(x0 + W[i] + 12., o.y + 9.), L[i][1], HORIZONTAL_ALIGNMENT_LEFT, -1, g, hell); x0 += W[i] + V[i] + 50.
const PAD := {"A": Color(.45, .8, .35), "B": Color(.92, .35, .3), "X": Color(.4, .65, .95), "Y": Color(.98, .8, .25), "Cross": Color(.5, .68, .98), "Circle": Color(.95, .42, .4), "Square": Color(.95, .6, .82), "Triangle": Color(.4, .85, .68)}
const PSN := {"A": "Cross", "B": "Circle", "X": "Square", "Y": "Triangle", "LB": "L1", "Start": "Options"}
func pad(s: String) -> String: return PSN.get(s, s) if sp.ps else s
# Tusche laeuft uebers Blatt, dahinter wechselt der Raum
func wische(f: Callable) -> void:
	wisch.visible = true; var w := func(x: float) -> void: (wisch.material as ShaderMaterial).set_shader_parameter("t", x)
	var t := create_tween().set_ignore_time_scale(); t.tween_method(w, 0., 1., .5); t.tween_callback(f); t.tween_interval(.12); t.tween_method(w, 1., 2., .65); t.tween_callback(func() -> void: wisch.visible = false)
func _schilder() -> void:
	if sp.kamF * 1.6 < .6 or sp.kamSoll < .5: _flaschen(Color(.03, .03, .03), Color(.96, .955, .945)); _gross(schilder.size)
	if bT < 2.8: _banner(schilder.size)
	tasten(schilder, zeilen, Vector2(schilder.size.x * .5, schilder.size.y - 62.), zeilA)
	if sp.lauf.phase != Lauf.TORE: return
	for t in sp.lauf.tore:
		var p := sp.kam.unproject_position((t["o"] as Vector3) + Vector3(0, -.05, .55)); var S: Array = Lauf.SCHILD.get(t["art"], ["", ""]); var f := Bilder.schrift("laut"); var u := clampf(float(t["t"]) * 2.5 - .8, 0., 1.); if u <= 0.: continue
		var nah := 1. - smoothstep(1.5, 4., sp.ninja.global_position.distance_to(t["o"])); var g := int(40 + 6 * nah); var b := f.get_string_size(S[0], HORIZONTAL_ALIGNMENT_LEFT, -1, g).x; var b2 := schrift.get_string_size(S[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x; p.x = clampf(p.x, 230., schilder.size.x - 230.); p.y = maxf(p.y, 190.); var heikel: bool = t["art"] in [Lauf.ONI, Lauf.KOENIG, Lauf.KRANICH]
		Bilder.kasten(schilder, Rect2(p.x - (b * .5 + 22.) * u, p.y - 30., (b + 44.) * u, 54.), Color(.8, .02, .04) if heikel else Color(.03, .03, .03), 4., Color(.96, .955, .945)); if u < 1.: continue
		schilder.draw_string(f, Vector2(p.x - b * .5, p.y + g * .36 - 3.), S[0], HORIZONTAL_ALIGNMENT_LEFT, -1, g, Color(.96, .955, .945)); Bilder.kasten(schilder, Rect2(p.x - b2 * .5 - 16., p.y + 30., b2 + 32., 36.), Color(.96, .955, .945), 3., Color(.03, .03, .03)); schilder.draw_string(schrift, Vector2(p.x - b2 * .5, p.y + 56.), S[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color(.05, .05, .05))
# Der Weg durch den Lauf, oben rechts
func _weg(gr: Vector2, schwarz: Color, hell: Color) -> void:
	var L := sp.lauf
	for i in Lauf.LAENGE:
		var o := Vector2(gr.x - 62 - (Lauf.LAENGE - 1 - i) * 62, 66); var jetzt := i == L.stufe - 1
		if i < L.stufe:
			var nr: int = L.route[i] if L.route[i] > 0 else 0; var g := 62. if jetzt else 44.; if jetzt: _klecks(i % 4, o, Vector2(150, 140), schwarz)
			for d in 8: _glyph(nr, o + Vector2.from_angle(d * TAU / 8.) * 3., g, schwarz if jetzt else hell)
			_glyph(nr, o, g, hell if jetzt else schwarz)
		elif i == Lauf.LAENGE - 1: for d in 8: _glyph(Lauf.KOENIG, o + Vector2.from_angle(d * TAU / 8.) * 3., 44, hell)
		if i == Lauf.LAENGE - 1 and i >= L.stufe: _glyph(Lauf.KOENIG, o, 44, Color(.45, .45, .45))
		elif i == Lauf.MITTE - 1 and i >= L.stufe:
			for d in 8: _glyph(Lauf.KRANICH, o + Vector2.from_angle(d * TAU / 8.) * 3., 40, hell)
			_glyph(Lauf.KRANICH, o, 40, Color(.45, .45, .45))
		elif i >= L.stufe: blatt.draw_circle(o, 11., hell); blatt.draw_circle(o, 7., Color(.3, .3, .3))
var kann := {}      # was der Spieler in dieser Sitzung schon gemacht hat
func gelernt(w: String) -> void: kann[w] = int(kann.get(w, 0)) + 1
var zeilen: Array = []; var zeilA := 0.; const ART := {"hieb": ["Left mouse", "X"], "wache": ["Right mouse", "LB"], "sprung": ["Space", "A"], "iai": ["E", "Y"], "trank": ["R", "D-pad up"], "laufen": ["WASD", "Stick"]}
func _t(a: String, s: String) -> Array: return [pad(ART[a][1]) if sp.stick else ART[a][0], s]
func _lehre() -> Array:
	for g in sp.gegner:
		if not is_instance_valid(g): continue
		if int(kann.get("finisher", 0)) < 2 and g.zustand == Samurai.OFFEN: return [_t("hieb", "finish them")]
		if g.zustand in [Samurai.AUS, Samurai.SCHLAG]:
			if g is Krieger and (g as Krieger).schildDa and int(kann.get("schild", 0)) < 200: gelernt("schild"); return [_t("iai", "shields only guard the front: seal through")]
			if g is Krieger and g.schlagart == "pfeil" and int(kann.get("pfeil", 0)) < 2: return [_t("wache", "deflect the arrow and it flies back")]
			if g.gefaehrlich(): var was := "stich" if g.schlagart in ["stich", "stoss"] else "feger"; if int(kann.get(was, 0)) < 240: gelernt(was); return [_t("sprung", "gold cannot be blocked: dash")]
			elif int(kann.get("parade", 0)) < 4: return [_t("wache", "when the light reaches the tip: deflect")]
	if sp.ninja.tinte >= 1. and int(kann.get("siegel", 0)) < 3 and sp.ninja.paraden > 0: return [_t("iai", "dash through and plant a seal")]
	if sp.ninja.leben <= 2 and sp.ninja.flaschen > 0 and int(kann.get("trank", 0)) < 2: return [_t("trank", "drink")]
	return []
func ende() -> void: eT = 0

static func zahl(n: int) -> Array[int]:
	var r: Array[int] = []; n = mini(n, 999)
	if n >= 100: if n >= 200: r.append(n / 100 - 1)
	if n >= 100: r.append(10); n %= 100
	if n >= 10: if n >= 20: r.append(n / 10 - 1)
	if n >= 10: r.append(9); n %= 10
	if n > 0: r.append(n - 1)
	return r

func _glyph(i: int, o: Vector2, g: float, c: Color) -> void: blatt.draw_texture_rect_region(Bilder.hol("zeichen"), Rect2(o - Vector2(g, g) * .5, Vector2(g, g)), Rect2((i % 4) * 256, (i / 4) * 256, 256, 256), c)
func _klecks(i: int, o: Vector2, g: Vector2, c: Color, w := 0.) -> void: blatt.draw_set_transform(o, w); blatt.draw_texture_rect_region(Bilder.hol("spritzer"), Rect2(-g * .5, g), Rect2((i % 4) * 512, (i / 4) * 512, 512, 512), c); blatt.draw_set_transform(Vector2.ZERO)

var blink := 0.
func ladung() -> void: blink = 1.
# Kuerbisflaschen unter dem Tuschebalken, leere sind hohl
func _flaschen(schwarz: Color, hell: Color) -> void:
	for i in sp.ninja.maxFlaschen:
		var o := Vector2(82 + i * 40, 168); var voll := i < sp.ninja.flaschen
		for x: Array in [[4., hell], [0., schwarz], [-3.5, hell]]:
			if x[0] < 0. and voll: continue
			var d: float = x[0]; schilder.draw_circle(o + Vector2(0, 8), 13. + d, x[1]); schilder.draw_circle(o + Vector2(0, -9), 8.5 + d, x[1]); if d >= 0.: schilder.draw_rect(Rect2(o + Vector2(-3 - d, -23 - d), Vector2(6 + d * 2., 9 + d)), x[1])
# Leiste fuer Gegner mit Rang: Name, Leben, Haltung und offene Vollstreckungen
func _gross(gr: Vector2) -> void:
	for g in sp.gegner:
		if not is_instance_valid(g) or g.rang == 0 or not (g.lebt() or g.zustand == Samurai.FINAL or (g.zustand == Samurai.EIGEN and g.zeigt)): continue
		var f := Bilder.schrift("laut"); var s := g.titel; var o := Vector2(gr.x * .5 - 330., 74. if g.boss else gr.y - 150.); var schwarz := Color(.03, .03, .03); var hell := Color(.96, .955, .945); var b := f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 27).x
		Bilder.kasten(schilder, Rect2(o + Vector2(-10, -44), Vector2(b + 34, 36)), schwarz, 4., hell); schilder.draw_string(f, o + Vector2(8, -16), s, HORIZONTAL_ALIGNMENT_LEFT, -1, 27, hell)
		for i in g.punkteMax: Bilder.raute(schilder, o + Vector2(b + 52 + i * 34, -26), 14., i < g.punkte, schwarz, hell)
		Bilder.kasten(schilder, Rect2(o, Vector2(660, 20)), schwarz, 4., hell); Bilder.kasten(schilder, Rect2(o + Vector2(4, 4), Vector2(maxf(1., 652. * g.leben / g.lebenMax), 12)), hell); var iw := 652. * g.innen / g.lebenMax; if iw > 1.: Bilder.kasten(schilder, Rect2(o + Vector2(4. + 652. * g.leben / g.lebenMax - iw, 4), Vector2(iw, 12)), Color(.05, .72, .5))
		return

func _male() -> void:
	var gr := blatt.size; var schwarz := Color(.02, .02, .02); var hell := Color(.96, .955, .94); var rot := Color(.83, .02, .04)
	if kWeg > 0. and kZahl > 1:
		var zz := zahl(kZahl); var st := 1. + .55 * exp(-kT * 17.); var a := kWeg; var g := 84.; var n := zz.size() + 1.3; var o := Vector2(60, 268); blatt.draw_set_transform(o, dreh - .05, Vector2(st, st)); var L := n * g * .84 + 60
		blatt.draw_set_transform(Vector2.ZERO)
		_klecks(4 + kZahl % 4, o + Vector2(L * .42, 0), Vector2(L * 1.5, 210), Color(schwarz, a)); _klecks(5, o + Vector2(L * .3, 6), Vector2(L * 1.3, 180), Color(schwarz, a)); blatt.draw_set_transform(o, dreh - .05, Vector2(st, st)); var x := 28.
		for i in zz.size(): for d in 8: _glyph(zz[i], Vector2(x + i * g * .84, 0) + Vector2.from_angle(d * TAU / 8.) * 5., g, Color(schwarz, a))
		for i in zz.size(): _glyph(zz[i], Vector2(x + i * g * .84, 0), g, Color(hell if kZahl < 10 else rot, a))
		x += zz.size() * g * .84 - 8.; for i in 2: for d in 8: _glyph([14, 12][i], Vector2(x + i * 44, 11) + Vector2.from_angle(d * TAU / 8.) * 4., 48, Color(schwarz, a))
		for i in 2: _glyph([14, 12][i], Vector2(x + i * 44, 11), 48, Color(hell, a))
		blatt.draw_set_transform(Vector2.ZERO)
	if sp.lauf.stufe > 0: _weg(gr, schwarz, hell)
	var kunst := sp.lauf.siegelart()      # welches Siegel er traegt, hinter den Tuschestrichen
	if kunst != "": var o := Vector2(104. + 104. * sp.ninja.maxTinte, 116.); var nr: int = Lauf.GABEN[kunst][4]; blatt.draw_circle(o, 27., hell); blatt.draw_circle(o, 23., schwarz); _glyph(nr, o, 34., Color(.1, .85, .6))
	if Input.mouse_mode == VERSTECKT and not sp.stick: var p := blatt.get_local_mouse_position(); _klecks(2, p, Vector2(64, 64), Color(schwarz, 1)); blatt.draw_circle(p, 3., hell)

func _process(dt: float) -> void:
	var e := dt / maxf(Engine.time_scale, .001); if not get_tree().paused: einbl.lauf(e); kT += e; bT += e; if eT >= 0: eT += e
	if wahl.offen: kWeg = maxf(0., kWeg - e * 6.)      # die Karten haben Vorrang
	elif sp.kombo > 0: kZahl = sp.kombo; kWeg = 1.
	else: kWeg = maxf(0., kWeg - e * 1.8)
	var N_ := sp.ninja; var mb := N_.maxLeben / 5.; bl.size.x = 470. * mb; rahmen[0].size.x = 470. * mb + 60.; rahmen[1].size.x = 38. + 104. * N_.maxTinte; schilder.queue_redraw(); var w := float(N_.leben) / N_.maxLeben; nach = move_toward(nach, w, e * .35) if nach > w else w; var bm := bl.material as ShaderMaterial; bm.set_shader_parameter("wert", w); bm.set_shader_parameter("nach", nach); bm.set_shader_parameter("innen", N_.innen / N_.maxLeben)
	for i in 5: tropfen_[i].visible = i < int(N_.maxTinte + .1); var v := clampf(sp.ninja.tinte - i, 0, 1); var t := tropfen_[i].material as ShaderMaterial; t.set_shader_parameter("wert", v); t.set_shader_parameter("nach", v); t.set_shader_parameter("farbton", Vector3(.0, .62, .42) if v >= 1. else Vector3.ONE * .3); tropfen_[i].scale = Vector2.ONE * (1. + .5 * blink * (1. if v >= 1. else 0.)); blink = maxf(0., blink - e * .7)
	if sp.getoetet_n > 3 or sp.lauf.zeit > 25.: hinweis = maxf(0, hinweis - e * .5)
	var neu_: Array = []; var za := 1.
	if eT >= 0. or sp.lauf.phase in [Lauf.WAHL, Lauf.WECHSEL]: za = 0.      # die Kartenwahl bringt ihren Hinweis selbst mit
	elif sp.lauf.phase == Lauf.TORE: neu_ = [_t("laufen", "walk through a gate")]
	else:
		neu_ = _lehre(); if neu_.is_empty() and hinweis > 0.: neu_ = [_t("laufen", "move"), _t("hieb", "strike"), _t("wache", "guard"), _t("sprung", "dash"), _t("iai", "seal"), _t("trank", "drink")]; za = hinweis
	if neu_.is_empty(): za = 0.
	elif zeilA < .05 or neu_.size() == zeilen.size(): zeilen = neu_
	else: za = 0.
	zeilA = move_toward(zeilA, za, e * 7.); ende_.lauf(eT)
	if get_tree().paused: sp.klang.dumpf = 1.
	if not sp.pruefung: var soll := Input.MOUSE_MODE_VISIBLE if m.visible or sp.titelbild else VERSTECKT; if Input.mouse_mode != soll: Input.mouse_mode = soll
	var still := 1. - clampf(sp.kamF * 1.6, 0., 1.) if sp.kamSoll > .5 else 1.; if eT > Endseite.AB: still = 0.
	blatt.self_modulate.a = still; bl.visible = still > .4
	for c in rahmen: c.visible = still > .4
	for c in tropfen_: c.visible = c.visible and still > .4
	zeilA *= 1. if still * (1. - sp.blick) > .5 else 0.; blatt.queue_redraw()

func _menue_bau() -> void:
	var schalter := func(k: String) -> Callable: return func(_d := 0) -> void: Einst.setze(sp, k, not Einst.w[k])
	var regler := func(k: String) -> Callable: return func(d: int) -> void: Einst.setze(sp, k, clampi(int(Einst.w[k]) + d, 0, 10))
	var rund := func(k: String) -> Callable: return func() -> void: Einst.setze(sp, k, (int(Einst.w[k]) + 1) % 11)
	var zahl_ := func(k: String) -> Callable: return func() -> int: return int(Einst.w[k])
	var wort := func(k: String, ja: String, nein: String) -> Callable: return func() -> String: return ja if Einst.w[k] else nein
	m.sp = sp; m.seiten = {"pause": [["Resume", func() -> void: menue(false)], ["New run", func() -> void: menue(false); sp.neu()], ["Settings", func() -> void: m.zeige("einst")], ["Title screen", func() -> void: menue(false); wische(sp.zum_titel)], ["Quit", func() -> void: get_tree().quit()]],
		"einst": [["Music", rund.call("musik"), zahl_.call("musik"), regler.call("musik"), "Drums, flute and strings."], ["Effects", rund.call("effekte"), zahl_.call("effekte"), regler.call("effekte"), "Steel, steps and everything wet."], ["Screen shake", rund.call("wackeln"), zahl_.call("wackeln"), regler.call("wackeln"), "How hard the page shakes when a blow lands."],
			["Flashes", schalter.call("blitze"), wort.call("blitze", "on", "off"), schalter.call("blitze"), "Inverted frames on heavy blows. Turn off if flicker bothers you."], ["Motion", schalter.call("bewegung"), wort.call("bewegung", "captured", "hand-made"), schalter.call("bewegung"), "Motion capture, or the poses drawn by hand."], ["Paper", schalter.call("pergament"), wort.call("pergament", "parchment", "white"), schalter.call("pergament"), "The sheet everything is drawn on."], ["Fullscreen", schalter.call("voll"), wort.call("voll", "on", "off"), schalter.call("voll"), "Fill the screen or play in a window."], ["Back", _zurueck, Callable(), Callable(), "Back to where you were."]]}
	if OS.has_feature("web"):      # Quit gibt es im Browser nicht, dafuer die Freigabe fuer PS5-Controller, siehe web/quelle/ps5.js
		(m.seiten["pause"] as Array).pop_back(); (m.seiten["einst"] as Array).insert(7, ["PS5 controller", func() -> void: JavaScriptBridge.eval("window.PS5()"), func() -> String: return "connect", Callable(), "If yours does not respond over Bluetooth. Chrome and Edge only."])
	var c := CanvasLayer.new(); c.layer = 5; add_child(c); c.add_child(m)
func _zurueck() -> void:
	if sp.titelbild: menue(false)
	else: m.zeige("pause", 2)
# Solange die Menueseite offen ist, verschwindet die uebrige Anzeige, damit das angehaltene Bild sauber ist
func menue(auf: bool, blatt_ := "pause") -> void:
	if auf: Einst.abgleich()
	get_tree().paused = auf; visible = not auf and not sp.titelbild; titelseite.visible = not auf and titelseite.offen; m.visible = auf; if auf: m.auf(blatt_); sp.klang.spiel("zieh", Vector3.ZERO, -9.)
func _input(e: InputEvent) -> void:
	sp.geraet(e); if not m.visible: return
	if e is InputEventJoypadButton and e.is_pressed() and (e as InputEventJoypadButton).button_index in [JOY_BUTTON_A, JOY_BUTTON_X]:      # Godots Bestaetigen kennt von sich aus keine Controllertaste
		get_viewport().set_input_as_handled(); m.bestaetige(); return
	var weg: bool = e.is_action_pressed("pause") or (e is InputEventJoypadButton and e.is_pressed() and (e as InputEventJoypadButton).button_index == JOY_BUTTON_B)
	if weg:
		get_viewport().set_input_as_handled()
		if m.seite_ == "einst": _zurueck()
		else: menue(false)
	if not weg and (e.is_action_pressed("ui_left") or e.is_action_pressed("ui_right")): if m.schiebe(-1 if e.is_action_pressed("ui_left") else 1): get_viewport().set_input_as_handled()
