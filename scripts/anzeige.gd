class_name Anzeige extends CanvasLayer
static var VERSTECKT := Input.MOUSE_MODE_HIDDEN if OS.has_feature("web") else Input.MOUSE_MODE_CONFINED_HIDDEN      # Browser koennen die Maus nicht im Fenster halten
var sp: Spiel; var blatt := Control.new(); var tusche: ShaderMaterial; var bl: ColorRect; var tropfen_: Array[ColorRect] = []; var nach := 1.; var kT := 9.; var kZahl := 0; var kWeg := 0.; var eT := -1.; var hinweis := 1.; var m := Menue.new(); var schrift: Font; var dreh := 0.; var wahl := Wahl.new(); var ende_ := Endseite.new(); var rahmen: Array[ColorRect] = []; var wisch := ColorRect.new(); var schilder := Control.new(); var titelseite := Titel.new(); var einbl := Einblendung.new(); var foto := Foto.new()

func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS; schrift = Bilder.schrift("wort")
	tusche = Bilder.stoff("tusche2d", 0, {"rausch": Bilder.hol("rausch")}); blatt.set_anchors_preset(Control.PRESET_FULL_RECT); blatt.mouse_filter = Control.MOUSE_FILTER_IGNORE; blatt.material = tusche; blatt.draw.connect(_male); add_child(einbl); wahl.sp = sp; wahl.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); add_child(wahl); schilder.set_anchors_preset(Control.PRESET_FULL_RECT); schilder.mouse_filter = Control.MOUSE_FILTER_IGNORE; schilder.draw.connect(_schilder); add_child(schilder); add_child(blatt); ende_.sp = sp; ende_.z_index = 5; add_child(ende_)
	for x: Array in [[Rect2(30, 22, 530, 100), .62], [Rect2(40, 88, 350, 52), .33]]: rahmen.append(_balken(x[0], x[1])); (rahmen.back().material as ShaderMaterial).set_shader_parameter("farbton", Vector3(.95, .945, .935))
	bl = _balken(Rect2(54, 44, 470, 58), .1); for i in 5: tropfen_.append(_balken(Rect2(64 + i * 104, 100, 96, 30), .3 + i * .23))
	zeichen_.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); zeichen_.mouse_filter = Control.MOUSE_FILTER_IGNORE; zeichen_.material = Bilder.stoff("tusche2d", 0, {"rausch": Bilder.hol("rausch")}); schilder.add_child(zeichen_); zeichen_.draw.connect(_stempelzeichen)
	wisch.set_anchors_preset(Control.PRESET_FULL_RECT); wisch.mouse_filter = Control.MOUSE_FILTER_IGNORE; wisch.visible = false; wisch.material = Bilder.stoff("wische", 0, {"rausch": Bilder.hol("rausch"), "pinsel": Bilder.hol("pinsel")}); var cw := CanvasLayer.new(); cw.layer = 4; add_child(cw); cw.add_child(wisch); var ct := CanvasLayer.new(); ct.layer = 2; add_child(ct); titelseite.sp = sp; ct.add_child(titelseite); rede.sp = sp; add_child(rede); ausklang.sp = sp; add_child(ausklang); gesicht.sp = sp; add_child(gesicht); rolle.sp = sp; add_child(rolle); chronik.sp = sp; add_child(chronik); waffen.sp = sp; add_child(waffen); kleider.sp = sp; add_child(kleider); heft.sp = sp; add_child(heft); foto.sp = sp; add_child(foto); manga.sp = sp; add_child(manga); _menue_bau()
func _balken(r: Rect2, saat: float) -> ColorRect: var c := ColorRect.new(); c.position = r.position; c.size = r.size; c.mouse_filter = Control.MOUSE_FILTER_IGNORE; c.material = Bilder.stoff("balken", 0, {"pinsel": Bilder.hol("pinsel"), "saat": saat}); add_child(c); return c

var manga := Mangaseite.new(); var rede := Gespraech.new(); var gesicht := Gesicht.new(); var ausklang := Ausklang.new(); var rolle := Rolle.new(); var chronik := Chronik.new(); var waffen := Waffenwahl.new(); var kleider := Garderobe.new(); var heft := Uebungsheft.new()
var finger := Finger.new()
# Liegt eine Seite ueber dem Spiel, zeigt sich der echte Mauszeiger: das Fadenkreuz aus Tusche laege darunter
func zeiger() -> bool: return m.visible or sp.titelbild or foto.offen or not sp.stick and (manga.offen or waffen.offen or kleider.offen or heft.offen or chronik.offen or rolle.offen or wahl.offen)
func redet() -> bool: return rede.offen or gesicht.offen or ausklang.offen or chronik.offen or waffen.offen or kleider.offen or heft.offen

# Banner quer ueber die Seite: Boss (gross, gold) und Raumname (kleiner, Farbe des Schauplatzes)
var bT := 99.; var bName := ""; var bZeile := ""; var bTon := Color.WHITE; var bG := 118; var bVor := ""
# Der Lebensbalken waechst mit dem Leben, aber nie bis an den Namen des Meisters in der Mitte
func balkenbreite() -> float: return minf(94. * sp.ninja.maxLeben, maxf(schilder.size.x * .5 - 330. - 142., 200.))
func boss(name: String, zeile: String) -> void:
	if sp.lauf.paar != null: name = sp.lauf.paar.daten()["titel"]; zeile = sp.lauf.paar.daten()["zeile"]
	bT = 0.; bName = name if sp.fassung == "" else str(Fassung.WER[sp.fassung]["titel"]); bZeile = zeile if sp.fassung == "" else str(Fassung.WER[sp.fassung]["zeile"]); bTon = Color(1., .68, .16); bG = 118; bVor = ""
func _banner(gr: Vector2) -> void:
	var dauer := 2.1 if bG > 100 else 2.4; var ein := 1. - (1. - clampf((bT - .12) / .16, 0., 1.)) ** 3; var aus := smoothstep(dauer, dauer + .25, bT); var f := Bilder.schrift("laut"); var b := f.get_string_size(Deutsch.t(bName), HORIZONTAL_ALIGNMENT_LEFT, -1, bG).x; var x := lerpf(-b - 300., 150., ein) + bT * 26. - aus * (b + 700.); var m := bG / 118.; var y := gr.y * (.7 if bG > 100 else .73); var schwarz := Color(.03, .03, .03); var hell := Color(.96, .955, .945)
	Bilder.kasten(schilder, Rect2(x - 260., y + 22. * m, b + 420. * m + 60., 26. * m), bTon, 0., bTon, .5); Bilder.kasten(schilder, Rect2(x - 200., y - 108. * m, b + 170. + 120. * m, 134. * m), schwarz, 7., hell, .5); schilder.draw_string(f, Vector2(x, y), Deutsch.t(bName), HORIZONTAL_ALIGNMENT_LEFT, -1, bG, hell); var g := Bilder.schrift("wort"); var w := g.get_string_size(Deutsch.t(bZeile), HORIZONTAL_ALIGNMENT_LEFT, -1, 30).x; Bilder.kasten(schilder, Rect2(x + 30., y + 38. * m, w + 50., 46), hell, 4., schwarz); schilder.draw_string(g, Vector2(x + 54., y + 38. * m + 33.), Deutsch.t(bZeile), HORIZONTAL_ALIGNMENT_LEFT, -1, 30, schwarz)
	if bVor != "": var v := f.get_string_size(Deutsch.t(bVor), HORIZONTAL_ALIGNMENT_LEFT, -1, 28).x; Bilder.kasten(schilder, Rect2(x + 8., y - 108. * m - 32., v + 36., 40.), Color(.8, .02, .04), 4., hell, .5); schilder.draw_string(f, Vector2(x + 26., y - 108. * m - 2.), Deutsch.t(bVor), HORIZONTAL_ALIGNMENT_LEFT, -1, 28, hell)
func neu() -> void: rede.leere(); gesicht.leere(); ausklang.leere(); bT = 99.; wahl.zu(); einbl.leere(); eT = -1; kT = 9; hinweis = 1.; nach = 1.
# Name eines besonderen Schlags, kurz unter dem Zaehler
var tkS := ""; var tkT := 9.
func technik(s: String) -> void: tkS = s.to_upper(); tkT = 0.
func _technik() -> void:
	if tkT > 1.3 or tkS == "": return
	var f := Bilder.schrift("laut"); var b := f.get_string_size(Deutsch.t(tkS), HORIZONTAL_ALIGNMENT_LEFT, -1, 28).x; var u := (1. - pow(1. - clampf(tkT / .12, 0., 1.), 3.)) * (1. - smoothstep(1.05, 1.3, tkT)); var r := Rect2(40. - (1. - u) * (b + 120.), 336., b + 44., 42.)
	Bilder.kasten(schilder, r, Color(.03, .03, .03), 4., Color(.95, .72, .2), .2); schilder.draw_string(f, r.position + Vector2(22., 31.), Deutsch.t(tkS), HORIZONTAL_ALIGNMENT_LEFT, -1, 28, Color(.96, .955, .945))
func kombo_an() -> void: kT = 0; dreh = randf_range(-.05, .05)
func raum(n: int, name: String, zeile := "", ton := Color.WHITE) -> void: bT = 0.; bName = name.to_upper(); bZeile = zeile; bTon = ton; bG = 84; bVor = {"werk": "BETWEEN RUNS", "rolle": "ROOM %d" % n, "ring": "PRACTICE", "bosse": "MASTER %d OF 3" % n}.get(sp.lauf.modus, "ROOM %d OF %d" % [n, maxi(sp.lauf.ziel(), 1)])
# Ein einzelner ruhiger Satz unten in der Mitte
var satz_ := ""; var satzT := 9.
func zeile(s: String) -> void: satz_ = s; satzT = 0.
func _satz() -> void:
	satzT += get_process_delta_time(); if satz_ == "" or satzT > 4.6: return
	var g := Bilder.schrift("wort"); var b := g.get_string_size(Deutsch.t(satz_), HORIZONTAL_ALIGNMENT_LEFT, -1, 27).x; var a := smoothstep(0., .5, satzT) * (1. - smoothstep(4., 4.6, satzT)); Bilder.kasten(schilder, Rect2(schilder.size.x * .5 - b * .5 - 28., schilder.size.y - 158., b + 56., 48.), Color(.03, .03, .03, .9 * a), 0., Color(0, 0, 0, 0), 0.); schilder.draw_string(g, Vector2(schilder.size.x * .5 - b * .5, schilder.size.y - 125.), Deutsch.t(satz_), HORIZONTAL_ALIGNMENT_LEFT, -1, 27, Color(.96, .955, .945, a))
# Kurze Nachricht rechts oben: Taten und Hinweise
var post: Array[Dictionary] = []
func meldung(titel: String, text: String, tat := false) -> void: if post.size() < 6 and not post.any(func(x: Dictionary) -> bool: return x["titel"] == titel): post.append({"titel": titel.to_upper(), "text": text, "tat": tat, "t": 0.})
func _post(gr: Vector2) -> void:
	if post.is_empty(): return
	var x := post[0]; var t: float = x["t"]; var u := (1. - pow(1. - clampf(t / .25, 0., 1.), 3.)) * (1. - smoothstep(3.1, 3.4, t)); var f := Bilder.schrift("laut"); var g := Bilder.schrift("wort"); var b := maxf(f.get_string_size(Deutsch.t(x["titel"]), HORIZONTAL_ALIGNMENT_LEFT, -1, 30).x, Knopf.satzbreite(g, x["text"], 23)) + (96. if x["tat"] else 44.)
	var o := Vector2(gr.x - 40. - b + (1. - u) * (b + 80.), 128.); var schwarz := Color(.03, .03, .03); var hell := Color(.96, .955, .945); Bilder.kasten(schilder, Rect2(o, Vector2(b, 84.)), schwarz, 5., hell, .2); var tx := o.x + 22.
	if x["tat"]: Bilder.raute(schilder, o + Vector2(42, 42), 25., true, Color(1., .68, .16), hell); schilder.draw_texture_rect_region(Bilder.hol("zeichen"), Rect2(o + Vector2(24, 24), Vector2(36, 36)), Rect2(0, 6 * 256, 256, 256), schwarz); tx += 54.
	schilder.draw_string(f, Vector2(tx, o.y + 38.), Deutsch.t(x["titel"]), HORIZONTAL_ALIGNMENT_LEFT, -1, 30, Color(1., .72, .25) if x["tat"] else hell); Knopf.satz(schilder, g, Vector2(tx, o.y + 67.), x["text"], 23, hell)
# Gefundenes Bild: haengt kurz rechts im Blatt, nachlesen kann man es im Logbuch
var bildI := -1; var bildT := 9.
func bildfund(i: int) -> void: bildI = i; bildT = 0.
func _bildfund(gr: Vector2) -> void:
	if bildI < 0 or bildT > 5.2: return
	var u := (1. - pow(1. - clampf(bildT / .3, 0., 1.), 3.)) * (1. - smoothstep(4.8, 5.1, bildT)); var f := Bilder.schrift("laut"); var g := Bilder.schrift("wort"); var hell := Color(.96, .955, .945); var schwarz := Color(.03, .03, .03); var b := 430.; var o := Vector2(gr.x - (b + 40.) * u, 236.); var A: Array = Bildrolle.ALLE[bildI]; var zg := Bilder.g(21.); var hoch := g.get_multiline_string_size(Deutsch.t(A[2]), HORIZONTAL_ALIGNMENT_LEFT, b - 48., zg).y
	Bilder.kasten(schilder, Rect2(o, Vector2(b, 346. + hoch)), hell, 5., schwarz, 0.); schilder.draw_texture_rect(Bildrolle.textur(bildI), Rect2(o + Vector2(20., 20.), Vector2(b - 40., 244.)), false); schilder.draw_rect(Rect2(o + Vector2(20., 20.), Vector2(b - 40., 244.)), schwarz, false, 4.)
	schilder.draw_string(f, o + Vector2(24., 306.), Deutsch.t(str(A[1]).to_upper()), HORIZONTAL_ALIGNMENT_LEFT, b - 48., 30, schwarz); schilder.draw_multiline_string(g, o + Vector2(24., 318. + zg), Deutsch.t(A[2]), HORIZONTAL_ALIGNMENT_LEFT, b - 48., zg, -1, Color(.15, .15, .15))
# Reihe aus Tastenkappen mit Erklaerung auf dunklem Grund, mittig um o
func tasten(c: Control, L: Array, o: Vector2, a := 1.) -> void:
	if a <= .01 or L.is_empty(): return
	var f := Bilder.schrift("wort"); var q := Bilder.gross; var lang := 0.; for x: Array in L: lang += f.get_string_size(Deutsch.t(x[0]) + Deutsch.t(x[1]), HORIZONTAL_ALIGNMENT_LEFT, -1, 25).x + 70.
	q = clampf(minf(q, (c.size.x - 80.) / lang), 1., 2.); var g := roundi(25. * q); var kr := 21. * q; var br := 0.; var W: Array[float] = []; var V: Array[float] = []; var schwarz := Color(.03, .03, .03, a); var hell := Color(.96, .955, .945, a)
	for x: Array in L: var w := Knopf.breite(x[0], kr) if Knopf.kennt(x[0]) and sp.stick else maxf(38., f.get_string_size(Deutsch.t(x[0]), HORIZONTAL_ALIGNMENT_LEFT, -1, g).x + 24.); var v := f.get_string_size(Deutsch.t(x[1]), HORIZONTAL_ALIGNMENT_LEFT, -1, g).x; W.append(w); V.append(v); br += w + v + 50.
	br -= 38.; var x0 := o.x - br * .5; Bilder.kasten(c, Rect2(x0 - 30., o.y - 31. * q, br + 60., 62. * q), Color(schwarz, .9 * a), 3., hell, .3)
	for i in L.size():
		var s: String = L[i][0]; var r_ := Rect2(x0, o.y - 19. * q, W[i], 38. * q); var ton := hell
		if sp.stick and Knopf.kennt(s): Knopf.male(c, s, Vector2(x0 + W[i] * .5, o.y), kr, a); c.draw_string(f, Vector2(x0 + W[i] + 12., o.y + 9. * q), Deutsch.t(L[i][1]), HORIZONTAL_ALIGNMENT_LEFT, -1, g, hell); x0 += W[i] + V[i] + 50.; continue
		Bilder.kasten(c, r_, ton, 0., ton, .12); Bilder.kasten(c, Rect2(r_.position + Vector2(0, 33. * q), Vector2(W[i], 5. * q)), Color(ton.darkened(.35), a), 0., ton, .12); c.draw_string(f, Vector2(x0, o.y + 8. * q), Deutsch.t(s), HORIZONTAL_ALIGNMENT_CENTER, W[i], g, schwarz); c.draw_string(f, Vector2(x0 + W[i] + 12., o.y + 9. * q), Deutsch.t(L[i][1]), HORIZONTAL_ALIGNMENT_LEFT, -1, g, hell); x0 += W[i] + V[i] + 50.
const PSN := {"A": "Cross", "B": "Circle", "X": "Square", "Y": "Triangle", "LB": "L1", "RB": "R1", "LT": "L2", "RT": "R2", "LS": "L3", "RS": "R3", "Start": "Options", "View": "Create"}
func pad(s: String) -> String: return PSN.get(s, s) if (sp.ps if int(Einst.w["knoepfe"]) == 0 else int(Einst.w["knoepfe"]) == 1) else s
# Tusche laeuft uebers Blatt, dahinter wechselt der Raum
func wische(f: Callable) -> void:
	wisch.visible = true; var w := func(x: float) -> void: (wisch.material as ShaderMaterial).set_shader_parameter("t", x)
	var t := create_tween().set_ignore_time_scale(); t.tween_method(w, 0., 1., .5); t.tween_callback(f); t.tween_interval(.12); t.tween_method(w, 1., 2., .65); t.tween_callback(func() -> void: wisch.visible = false)
func _schilder() -> void:
	if not stempel_.is_empty(): stempel_.clear(); zeichen_.queue_redraw()
	if redet() or rolle.offen or chronik.offen: return
	_leiden(); _plaetze(); _technik()
	if sp.lauf.gedenken != null and not sp.lauf.gedenken.kampf(): _rede(); _post(schilder.size); _satz(); return
	if (sp.kamF * 1.6 < .6 or sp.kamSoll < .5) and sp.blutkunst.geht() and (sp.lauf.stufe > 0 or sp.uebung) and sp.ninja.visible: _daemon(Color(.96, .955, .945), Color(.03, .03, .03), Color(.83, .02, .04))
	if sp.kamF * 1.6 < .6 or sp.kamSoll < .5: _flaschen(Color(.03, .03, .03), Color(.96, .955, .945)); _zweit(Color(.03, .03, .03), Color(.96, .955, .945)); _schattentafel(Color(.03, .03, .03), Color(.96, .955, .945)); _gross(schilder.size)
	if sp.lauf.modus == "werk": _gegend(); _puppen(); _siegel(); _rede(); _post(schilder.size); _bildfund(schilder.size); return
	if bT < 2.8: _banner(schilder.size)
	tasten(schilder, zeilen, Vector2(schilder.size.x * .5, schilder.size.y - (62. if zeilen.size() < 5 else 160.)), zeilA)      # die lange Hilfszeile steht ueber den Gabenplaetzen
	_post(schilder.size); _bildfund(schilder.size); if sp.lauf.auftrag != null and sp.lauf.phase in [Lauf.KAMPF, Lauf.FERTIG]: sp.lauf.auftrag.male(schilder)
	if sp.lauf.ring != null: sp.lauf.ring.male(schilder)
	if sp.lauf.phase not in [Lauf.TORE, Lauf.ORT]: _rede(); return
	_belegt.assign([Rect2(0, 0, 560, 190), Rect2(schilder.size.x * .5 - 330., schilder.size.y - 104., 660., 104.)])
	if bT < 2.8: _belegt.append(Rect2(0, schilder.size.y * .6, 1000., 260.))
	for t in sp.lauf.tore:
		var p := sp.kam.unproject_position((t["o"] as Vector3) + Vector3(0, -.05, .55)); var S: Array = Lauf.SCHILD.get(t["art"], ["", ""]); var f := Bilder.schrift("laut"); var u := clampf(float(t["t"]) * 2.5 - .8, 0., 1.); if u <= 0. or p.y < 120. and sp.lauf.unten(): continue
		var nah := 1. - smoothstep(1.5, 4., sp.ninja.global_position.distance_to(t["o"])); var g := int(42 + 6 * nah); var b := f.get_string_size(Deutsch.t(S[0]), HORIZONTAL_ALIGNMENT_LEFT, -1, g).x; var b2 := schrift.get_string_size(Deutsch.t(S[1]), HORIZONTAL_ALIGNMENT_LEFT, -1, Bilder.g(28.)).x; p.x = clampf(p.x, 230., schilder.size.x - 230.); p.y = maxf(p.y, 190.); if p.y < 245.: p.x = maxf(p.x, 590. + maxf(b, b2) * .5)
		var heikel: bool = t["art"] in [Lauf.ONI, Lauf.KOENIG, Lauf.KRANICH, Lauf.GLOCKE, Lauf.WEISS, Lauf.DUELL, Lauf.FLUCH]
		Bilder.kasten(schilder, Rect2(p.x - (b * .5 + 22.) * u, p.y - 30., (b + 44.) * u, 54.), Color(.8, .02, .04) if heikel else Color(.03, .03, .03), 4., Color(.96, .955, .945)); _belegt.append(Rect2(p.x - maxf(b, b2) * .5 - 24., p.y - 34., maxf(b, b2) + 48., 64. + Bilder.g(28.) + 14.)); if u < 1.: continue
		schilder.draw_string(f, Vector2(p.x - b * .5, p.y + g * .36 - 3.), Deutsch.t(S[0]), HORIZONTAL_ALIGNMENT_LEFT, -1, g, Color(.96, .955, .945)); Bilder.kasten(schilder, Rect2(p.x - b2 * .5 - 16., p.y + 30., b2 + 32., 12. + Bilder.g(28.)), Color(.96, .955, .945), 3., Color(.03, .03, .03)); schilder.draw_string(schrift, Vector2(p.x - b2 * .5, p.y + 32. + Bilder.g(28.)), Deutsch.t(S[1]), HORIZONTAL_ALIGNMENT_LEFT, -1, Bilder.g(28.), Color(.05, .05, .05))
	_orte(); _rede()
# Kleine Siegel ueber den Gegnern: was haftet an ihnen?
func _leiden() -> void:
	if wahl.offen or sp.kamF > .5: return
	for g in sp.gegner:
		if not is_instance_valid(g) or not g.lebt(): continue
		if not g.bei.is_empty() and g.zustand not in [Samurai.KOMMT, Samurai.FINAL]: _beiname(g)
		if g.spurT > 0. and g.spur != "" and sp.lauf.siegelarten().size() > 1: var ps := sp.kam.unproject_position(g.global_position + Vector3(0, .1, 0)) + Vector2(0., 26.); var hell_ := clampf(g.spurT, 0., 1.); schilder.draw_circle(ps, 17., Color(.96, .955, .945, hell_)); schilder.draw_arc(ps, 20., -PI * .5, -PI * .5 + TAU * g.spurT / Siegelpaar.HAELT, 24, Color(.1, .85, .6, hell_), 4.); schilder.draw_circle(ps, 14.5, Color(.03, .03, .03, hell_)); _schild(int(Lauf.GABEN[g.spur][4]), ps, 21., Color(.1, .85, .6, hell_))
		var L := sp.platz.leiden(g); if L.is_empty(): continue
		var p := sp.kam.unproject_position(g.global_position + Vector3(0, 2.15 * g.scale.y, 0)) + Vector2(-(L.size() - 1) * 17., 0.)
		for i in L.size():
			var x: Array = Platz.LEID[L[i]]; var o := p + Vector2(i * 34., 0.); schilder.draw_circle(o, 17., Color(.96, .955, .945)); schilder.draw_circle(o, 14.5, Color(.03, .03, .03)); _schild(int(x[0]), o, 21., (Stimmen.LEUTE[x[1]][2] as Color).lightened(.3))
			if L[i] == "wund": for k in g.wund: schilder.draw_circle(o + Vector2((k - (g.wund - 1) * .5) * 9., -21.), 3.6, Color(.85, .03, .06))
# Name ueber dem Kopf: weiss auf schwarz, beim Wiedergaenger auf rot
func _beiname(g: Samurai) -> void:
	var f := Bilder.schrift("laut"); var s := Deutsch.t(Beiname.heisst(g.bei).to_upper()); var gr := Bilder.g(20.); var b := f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, gr).x; var p := sp.kam.unproject_position(g.global_position + Vector3(0, 2.02 * g.scale.y, 0)) + Vector2(0., -66.); var r := Rect2(p.x - b * .5 - 14., p.y - gr * .5 - 7., b + 28., gr + 14.)
	if r.position.x < 560. and r.position.y < 200. or r.position.y < 8.: return
	Bilder.kasten(schilder, r, Color(.76, .03, .05) if Beiname.ist_rache(g) else Color(.03, .03, .03), 3., Color(.96, .955, .945)); schilder.draw_string(f, Vector2(p.x - b * .5, p.y + gr * .36), s, HORIZONTAL_ALIGNMENT_LEFT, -1, gr, Color(.96, .955, .945))
func _schild(nr: int, o: Vector2, g: float, f: Color) -> void: schilder.draw_texture_rect_region(Bilder.hol("zeichen"), Rect2(o - Vector2(g, g) * .5, Vector2(g, g)), Rect2((nr % 4) * 256, (nr / 4) * 256, 256, 256), f)
# Die vier Plaetze unten links. Davor der Papierschild, wenn einer gefaltet ist
func _plaetze() -> void:
	if sp.lauf.modus in ["werk", "lehre", "erinnerung"] or sp.titelbild or eT >= 0. or wahl.offen or sp.kamF > .5: return
	var hell := Color(.96, .955, .945); var schwarz := Color(.03, .03, .03); var y := schilder.size.y - 62.; var f := Bilder.schrift("laut"); var voll := false
	for i in 4: voll = voll or sp.platz.auf(i) != ""
	if voll: for i in 4:
		var id := sp.platz.auf(i); var o := Vector2(66. + i * 74., y); schilder.draw_circle(o, 25., hell); schilder.draw_circle(o, 22., schwarz if id != "" else Color(.8, .79, .77))
		if id != "": _schild(int(Lauf.GABEN[id][0]), o, 31., Rolle.ton(Lauf.GABEN[id][0]).lightened(.3)); for k in sp.lauf.hat(id): Bilder.raute(schilder, o + Vector2((k - (sp.lauf.hat(id) - 1) * .5) * 13., -27.), 6., true, schwarz, hell)
		var s: String = Platz.NAMEN[i]; var b := f.get_string_size(Deutsch.t(s), HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x; schilder.draw_string_outline(f, o + Vector2(-b * .5, 42.), Deutsch.t(s), HORIZONTAL_ALIGNMENT_LEFT, -1, 14, 7, hell); schilder.draw_string(f, o + Vector2(-b * .5, 42.), Deutsch.t(s), HORIZONTAL_ALIGNMENT_LEFT, -1, 14, schwarz)
	if sp.ninja.wachs: var p := sp.kam.unproject_position(sp.ninja.global_position + Vector3(0, 2.2, 0)); schilder.draw_circle(p, 20., schwarz); schilder.draw_circle(p, 18., Color(.95, .8, .5)); schilder.draw_circle(p, 14., schwarz); _schild(Lauf.HERZ, p, 21., hell)
# Sprechblasen
func _rede() -> void:
	for x in sp.lauf.extra:
		if not x is Statist or (x as Statist).redeT <= 0. or rede.offen or gesicht.offen: continue
		var s := x as Statist; var g := Bilder.schrift("wort"); var rg := Bilder.g(23. if sp.lauf.modus == "werk" else 30.); var p := sp.kam.unproject_position(s.global_position + Vector3(0, s.hoehe, 0)); var u := clampf((5.5 - s.redeT) * 5., 0., 1.) * clampf(s.redeT * 4., 0., 1.); var b := (g.get_string_size(Deutsch.t(s.rede), HORIZONTAL_ALIGNMENT_LEFT, -1, rg).x + 44.) * u; if u < .05: continue
		if p.x < -40. or p.x > schilder.size.x + 40. or p.y < -60. or p.y > schilder.size.y + 120.: continue      # wer nicht im Bild ist, spricht nicht hinein
		p.x = clampf(p.x, b * .5 + 30., schilder.size.x - b * .5 - 30.); p.y = maxf(p.y, 235. if p.x - b * .5 > 640. else 226. + rg); Bilder.kasten(schilder, Rect2(p.x - b * .5, p.y - 23. - rg, b, 19. + rg), Color(.96, .955, .945), 4., Color(.03, .03, .03)); if u > .95: schilder.draw_string(g, Vector2(p.x - b * .5 + 22., p.y - 18.), Deutsch.t(s.rede), HORIZONTAL_ALIGNMENT_LEFT, -1, rg, Color(.04, .04, .04))
# ---- The Studio: nichts springt auf. Ueber jeder Stelle steht ein kleines rotes Siegel, was es ist, sagt eine ruhige Zeile am unteren Bildrand
const SIEGELROT := Color(.76, .055, .06); var zeigt := {}; var zeigtA := 0.; var gegendA := 0.
func _stempel(nr: int, o: Vector2, g: float, f: Color, schief: float, zart := 1.) -> void:
	var v := PackedVector2Array(); for i in 12: var w := TAU * i / 12. + .26; v.append(Vector2(clampf(cos(w) * 1.5, -1., 1.), clampf(sin(w) * 1.5, -1., 1.)) * g * .5 * (1. + .04 * sin(i * 5. + nr)))
	schilder.draw_set_transform(o, schief); schilder.draw_colored_polygon(v, Color(f, f.a * zart)); schilder.draw_set_transform(Vector2.ZERO); stempel_.append([nr, o, g, schief, zart])
# Die Zeichen liegen auf einer eigenen Flaeche, ihr Shader macht aus dem schwarzen Grund der Vorlage Durchsicht
var stempel_: Array = []; var zeichen_ := Control.new()
func _stempelzeichen() -> void:
	for x: Array in stempel_: zeichen_.draw_set_transform(x[1], x[3]); zeichen_.draw_texture_rect_region(Bilder.hol("zeichen"), Rect2(-Vector2.ONE * x[2] * .41, Vector2.ONE * x[2] * .82), Rect2((int(x[0]) % 4) * 256, (int(x[0]) / 4) * 256, 256, 256), Color(1., .97, .93, x[4]))
# Ein weicher dunkler Saum, auf dem heller Text immer zu lesen ist
func _saum(y0: float, y1: float, a: float) -> void: var b := schilder.size.x; var m := lerpf(y0, y1, .5); var v := Color(.03, .025, .03, 0.); var h := Color(.03, .025, .03, .8 * a); var d := Color(.03, .025, .03, .9 * a); schilder.draw_polygon(PackedVector2Array([Vector2(0, y0), Vector2(b, y0), Vector2(b, m), Vector2(0, m)]), PackedColorArray([v, v, h, h])); schilder.draw_polygon(PackedVector2Array([Vector2(0, m), Vector2(b, m), Vector2(b, y1), Vector2(0, y1)]), PackedColorArray([h, h, d, d]))
func _siegel() -> void:
	zeichen_.queue_redraw()
	var L := sp.lauf; var n := sp.ninja.global_position; var ruhe := rede.offen or gesicht.offen or m.visible; var jetzt := {}
	for x: Dictionary in L.orte:
		var d := n.distance_to(x["o"]); var a := (1. - smoothstep(9., 13., d)) * clampf(float(x["t"]) * 2. - .2, 0., 1.) * (0. if ruhe else 1.); if a <= .02: continue
		var p := sp.kam.unproject_position((x["o"] as Vector3) + Vector3(0, .9, 0)); if p.x < -30. or p.y < -30. or p.x > schilder.size.x + 30. or p.y > schilder.size.y + 30. or not post.is_empty() and p.x > schilder.size.x - 660. and p.y > 105. and p.y < 235.: continue      # nicht ueber die Meldung oben rechts
		var nah: float = smoothstep(0., 1., x["nah"]); var ton: Vector3 = x["ton"]; var zu := ton.x + ton.y + ton.z < 1.6; var gold := ton.is_equal_approx(Spiel.GOLD * 1.1); _stempel(x["nr"], p, 30. + 8. * nah, Color(.3, .28, .28, .85) if zu else SIEGELROT, .06 * sin((x["o"] as Vector3).x * 3.), a)
		if gold: schilder.draw_circle(p + Vector2(19., -19.), 7.5, Color(.05, .04, .04, a)); schilder.draw_circle(p + Vector2(19., -19.), 5.5, Color(1., .76, .22, a))
	for t in L.tore:
		var d := n.distance_to(t["o"]); var a := (1. - smoothstep(12., 17., d)) * (0. if ruhe else 1.); if a > .02: _stempel(Lauf.AUFBRUCH, sp.kam.unproject_position((t["o"] as Vector3) + Vector3(0, .9, .4)), 38., SIEGELROT, -.05, a)
		if d < 4.6 and L.nah.is_empty(): jetzt = {"titel": "The Road", "zeile": "walk between the brushes to begin a run" if Beiname.rache.is_empty() else "%s is out there, with your gifts" % Beiname.heisst(Beiname.rache), "taste": "", "preis": 0, "pigment": false}
	if not L.nah.is_empty(): jetzt = L.nah
	if ruhe: jetzt = {}
	var e := get_process_delta_time() / maxf(Engine.time_scale, .001); if jetzt.is_empty() or (not zeigt.is_empty() and jetzt["titel"] != zeigt["titel"]): zeigtA = move_toward(zeigtA, 0., e * 7.)      # erst verblassen, dann das Naechste
	if not jetzt.is_empty() and (zeigtA <= 0. or zeigt.is_empty() or jetzt["titel"] == zeigt["titel"]): zeigt = jetzt; zeigtA = move_toward(zeigtA, 1., e * 5.)
	if zeigtA <= 0.: zeigt = {}; return
	var a := smoothstep(0., 1., zeigtA); var gr := schilder.size; _saum(gr.y - 190., gr.y, a); var g := Bilder.schrift("wort"); var hell := Color(.97, .96, .94, a); var s: String = zeigt["titel"]; var z: String = zeigt["zeile"]; var gz := Bilder.g(23.); var pr: int = zeigt["preis"]; var arm := (Werk.pigment if zeigt["pigment"] else L.mon) < pr
	var b := g.get_string_size(Deutsch.t(s), HORIZONTAL_ALIGNMENT_LEFT, -1, 30).x; schilder.draw_string(g, Vector2(gr.x * .5 - b * .5, gr.y - 108.), Deutsch.t(s), HORIZONTAL_ALIGNMENT_LEFT, -1, 30, hell); b = g.get_string_size(Deutsch.t(z), HORIZONTAL_ALIGNMENT_LEFT, -1, gz).x; schilder.draw_string(g, Vector2(gr.x * .5 - b * .5, gr.y - 74.), Deutsch.t(z), HORIZONTAL_ALIGNMENT_LEFT, -1, gz, Color(.84, .82, .79, a))
	if zeigt["taste"] == "": return
	var tu := str(zeigt["taste"]) + ("" if pr == 0 else "   %d pigment" % pr) if not arm else "%d pigment, you have %d" % [pr, Werk.pigment]; var ta: String = _t("iai", "")[0]; if sp.stick: tu = "{%s}  %s" % [ta, tu]
	b = Knopf.satzbreite(g, tu, 23); var kb := 0. if sp.stick else g.get_string_size(Deutsch.t(ta), HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x + 20.; var x0 := gr.x * .5 - (b + kb + (12. if kb > 0. else 0.)) * .5
	if kb > 0.: schilder.draw_rect(Rect2(x0, gr.y - 54., kb, 30.), Color(.97, .96, .94, a)); schilder.draw_string(g, Vector2(x0 + 10., gr.y - 32.), Deutsch.t(ta), HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color(.05, .05, .05, a)); x0 += kb + 12.
	Knopf.satz(schilder, g, Vector2(x0, gr.y - 32.), tu, 23, hell if not arm else Color(1., .62, .5, a))
# Wo man gerade ist: blendet oben still ein und wieder aus
func _gegend() -> void:
	var u := smoothstep(.2, 1., bT) * (1. - smoothstep(3.4, 4.4, bT)); if u <= 0. or bName == "" or rede.offen or gesicht.offen: return
	var g := Bilder.schrift("wort"); var gr := schilder.size; var s := bName.capitalize(); var b := g.get_string_size(Deutsch.t(s), HORIZONTAL_ALIGNMENT_LEFT, -1, 34).x; var b2 := g.get_string_size(Deutsch.t(bZeile), HORIZONTAL_ALIGNMENT_LEFT, -1, Bilder.g(22.)).x; var br := maxf(b, b2) + 70.; var o := Vector2(gr.x * .5, 46.)
	Bilder.kasten(schilder, Rect2(o.x - br * .5, o.y - 16., br, 92. if bZeile != "" else 58.), Color(.03, .025, .03, .78 * u), 0., Color.WHITE, 0.); schilder.draw_rect(Rect2(o.x - br * .5, o.y - 16., 4., 92. if bZeile != "" else 58.), Color(SIEGELROT, u))
	schilder.draw_string(g, Vector2(o.x - b * .5, o.y + 24.), Deutsch.t(s), HORIZONTAL_ALIGNMENT_LEFT, -1, 34, Color(.97, .96, .94, u)); schilder.draw_string(g, Vector2(o.x - b2 * .5, o.y + 58.), Deutsch.t(bZeile), HORIZONTAL_ALIGNMENT_LEFT, -1, Bilder.g(22.), Color(.84, .82, .79, u))
# Was eine Uebungspuppe abbekommen hat
func _puppen() -> void:
	var L := sp.lauf; var f := Bilder.schrift("laut"); if not is_instance_valid(L.atelier): return
	for p in L.atelier.puppen:
		if p.ruhe_ > 3.5: continue
		var q := sp.kam.unproject_position(p.global_position + Vector3(0, 2.5, 0)); var w := "%.1f" % p.letzter; var za := "%.0f total    %.1f a second" % [p.summe, p.je_sekunde()]; var fa := 1. - smoothstep(2.8, 3.5, p.ruhe_); var gw := 32; var b1 := f.get_string_size(Deutsch.t(w), HORIZONTAL_ALIGNMENT_LEFT, -1, gw).x; var b2 := Bilder.schrift("wort").get_string_size(Deutsch.t(za), HORIZONTAL_ALIGNMENT_LEFT, -1, 21).x
		Bilder.kasten(schilder, Rect2(q.x - b2 * .5 - 16., q.y - 42., b2 + 32., 74.), Color(.03, .025, .03, .82 * fa), 0., Color.WHITE, 0.); schilder.draw_string(f, Vector2(q.x - b1 * .5, q.y - 8.), Deutsch.t(w), HORIZONTAL_ALIGNMENT_LEFT, -1, gw, Color(1., .78, .3, fa)); schilder.draw_string(Bilder.schrift("wort"), Vector2(q.x - b2 * .5, q.y + 20.), Deutsch.t(za), HORIZONTAL_ALIGNMENT_LEFT, -1, 21, Color(.95, .94, .92, fa))
# Name und Preis jeder Stelle, die naechsten zuerst. Was sich ueberdecken wuerde, rueckt nach unten oder wartet, bis man naeher kommt
var _belegt: Array[Rect2] = []
func _namen() -> void:
	var L := sp.lauf; var f := Bilder.schrift("laut"); var O := L.orte.filter(func(x: Dictionary) -> bool: return not is_same(x, L.nah)); var n := sp.ninja.global_position; O.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return n.distance_squared_to(a["o"]) < n.distance_squared_to(b["o"]))
	if not L.nah.is_empty(): var q := sp.kam.unproject_position((L.nah["o"] as Vector3) + Vector3(0, 1.9, 0)); _belegt.append(Rect2(q.x - 260., q.y - 130., 520., 220.))
	for x: Dictionary in O:
		var d := n.distance_to(x["o"]); var a := 1. - smoothstep(9.6, 10., d); if a <= .02: continue
		var p := sp.kam.unproject_position((x["o"] as Vector3) + Vector3(0, .1, 0)); var gr := Bilder.g(25. if d > 4. else 29.); var s := str(x["titel"]).to_upper(); var b := f.get_string_size(Deutsch.t(s), HORIZONTAL_ALIGNMENT_LEFT, -1, gr).x; var pr: int = x["schild"]; var ps := str(pr) if pr > 0 else ""; var pb := f.get_string_size(Deutsch.t(ps), HORIZONTAL_ALIGNMENT_LEFT, -1, gr).x + 26. if pr > 0 else 0.
		var r := Rect2(p.x - (b + pb + 32.) * .5, p.y + 4., b + pb + 32., gr + 16.); if r.end.x < 0. or r.position.x > schilder.size.x or r.position.y > schilder.size.y or r.end.y < 0.: continue
		r.position.x = clampf(r.position.x, 24., schilder.size.x - r.size.x - 24.); var frei := false
		for i in 3:
			if not _belegt.any(func(y: Rect2) -> bool: return y.grow(5.).intersects(r)): frei = true; break
			r.position.y += r.size.y + 9.
		if not frei: continue
		_belegt.append(r); var arm: bool = pr > 0 and (Werk.pigment if x["pigment"] else L.mon) < pr; Bilder.kasten(schilder, r, Color(.03, .03, .03, .94 * a), 3.5, Color(.96, .955, .945, a), .2); schilder.draw_string(f, Vector2(r.position.x + 16., r.end.y - 11.), Deutsch.t(s), HORIZONTAL_ALIGNMENT_LEFT, -1, gr, Color(.97, .965, .955, a))
		if pr > 0: Bilder.kasten(schilder, Rect2(r.end.x - pb - 2., r.position.y + 4., pb - 4., r.size.y - 8.), Color(.45, .45, .45, a) if arm else Color(.95, .72, .2, a), 0., Color.WHITE, .2); schilder.draw_string(f, Vector2(r.end.x - pb + 9., r.end.y - 11.), Deutsch.t(ps), HORIZONTAL_ALIGNMENT_LEFT, -1, gr, Color(.03, .03, .03, a))
# Preisschilder und die Tafel zur Stelle, an der man gerade steht
func _orte() -> void:
	var L := sp.lauf; var f := Bilder.schrift("laut"); var g := Bilder.schrift("wort"); var schwarz := Color(.03, .03, .03); var hell := Color(.96, .955, .945)
	if bT >= 1.2 and not rede.offen and not gesicht.offen: _namen()
	if L.nah.is_empty() or bT < 1.6 or rede.offen or gesicht.offen: return
	var n := L.nah; var pr: int = n["preis"]; var arm := (Werk.pigment if n["pigment"] else L.mon) < pr; var kopf := str(n["titel"]).to_upper(); var z: String = n["zeile"]; var b := maxf(f.get_string_size(Deutsch.t(kopf), HORIZONTAL_ALIGNMENT_LEFT, -1, 42).x, g.get_string_size(Deutsch.t(z), HORIZONTAL_ALIGNMENT_LEFT, -1, Bilder.g(30.)).x) + 56.; var mehr := Bilder.g(30.) - 25.; var p := sp.kam.unproject_position((n["o"] as Vector3) + Vector3(0, 1.9, 0))
	p.x = clampf(p.x, b * .5 + 30., schilder.size.x - b * .5 - 30.); p.y = maxf(p.y, 270.); if L.unten(): p.y = minf(sp.kam.unproject_position((n["o"] as Vector3) + Vector3(0, 0, .7)).y + 190. + mehr, schilder.size.y - 90.)
	Bilder.kasten(schilder, Rect2(p.x - b * .5, p.y - 116. - mehr, b, 108. + mehr), schwarz, 5., hell); schilder.draw_string(f, Vector2(p.x - b * .5 + 28., p.y - 68. - mehr), Deutsch.t(kopf), HORIZONTAL_ALIGNMENT_LEFT, -1, 42, hell); schilder.draw_string(g, Vector2(p.x - b * .5 + 28., p.y - 30.), Deutsch.t(z), HORIZONTAL_ALIGNMENT_LEFT, -1, Bilder.g(30.), Color(.96, .955, .945))
	var tu: String = n["taste"]; if pr > 0: tu += "   %d %s" % [pr, "pigment" if n["pigment"] else "mon"]
	tasten(schilder, [[_t("iai", "")[0], tu if not arm else "not enough:  %d %s" % [pr, "pigment" if n["pigment"] else "mon"]]], Vector2(p.x, p.y + 28.))
# Der Weg durch den Lauf, oben rechts
func _weg(gr: Vector2, schwarz: Color, hell: Color) -> void:
	if sp.lauf.modus in ["lehre", "ring", "erinnerung", "duo"]: return
	var L := sp.lauf; var n := mini(L.ziel(), Lauf.LAENGE); var ab := 0; if L.modus == "rolle": n = 10; ab = maxi(0, L.stufe - 8)
	elif L.tief: n = Lauf.TIEF - Lauf.TOR1; ab = Lauf.TOR1
	var w := 62. if n < 9 else 45.; var gg := 1. if n < 9 else .8; var kommt := {Lauf.MITTE - 1: Lauf.KRANICH, Lauf.TOR1 - 1: Lauf.KOENIG, Lauf.MITTE2 - 1: Lauf.DUELL, Lauf.LAENGE - 1: L.ende() if L.stufe > Lauf.TOR1 else 0, Lauf.TIEF - 2: Lauf.SHOGUN, Lauf.TIEF - 1: Lauf.MALER} if L.modus in ["", "tag", "woche"] else ({0: Lauf.KRANICH, 1: Lauf.KOENIG, 2: Lauf.GLOCKE} if L.modus == "bosse" else {})
	for k in n:
		var i := k + ab; var o := Vector2(gr.x - 62 - (n - 1 - k) * w, 66); var jetzt := i == L.stufe - 1; if L.modus in ["", "tag", "woche"] and i < Lauf.TOR1: o.x -= 16.
		if i < L.stufe:
			var nr: int = L.route[i] if i < L.route.size() and L.route[i] > 0 else 0; var g := 62. if jetzt else 44. * gg; if jetzt: _klecks(i % 4, o, Vector2(150, 140) * gg, schwarz)
			for d in 8: _glyph(nr, o + Vector2.from_angle(d * TAU / 8.) * 3., g, schwarz if jetzt else hell)
			_glyph(nr, o, g, hell if jetzt else schwarz)
		elif kommt.has(i):
			for d in 8: _glyph(kommt[i], o + Vector2.from_angle(d * TAU / 8.) * 3., 40. * gg, hell)
			_glyph(kommt[i], o, 40. * gg, Color(.45, .45, .45))
		else: blatt.draw_circle(o, 11. * gg, hell); blatt.draw_circle(o, 7. * gg, Color(.3, .3, .3))
	if L.modus == "rolle": var f := Bilder.schrift("laut"); blatt.draw_string_outline(f, Vector2(gr.x - 700., 78.), Deutsch.t("ROOM %d" % L.stufe), HORIZONTAL_ALIGNMENT_LEFT, -1, 34, 10, hell); blatt.draw_string(f, Vector2(gr.x - 700., 78.), Deutsch.t("ROOM %d" % L.stufe), HORIZONTAL_ALIGNMENT_LEFT, -1, 34, schwarz)
var kann := {}      # was der Spieler in dieser Sitzung schon gemacht hat
func gelernt(w: String) -> void: kann[w] = int(kann.get(w, 0)) + 1
var zeilen: Array = []; var zeilA := 0.; 
func _t(a: String, s: String) -> Array: return [pad("Stick" if a == "laufen" else Tasten.name(a, 1)) if sp.stick else (Tasten.wege() if a == "laufen" else Tasten.name(a, 0)), s]
func _lehre() -> Array:
	if sp.lauf.modus in ["lehre", "erinnerung"]: return []
	if sp.begleiter.gilt() and sp.begleiter.bereit and int(kann.get("ruf", 0)) < 2 and sp.gegner.size() > 1 and sp.lauf.zeit > 20.: return [_t("ruf", "call %s, once per room" % str(Begleiter.WER[Werk.begleiter][0]).trim_prefix("The ").trim_prefix("A ").to_lower().insert(0, "the "))]
	if int(kann.get("zweit", 0)) < 3 and sp.lauf.phase == Lauf.KAMPF and sp.lauf.stufe > 0 and sp.zweit.gilt() and sp.zweit.vorrat >= 1. and not sp.gegner.is_empty() and sp.naechster(sp.ninja, 4.) == null: return [[pad("Right stick"), "aim and throw, whichever way you run" if Zweit.ARTEN[Werk.zweit]["netz"] != "yumi" else "draw and aim, let go to shoot"]] if sp.stick and not Finger.an else [_t("zweit", "throw at the foe by your pointer" if not sp.stick else "throw at the nearest foe")]
	if sp.konter.frei() and int(kann.get("konter", 0)) < 4: return [_t("hieb", "knock them down"), _t("sprung", "slip behind them")] + ([_t("iai", "disarm them")] if sp.ninja.tinte >= 1. else [])
	if sp.blutkunst.bereit() and int(kann.get("daemon", 0)) < 3: return [_t("daemon", "the ink is full: let the demon out")]
	if sp.blutkunst.form and sp.blutkunst.rest < 5. and sp.blutkunst.gewandelt < 3: return [_t("daemon", "again: burst, and end it on your terms")]
	if sp.blutkunst.geht() and not sp.blutkunst.form and sp.blutkunst.hiebe == 0 and int(kann.get("traenk", 0)) < 3 and sp.lauf.phase == Lauf.KAMPF and not sp.gegner.is_empty() and not sp.blutkunst.naechste(sp.ninja.global_position, 2.5).is_empty(): return [_t("sprung", "dash through blood: your blade drinks it")]
	for g in sp.gegner:
		if not is_instance_valid(g): continue
		if int(kann.get("finisher", 0)) < 2 and g.zustand == Samurai.OFFEN: return [_t("hieb", "finish them")]
		if g.zustand in [Samurai.AUS, Samurai.SCHLAG]:
			if g is Krieger and (g as Krieger).schildDa and int(kann.get("schild", 0)) < 200: gelernt("schild"); return [_t("iai", "shields only guard the front: seal through")]
			if g is Krieger and g.schlagart == "pfeil" and int(kann.get("pfeil", 0)) < 2: return [_t("wache", "deflect the arrow and it flies back")]
			if g is Moench and g.schlagart == "segen" and int(kann.get("moench", 0)) < 260: gelernt("moench"); return [_t("hieb", "the monk wakes the others: hit him, it breaks the prayer")]
			if g.schlagart in ["ring", "laeuten"] and int(kann.get("ring", 0)) < 300: gelernt("ring"); return [_t("sprung", "the golden ring: dash through it")]
			if g.schlagart == "boot" and int(kann.get("boot", 0)) < 300: gelernt("boot"); return [_t("sprung", "the glowing line is where the boat will go: dash across it")]
			if g.schlagart == "wurf" and g is Harpunier and int(kann.get("wurf", 0)) < 300: gelernt("wurf"); return [_t("wache", "parry the harpoon and its rope pulls them to you")]
			if g.schlagart == "beuge" and int(kann.get("beuge", 0)) < 300: gelernt("beuge"); return [_t("laufen", "the bow is a trap: keep your blade still until it ends")]
			if g.schlagart == "teilung" and int(kann.get("teilung", 0)) < 300: gelernt("teilung"); return [_t("laufen", "one side burns, then the other: cross the line, then cross back")]
			if g.schlagart == "tauch" and int(kann.get("tauch", 0)) < 260: gelernt("tauch"); return [_t("sprung", "it rises beneath you: dash away")]
			if g.gefaehrlich():
				var was := "stich" if g.schlagart in ["stich", "stoss"] else "feger"
				if int(kann.get(was, 0)) < 240: gelernt(was); return [_t("sprung", "gold cannot be blocked: dash")]
			elif int(kann.get("parade", 0)) < 4: return [_t("wache", "when the light reaches the tip: deflect")]
	if not sp.hof.liegen.is_empty() and sp.hof.traegt == "" and int(kann.get("maske", 0)) < 3: return [_t("laufen", "walk over the fallen mask to wear it, before they do")]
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
	if 94. * sp.ninja.maxLeben > bl.size.x + 1.:      # der Balken ist am Anschlag, dann steht die Zahl dabei
		var ls := "%d/%d" % [sp.ninja.leben, sp.ninja.maxLeben]; var lf := Bilder.schrift("laut"); var lb := lf.get_string_size(Deutsch.t(ls), HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x; var lo := Vector2(74. + bl.size.x - lb - 24., 22.); Bilder.kasten(schilder, Rect2(lo, Vector2(lb + 24., 31.)), hell, 3., schwarz, .2); schilder.draw_string(lf, lo + Vector2(12., 24.), Deutsch.t(ls), HORIZONTAL_ALIGNMENT_LEFT, -1, 24, schwarz)
	for i in sp.ninja.maxFlaschen:
		var o := Vector2(82 + i * 40, 168); var voll := i < sp.ninja.flaschen
		for x: Array in [[4., hell], [0., schwarz], [-3.5, hell]]:
			if x[0] < 0. and voll: continue
			var d: float = x[0]; schilder.draw_circle(o + Vector2(0, 8), 13. + d, x[1]); schilder.draw_circle(o + Vector2(0, -9), 8.5 + d, x[1]); if d >= 0.: schilder.draw_rect(Rect2(o + Vector2(-3 - d, -23 - d), Vector2(6 + d * 2., 9 + d)), x[1])
	# Daneben der Begleiter, dann Mon oder in der Werkstatt Pigment
	var x0 := 82. + sp.ninja.maxFlaschen * 40. + 4.
	if sp.begleiter.gilt():      # wer gerufen werden kann: voll = bereit
		x0 += 16.; var B := sp.begleiter; var c := Vector2(x0, 166.); schilder.draw_circle(c, 23., hell); schilder.draw_circle(c, 19., schwarz if B.bereit else Color(.62, .62, .6)); schilder.draw_texture_rect_region(Bilder.hol("zeichen"), Rect2(c - Vector2(15, 15), Vector2(30, 30)), Rect2((int(Begleiter.WER[Werk.begleiter][2]) % 4) * 256, (int(Begleiter.WER[Werk.begleiter][2]) / 4) * 256, 256, 256), Color(.4, 1., .78) if B.bereit else hell); x0 += 16.
	x0 += 22.; var werk := sp.lauf.modus == "werk"; var soll := float(Werk.pigment if werk else sp.lauf.mon); monZ = move_toward(monZ, soll, maxf(absf(soll - monZ) * .12, .5)); var s := str(roundi(monZ)); var f := Bilder.schrift("laut"); var p := Vector2(x0, 168.); if soll < 1. and not werk and monZ < 1.: return
	schilder.draw_circle(p + Vector2(12, 0), 20., hell); schilder.draw_circle(p + Vector2(12, 0), 16., Color(.86, .56, .1) if not werk else Color(.8, .02, .04)); schilder.draw_rect(Rect2(p + Vector2(7, -5), Vector2(10, 10)), hell); schilder.draw_string_outline(f, p + Vector2(42, 12), s, HORIZONTAL_ALIGNMENT_LEFT, -1, 33, 12, hell); schilder.draw_string(f, p + Vector2(42, 12), Deutsch.t(s), HORIZONTAL_ALIGNMENT_LEFT, -1, 33, schwarz)
var monZ := 0.
# Leiste fuer Gegner mit Rang: Name, Leben, Haltung und offene Vollstreckungen
func _paar(i: int) -> void:
	if not Paar.offen(i): sp.klang.spiel("leer", Vector3.ZERO, -5.); return
	Paar.wahl = i; menue(false); sp.beginne(false, 1, "duo")
func _gross(gr: Vector2) -> void:
	var duo := sp.lauf.paar != null; var B := 660. if not duo else 430.; var nr := -1
	for g: Samurai in (sp.gegner if not duo else sp.lauf.paar.g):
		nr += 1
		if not is_instance_valid(g) or g.rang == 0 or not (g.lebt() or g.zustand == Samurai.FINAL or (g.zustand == Samurai.EIGEN and g.zeigt)): continue
		var f := Bilder.schrift("laut"); var s := g.titel; var o := Vector2(gr.x * .5 - 330. if not duo else gr.x * .5 - 330. + 470. * nr, 74. if g.boss else gr.y - 150.); var schwarz := Color(.03, .03, .03); var hell := Color(.96, .955, .945); var b := f.get_string_size(Deutsch.t(s), HORIZONTAL_ALIGNMENT_LEFT, -1, 27).x
		Bilder.kasten(schilder, Rect2(o + Vector2(-10, -44), Vector2(b + 34, 36)), schwarz, 4., hell); schilder.draw_string(f, o + Vector2(8, -16), Deutsch.t(s), HORIZONTAL_ALIGNMENT_LEFT, -1, 27, hell)
		for i in g.punkteMax: Bilder.raute(schilder, o + Vector2(b + 52 + i * 34, -26), 14., i < g.punkte, schwarz, hell)
		Bilder.kasten(schilder, Rect2(o, Vector2(B, 20)), schwarz, 4., hell); Bilder.kasten(schilder, Rect2(o + Vector2(4, 4), Vector2(maxf(1., (B - 8.) * g.leben / g.lebenMax), 12)), hell); var iw := (B - 8.) * g.innen / g.lebenMax; if iw > 1.: Bilder.kasten(schilder, Rect2(o + Vector2(4. + (B - 8.) * g.leben / g.lebenMax - iw, 4), Vector2(iw, 12)), Color(.05, .72, .5))
		if not duo: return

# Die Leiste des Daemons unter den Tuschestrichen: ein schmaler Strich, der sich mit Blut fuellt, davor seine Hoerner. Voll glueht sie, in seiner Gestalt laeuft sie ab
func _daemon(hell: Color, schwarz: Color, rot: Color) -> void:
	var K := sp.blutkunst; var w: float = K.rest / K.dauer() if K.form else K.wut; var o := Vector2(66, 216); var L := 236.; var voll := K.form or w >= 1.; var puls := .5 + .5 * sin(sp.uhr * (9. if K.form else 5.)) if voll else 0.
	var f := func(a: float, b: float, d: float) -> PackedVector2Array: return PackedVector2Array([o + Vector2(a + 4., -d), o + Vector2(b + 4., -d), o + Vector2(b - 4., d), o + Vector2(a - 4., d)])
	schilder.draw_colored_polygon(f.call(28., 34. + L + 6., 11.), hell); schilder.draw_colored_polygon(f.call(28., 34. + L + 2., 8.), schwarz); if w > .01: schilder.draw_colored_polygon(f.call(34., 34. + (L - 4.) * w, 4.5), rot.lerp(Color(1.9, .5, .3), puls * .7))
	var g := 1. + .12 * puls; for s: Array in [[1.22, hell], [1., rot if voll else schwarz]]:
		var m: float = float(s[0]) * g; for x in [-1., 1.]: schilder.draw_colored_polygon(PackedVector2Array([o + Vector2(x * 3., -6.) * m, o + Vector2(x * 15., -11.) * m, o + Vector2(x * 19., -27.) * m, o + Vector2(x * 23., -9.) * m, o + Vector2(x * 15., 1.) * m]), s[1])
		schilder.draw_colored_polygon(PackedVector2Array([o + Vector2(-16., -8.) * m, o + Vector2(16., -8.) * m, o + Vector2(14., 6.) * m, o + Vector2(0., 19.) * m, o + Vector2(-14., 6.) * m]), s[1])
	for x in [-1., 1.]: schilder.draw_colored_polygon(PackedVector2Array([o + Vector2(x * 3., 2.), o + Vector2(x * 12., -4.), o + Vector2(x * 10., 3.)]), hell)
	if K.bereit(): Knopf.male(schilder, pad(Tasten.name("daemon", 1)), o + Vector2(34. + L + 44., 0), 17.) if sp.stick else _taste(o + Vector2(34. + L + 24., 0), Tasten.name("daemon", 0), hell, schwarz)
# Was noch im Aermel steckt: ein Zeichen je Wurf, das naechste waechst nach. Ganz links die Taste
var _zv := 0.; var _zt := 9.
func _zweit(schwarz: Color, hell: Color) -> void:
	var Z := sp.zweit; if not Z.gilt() or not sp.ninja.visible: return
	var y := 264. if sp.blutkunst.geht() and (sp.lauf.stufe > 0 or sp.uebung) else 222.; var n := Z.voll(); var w := Z.art(); if floori(Z.vorrat) > floori(_zv): _zt = sp.uhr
	_zv = Z.vorrat; var neu := clampf(1. - (sp.uhr - _zt) * 4., 0., 1.)
	for i in n:
		var o := Vector2(68. + i * 44., y); var v := clampf(Z.vorrat - i, 0., 1.); var g := 1. + (.35 * neu if i == floori(Z.vorrat) - 1 else 0.); _wurfbild(w, o, 1.62 * g, hell); _wurfbild(w, o, 1.25 * g, schwarz if v >= 1. else Color(.62, .61, .59)); if v > .05 and v < 1.: schilder.draw_rect(Rect2(o + Vector2(-13, 15), Vector2(26. * v, 4)), schwarz)
	var k := Vector2(68. + n * 44. + 8., y); if sp.stick: Knopf.male(schilder, pad(Tasten.name("zweit", 1)), k, 15.)
	else: _taste(k + Vector2(-14, 0), Tasten.name("zweit", 0), hell, schwarz)
# Der Schatten der zweiten Person unten links: Leben, innerer Schaden, Tusche, Flaschen. Liegt er, steht dort, wie man ihm hilft
func _schattentafel(schwarz: Color, hell: Color) -> void:
	if not sp.koop.an: return
	var b := sp.koop.b; var f := Bilder.schrift("laut"); var o := Vector2(64., schilder.size.y - (238. if zeilen.size() >= 5 and zeilA > .01 else 118.)); var B := 300.; var z := Koop.schalfarbe(); var c := Color(z.x, z.y, z.z).linear_to_srgb().lightened(.1)
	Bilder.kasten(schilder, Rect2(o + Vector2(-8, -40), Vector2(f.get_string_size(Deutsch.t("THE SHADOW"), HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x + 46., 31)), schwarz, 3., hell); schilder.draw_rect(Rect2(o + Vector2(4, -31), Vector2(12, 13)), c); schilder.draw_string(f, o + Vector2(24, -17), Deutsch.t("THE SHADOW"), HORIZONTAL_ALIGNMENT_LEFT, -1, 22, hell)
	Bilder.kasten(schilder, Rect2(o, Vector2(B, 24)), schwarz, 4., hell); var v := clampf(float(b.leben) / maxf(1., b.maxLeben), 0., 1.); if v > 0.: Bilder.kasten(schilder, Rect2(o + Vector2(5, 5), Vector2((B - 10.) * v, 14)), hell)
	var iw := (B - 10.) * b.innen / maxf(1., b.maxLeben); if iw > 1. and v > 0.: Bilder.kasten(schilder, Rect2(o + Vector2(5. + (B - 10.) * v - iw, 5), Vector2(iw, 14)), Color(.05, .72, .5))
	for i in ceili(b.maxTinte): var w := clampf(b.tinte - i, 0., 1.); Bilder.raute(schilder, o + Vector2(12. + i * 28., 42.), 11., w >= 1., Color(.05, .72, .5) if w >= 1. else schwarz, hell)
	for i in b.maxFlaschen: schilder.draw_circle(o + Vector2(B - 12. - i * 24., 42.), 9., schwarz); schilder.draw_circle(o + Vector2(B - 12. - i * 24., 42.), 6., hell if i < b.flaschen else schwarz)
	if sp.koop.hebt > 0.: var l := b if b.zustand == Ninja.TOT else sp.ninja; var p := blatt_ort(l.global_position + Vector3(0, 1.9, 0)); schilder.draw_arc(p, 30., 0., TAU, 40, schwarz, 14.); schilder.draw_arc(p, 30., -PI * .5, -PI * .5 + TAU * sp.koop.hebt / Koop.HEBT, 40, hell, 7.)
func blatt_ort(o: Vector3) -> Vector2: return sp.kam.unproject_position(o) / Vector2(get_window().get_visible_rect().size) * schilder.size
func _wurfbild(w: String, o: Vector2, g: float, c: Color) -> void:
	if w == "stern":
		var P := PackedVector2Array(); for i in 8: P.append(o + Vector2.from_angle(TAU * i / 8. - PI * .5) * (15. if i % 2 == 0 else 5.) * g)
		schilder.draw_colored_polygon(P, c); return
	if w == "nadel":
		for j in 3: var d := Vector2.UP.rotated((j - 1) * .34); var q := d.orthogonal() * 2.1 * g * (1. if c.r < .5 or c.r < .8 else 1.4); schilder.draw_colored_polygon(PackedVector2Array([o + Vector2(0, 11) - d * (g - 1.) * 8. + q, o + Vector2(0, 11) + d * 25. * (.5 + .5 * g), o + Vector2(0, 11) - d * (g - 1.) * 8. - q]), c)
		return
	var d := Vector2(.55, -.83); var q := d.orthogonal(); var b := 1.4 * g * (1. if c.r < .8 else 1.7); schilder.draw_colored_polygon(PackedVector2Array([o - d * 13. * g + q * b, o + d * 7. * g + q * b, o + d * 7. * g - q * b, o - d * 13. * g - q * b]), c)
	schilder.draw_colored_polygon(PackedVector2Array([o + d * 16. * g, o + d * 5. * g + q * 5. * g, o + d * 5. * g - q * 5. * g]), c); schilder.draw_colored_polygon(PackedVector2Array([o - d * 7. * g, o - d * 15. * g + q * 5. * g, o - d * 15. * g - q * 5. * g]), c)
func _taste(o: Vector2, s: String, hell: Color, schwarz: Color) -> void:
	var sf := Bilder.schrift("laut"); var b := sf.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x; schilder.draw_rect(Rect2(o + Vector2(-3, -19), Vector2(b + 26., 38)), schwarz); schilder.draw_rect(Rect2(o + Vector2(0, -16), Vector2(b + 20., 32)), hell); schilder.draw_string(sf, o + Vector2(10, 9), s, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, schwarz)
func _male() -> void:
	var gr := blatt.size; var schwarz := Color(.02, .02, .02); var hell := Color(.96, .955, .94); var rot := Color(.83, .02, .04)
	if kWeg > 0. and kZahl > 1:
		var zz := zahl(kZahl); var st := 1. + .55 * exp(-kT * 17.); var a := kWeg; var g := 84.; var n := zz.size() + 1.3; var o := Vector2(60, 302); blatt.draw_set_transform(o, dreh - .05, Vector2(st, st)); var L := n * g * .84 + 60
		blatt.draw_set_transform(Vector2.ZERO)
		_klecks(4 + kZahl % 4, o + Vector2(L * .42, 0), Vector2(L * 1.5, 210), Color(schwarz, a)); _klecks(5, o + Vector2(L * .3, 6), Vector2(L * 1.3, 180), Color(schwarz, a)); blatt.draw_set_transform(o, dreh - .05, Vector2(st, st)); var x := 28.
		for i in zz.size(): for d in 8: _glyph(zz[i], Vector2(x + i * g * .84, 0) + Vector2.from_angle(d * TAU / 8.) * 5., g, Color(schwarz, a))
		for i in zz.size(): _glyph(zz[i], Vector2(x + i * g * .84, 0), g, Color(hell if kZahl < 10 else rot, a))
		x += zz.size() * g * .84 - 8.; for i in 2: for d in 8: _glyph([14, 12][i], Vector2(x + i * 44, 11) + Vector2.from_angle(d * TAU / 8.) * 4., 48, Color(schwarz, a))
		for i in 2: _glyph([14, 12][i], Vector2(x + i * 44, 11), 48, Color(hell, a))
		blatt.draw_set_transform(Vector2.ZERO)
	# Die lange Leiste mit 14 Raeumen macht dem Balken eines Meisters Platz
	var meister := sp.gegner.any(func(g: Samurai) -> bool: return is_instance_valid(g) and g.boss)
	if sp.lauf.stufe > 0 and sp.lauf.modus != "werk" and not (meister and sp.lauf.modus != "bosse"): _weg(gr, schwarz, hell)
	var kunst := sp.lauf.siegelart()      # welches Siegel er traegt, hinter den Tuschestrichen
	if kunst != "": var o := Vector2(104. + 104. * sp.ninja.maxTinte, 116.); var nr: int = Lauf.GABEN[kunst][4]; blatt.draw_circle(o, 27., hell); blatt.draw_circle(o, 23., schwarz); _glyph(nr, o, 34., Color(.1, .85, .6))
	var beide := sp.lauf.siegelarten(); if beide.size() > 1: var o2 := Vector2(104. + 104. * sp.ninja.maxTinte + 46., 124.); var nr2: int = Lauf.GABEN[beide[(sp.lauf.siegelDran + 1) % beide.size()]][4]; blatt.draw_circle(o2, 19., hell); blatt.draw_circle(o2, 16., schwarz); _glyph(nr2, o2, 23., Color(.6, .6, .6))
	if Input.mouse_mode == VERSTECKT and not sp.stick: var p := blatt.get_local_mouse_position(); _klecks(2, p, Vector2(64, 64), Color(schwarz, 1)); blatt.draw_circle(p, 3., hell)

func _process(dt: float) -> void:
	sp.koop.horch_netz(); var e := dt / maxf(Engine.time_scale, .001); if not get_tree().paused: einbl.lauf(e); kT += e; bT += e; bildT += e
	if not post.is_empty() and not get_tree().paused: post[0]["t"] += e; if post[0]["t"] > 3.5: post.pop_front()
	if eT >= 0: eT += e
	if wahl.offen: kWeg = maxf(0., kWeg - e * 6.)      # die Karten haben Vorrang
	elif sp.kombo > 0: kZahl = sp.kombo; kWeg = 1.
	else: kWeg = maxf(0., kWeg - e * 1.8)
	var N_ := sp.ninja; bl.size.x = balkenbreite(); rahmen[0].size.x = bl.size.x + 60.; rahmen[1].size.x = 38. + 104. * N_.maxTinte; schilder.queue_redraw(); var w := float(N_.leben) / N_.maxLeben; nach = move_toward(nach, w, e * .35) if nach > w else w; var bm := bl.material as ShaderMaterial; bm.set_shader_parameter("wert", w); bm.set_shader_parameter("nach", nach); bm.set_shader_parameter("innen", N_.innen / N_.maxLeben)
	for i in 5: tropfen_[i].visible = i < int(N_.maxTinte + .1); var v := clampf(sp.ninja.tinte - i, 0, 1); var t := tropfen_[i].material as ShaderMaterial; t.set_shader_parameter("wert", v); t.set_shader_parameter("nach", v); t.set_shader_parameter("farbton", Vector3(.0, .62, .42) if v >= 1. else Vector3.ONE * .3); tropfen_[i].scale = Vector2.ONE * (1. + .5 * blink * (1. if v >= 1. else 0.)); blink = maxf(0., blink - e * .7)
	tkT += e
	if sp.getoetet_n > 3 or sp.lauf.zeit > 25.: hinweis = maxf(0, hinweis - e * .5)
	var neu_: Array = []; var za := 1.
	if eT >= 0. or sp.lauf.phase in [Lauf.WAHL, Lauf.WECHSEL]: za = 0.      # die Kartenwahl bringt ihren Hinweis selbst mit
	elif not sp.lauf.nah.is_empty(): za = 0.
	elif sp.lauf.phase == Lauf.TORE or sp.lauf.phase == Lauf.ORT: neu_ = [_t("laufen", "walk through a gate" if sp.lauf.phase == Lauf.TORE else "look around, then take the gate")]
	else:
		neu_ = _lehre(); if neu_.is_empty() and hinweis > 0. and not Finger.an and sp.ninja.zustand != Ninja.SZENE: neu_ = [_t("laufen", "move"), _t("hieb", "strike"), _t("wache", "guard"), _t("sprung", "dash"), _t("iai", "seal"), _t("trank", "drink")] + ([_t("ruf", "call")] if sp.begleiter.gilt() else []); za = hinweis
	if neu_.is_empty(): za = 0.
	elif zeilA < .05 or neu_.size() == zeilen.size(): zeilen = neu_
	else: za = 0.
	zeilA = move_toward(zeilA, za, e * 7.); ende_.lauf(eT)
	if get_tree().paused: sp.klang.dumpf = 1.
	if not sp.pruefung: var soll := Input.MOUSE_MODE_VISIBLE if zeiger() else VERSTECKT; if Input.mouse_mode != soll: Input.mouse_mode = soll
	var still := 1. - clampf(sp.kamF * 1.6, 0., 1.) if sp.kamSoll > .5 else 1.; if eT > Endseite.AB: still = 0.
	if foto.offen or manga.offen:
		for c in tropfen_: c.visible = false
		return
	if sp.lauf.gedenken != null and not sp.lauf.gedenken.kampf(): still = 0.; for c in tropfen_: c.visible = false
	blatt.self_modulate.a = still; bl.visible = still > .4
	for c in rahmen: c.visible = still > .4
	for c in tropfen_: c.visible = c.visible and still > .4
	zeilA *= 1. if still * (1. - sp.blick) > .5 else 0.; blatt.queue_redraw()

# Alles weg bis auf den Fotomodus, und nachher genau wie vorher
var _weg_ := {}
func nurFoto(ja: bool) -> void:
	if ja:
		_weg_ = {}; for c in get_children(): if c != foto and c != manga and (c is CanvasItem or c is CanvasLayer): _weg_[c] = c.get("visible"); c.set("visible", false)
	else: for c: Variant in _weg_: if is_instance_valid(c): (c as Node).set("visible", _weg_[c])
func _menue_bau() -> void:
	var schalter := func(k: String) -> Callable: return func(_d := 0) -> void: Einst.setze(sp, k, not Einst.w[k])
	var regler := func(k: String) -> Callable: return func(d: int) -> void: Einst.setze(sp, k, clampi(int(Einst.w[k]) + d, 0, 10))
	var rund := func(k: String) -> Callable: return func() -> void: Einst.setze(sp, k, (int(Einst.w[k]) + 1) % 11)
	var zahl_ := func(k: String) -> Callable: return func() -> int: return int(Einst.w[k])
	var stufe := func(k: String, n: int) -> Callable: return func(d := 1) -> void: Einst.setze(sp, k, posmod(int(Einst.w[k]) + d, n))
	var wort := func(k: String, ja: String, nein: String) -> Callable: return func() -> String: return ja if Einst.w[k] else nein
	m.sp = sp; m.seiten = {"pause": [["Resume", func() -> void: menue(false)], ["New run", func() -> void: menue(false); sp.neu()], ["The Studio", func() -> void: menue(false); sp.ins_atelier(), func() -> String: return "this run waits for you" if sp.lauf.gehalten else ""], ["Two players", func() -> void: m.zeige("koop"), func() -> String: return "on" if sp.koop.an else "off"], ["Settings", func() -> void: m.zeige("einst")], ["Title screen", func() -> void: menue(false); wische(sp.zum_titel), func() -> String: return "this run waits for you" if sp.lauf.gehalten else ""], ["Photo mode", func() -> void: menue(false); foto.auf()], ["Last finisher", func() -> void: if sp.film.da(): menue(false); foto.auf(true), func() -> String: return "again, slowly" if sp.film.da() else "none in this room"], ["Quit", func() -> void: get_tree().quit(), func() -> String: return "this run waits for you" if sp.lauf.gehalten else ""]],
		"einst": [["Music", rund.call("musik"), zahl_.call("musik"), regler.call("musik"), "Drums, flute and strings."], ["Effects", rund.call("effekte"), zahl_.call("effekte"), regler.call("effekte"), "Steel, steps and everything wet."], ["Voices", rund.call("stimmen"), zahl_.call("stimmen"), func(d: int) -> void: regler.call("stimmen").call(d); sp.klang.mund.sprich.callv([["heron", "Come. The moon is waiting."], ["brush", "Faster, darling."], ["gate", "Nobody passes."], ["knife", "Less."]].pick_random()), "Everyone speaks Japanese, in talk and in battle."], ["Screen shake", rund.call("wackeln"), zahl_.call("wackeln"), regler.call("wackeln"), "How hard the page shakes when a blow lands."],
			["Flashes", schalter.call("blitze"), wort.call("blitze", "on", "off"), schalter.call("blitze"), "Inverted frames on heavy blows. Turn off if flicker bothers you."], ["Last page", schalter.call("seite"), wort.call("seite", "on", "off"), schalter.call("seite"), "After every master, the killing blow once more, as a manga page you can keep."], ["Controls", func() -> void: m.zeige("tasten"), func() -> String: return "%s, %s ..." % [Tasten.name("hieb", 0), Tasten.name("wache", 0)], Callable(), "Every key and button, yours to change."], ["Assists", func() -> void: m.zeige("hilfen"), func() -> String: return "on" if Einst.w["hilf_haut"] or Einst.w["halten"] or int(Einst.w["hilf_tempo"]) + int(Einst.w["hilf_fenster"]) > 0 else "off", Callable(), "More time, a wider guard, a softer road. Nothing is taken away for it."],
			["Profile", func() -> void: sicher = ""; profilWort = ""; _profil_bau(); m.zeige("profil"), func() -> String: return "copies, updates", Callable(), "Automatic copies of your progress, a file to take along, and new versions."],
			["Text size", stufe.call("schrift", 3), func() -> String: return ["normal", "large", "largest"][int(Einst.w["schrift"])], stufe.call("schrift", 3), "How big sentences are written: hints, cards and everyone who talks."], ["Motion", schalter.call("bewegung"), wort.call("bewegung", "captured", "hand-made"), schalter.call("bewegung"), "Motion capture, or the poses drawn by hand."], ["Paper", schalter.call("pergament"), wort.call("pergament", "parchment", "white"), schalter.call("pergament"), "The sheet everything is drawn on."], ["Picture", stufe.call("bild", 4), func() -> String: return Guete.NAMEN[int(Einst.w["bild"])], stufe.call("bild", 4), "How finely the page is drawn. By itself, it follows what your graphics card can manage."], ["Language", func(_d := 0) -> void: Einst.setze(sp, "sprache", "en" if Deutsch.an else "de"), func() -> String: return "Deutsch" if Deutsch.an else "English", func(_d := 0) -> void: Einst.setze(sp, "sprache", "en" if Deutsch.an else "de"), "English or German, for everything that is written."], ["Fullscreen", schalter.call("voll"), wort.call("voll", "on", "off"), schalter.call("voll"), "Fill the screen or play in a window."], ["Back", _zurueck, Callable(), Callable(), "Back to where you were."]]}
	var zu := ["Back", func() -> void: menue(false), Callable(), Callable(), "Back to where you were."]
	# Werkstatt: Freischaltungen, Schwuere, Schals. Prueffungen auf dem Titelbild
	var L: Array = []
	var bl: Array = []; for w: String in Werk.WERKE: (bl if w.begins_with("blatt") else L).append([Werk.WERKE[w][0], _schleife.bind(w), func() -> String: return "yours" if Werk.hat.has(w) else ("needs " + Werk.braucht(w) if not Werk.offen(w) else "%d pigment" % Werk.WERKE[w][2]), Callable(), Werk.WERKE[w][1]])
	L.append(["Loose Sheets", func() -> void: m.zeige("blaetter"), func() -> String: return "%d of 4" % Werk.hat.keys().filter(func(w: String) -> bool: return w.begins_with("blatt")).size(), Callable(), "Twenty gifts he crossed out. Five on every sheet."])
	m.seiten["werke"] = L + [zu]; m.seiten["blaetter"] = bl + [["Back", func() -> void: m.zeige("werke", L.size() - 1), Callable(), Callable(), "Back to the Grinding Stone."]]; L = []
	for i in Ausbau.KASSE.size(): L.append([Ausbau.KASSE[i][1], func() -> void: sp.klang.spiel("muenze" if Ausbau.kassenstufe() > i else "leer", Vector3.ZERO, -5.), func() -> String: return "yours" if Ausbau.kassenstufe() > i else "at %d mon" % Ausbau.KASSE[i][0], Callable(), Ausbau.KASSE[i][2]])
	m.seiten["kasse"] = L + [zu]; L = []
	for w: String in Werk.SCHWUERE: L.append([Werk.SCHWUERE[w][0], _schwoere.bind(0, w), func() -> String: return "sworn" if Werk.schwur.has(w) else "-" if Werk.schwoerbar(w) else "sealed", _schwoere.bind(w), func() -> String: return Werk.SCHWUERE[w][1] if Werk.schwoerbar(w) else "Win a run to break this seal."])
	m.seiten["schwuere"] = L + [zu]; L = []
	for i in 3: L.append([func() -> String: return Aushang.ALLE[Aushang.haengt[i][0]][0], func() -> void: var x := Aushang.hole(i); sp.klang.spiel("muenze" if x > 0 else "leer", Vector3.ZERO, -5.); sp.lauf.neue_orte(), func() -> String: var x: Array = Aushang.haengt[i]; return "take %d pigment" % Aushang.ALLE[x[0]][3] if Aushang.fertig(i) else "%d of %d" % [x[1], Aushang.ALLE[x[0]][2]], Callable(), func() -> String: var x: Array = Aushang.haengt[i]; return "%s  Worth %d pigment." % [Aushang.ALLE[x[0]][1] % Aushang.ALLE[x[0]][2], Aushang.ALLE[x[0]][3]]])
	m.seiten["aushang"] = L + [zu]; L = []
	for w: String in Werk.TEE: L.append([Werk.TEE[w][0], func() -> void: sp.klang.spiel("trank" if Werk.bestelle(w) else "leer", Vector3.ZERO, -5.); sp.ninja.gebaerde("trink" if Werk.tee == w else "", Atelier.TEE + Vector3(-.7, 0, -2.)); sp.lauf.neue_orte(), func() -> String: return "poured" if Werk.tee == w else "%d pigment" % Werk.TEE[w][1], Callable(), func() -> String: return str(Werk.TEE[w][2]) + ("  Press again to send it back." if Werk.tee == w else "")])
	m.seiten["tee"] = L + [zu]; L = []
	for w: int in Werk.SIEGEL: L.append([Werk.SIEGEL[w], func() -> void: Werk.siegel = w; Werk.sichere(); sp.klang.spiel("ting", Vector3.ZERO, -5., .7); if is_instance_valid(sp.lauf.atelier): sp.lauf.atelier.zeichne(); sp.lauf.neue_orte(), func() -> String: return "yours" if Werk.siegel == w else "", Callable(), "A new stone. The circle stays the same."])
	m.seiten["siegel"] = L + [zu]; L = []
	for w: String in Netsuke.WERT: L.append([Netsuke.WERT[w][0], _haenge.bind(w), func() -> String: return ("worn    " if Netsuke.haengt == w else "") + Lauf.roem(Netsuke.stufe(w)) if Netsuke.darf(w) else "locked", Callable(), Netsuke.zeile.bind(w)])
	m.seiten["netsuke"] = L + [zu]; L = []
	for w: String in Begleiter.WER: L.append([Begleiter.WER[w][0], func() -> void: sp.klang.spiel("zieh" if Begleiter.waehle(w) else "leer", sp.ninja.global_position, -6.); sp.lauf.neue_orte(), func() -> String: return ("walks with you    " if Werk.begleiter == w else "") + Lauf.roem(Begleiter.stufe(w)) if Begleiter.stufe(w) > 0 else "unknown", Callable(), Begleiter.zeile.bind(w)])
	m.seiten["freunde"] = L + [zu]; m.seiten["taten"] = [["Turn the page", func() -> void: m.blatt = (m.blatt + 1) % m.blaetter(), func() -> String: return "%d / %d" % [m.blatt + 1, m.blaetter()], func(d: int) -> void: m.blatt = posmod(m.blatt + d, m.blaetter()), ""], zu]
	var los := func(ueb: bool, wo: int, modus: String) -> Callable: return func() -> void: menue(false); sp.beginne(ueb, wo, modus)
	m.seiten["erinnerungen"] = []; for k: String in Erinnerung.ALLE: (m.seiten["erinnerungen"] as Array).append([Erinnerung.ALLE[k][0], _gedenke.bind(k), func() -> String: return ("played" if Erinnerung.gespielt.has(k) else "new") if Erinnerung.offen(k) else "sealed", Callable(), func() -> String: return str(Erinnerung.ALLE[k][1]) if Erinnerung.offen(k) else "N" + Erinnerung.braucht(k).substr(1) + "."])
	(m.seiten["erinnerungen"] as Array).append(zu)
	L = []; for i in Paar.ALLE.size(): L.append([(Paar.ALLE[i]["titel"] as String).capitalize(), _paar.bind(i), func() -> String: return (Endseite.uhr(Paar.zeit(i)) if Paar.zeit(i) > 0. else "-") if Paar.offen(i) else "sealed", Callable(), Paar.text.bind(i)])
	m.seiten["duo"] = L + [["Back", func() -> void: m.zeige("proben", 3), Callable(), Callable(), "Back to the trials."]]; L = []
	m.seiten["proben"] = [["Daily Scroll", los.call(false, Lauf.LAENGE, "tag"), func() -> String: return "best room %d" % Werk.beste["tagRaum"] if Werk.beste["tag"] == Time.get_date_string_from_system() else "not tried today", Callable(), "The same gates, gifts and weapon for everyone, new every day. Your best try runs beside you as a shadow."],
		["Weekly Scroll", los.call(false, Lauf.LAENGE, "woche"), func() -> String: return ("finished, best room %d" if Werk.beste["wocheSieg"] == Woche.jetzt() else "best room %d") % Werk.beste["wocheRaum"] if Werk.beste["woche"] == Woche.jetzt() else Woche.zeile(), Callable(), func() -> String: return "%s %s %d day%s left. Finishing it fills the Clothes Chest." % [Woche.REGELN[Woche.regeln()[0]][1], Woche.REGELN[Woche.regeln()[1]][1], Woche.rest(), "" if Woche.rest() == 1 else "s"]],
		["Trial of Masters", los.call(false, 3, "bosse"), func() -> String: return Endseite.uhr(Werk.beste["bosse"]) if float(Werk.beste["bosse"]) > 0. else "-", Callable(), "The Heron, the Gatekeeper and the Bell, one after the other."],
		["Two at Once", func() -> void: m.zeige("duo", 0), func() -> String: return "%d / %d" % [(Werk.beste["duo"] as Dictionary).size(), Paar.ALLE.size()], Callable(), "Two masters in one room. They take turns, until they do not."],
		["The Long Scroll", _rolle, func() -> String: return "best room %d" % Werk.beste["rolle"] if Werk.hat.has("rolle") else "locked", Callable(), "Rooms without end, a master every sixth. Unlock it at the Grinding Stone."],
		["Practice the Heron", los.call(true, Lauf.MITTE, ""), Callable(), Callable(), "Straight to the duel in the moonlit garden."], ["Practice the Gatekeeper", los.call(true, Lauf.TOR1, ""), Callable(), Callable(), "Straight to the duel in the Keep, with six gifts."], ["Practice the Bell", los.call(true, Lauf.LAENGE, ""), Callable(), Callable(), "Straight to the last duel, under water."], ["Practice the Pale Twin", func() -> void: menue(false); sp.beginne(true, Lauf.LAENGE, "", 1), Callable(), Callable(), "Straight to the summit. It fights with the gifts of your last run."], ["Practice the Puppeteer", func() -> void: menue(false); sp.beginne(true, Lauf.LAENGE, "", 2), Callable(), Callable(), "Straight to the last stage. Finish the puppets before you go for him."], ["Practice the Archivist", func() -> void: menue(false); sp.beginne(true, Lauf.LAENGE, "", 3), Callable(), Callable(), "Straight to the last shelf. Dash through the fire, never along it."], ["Practice the Regent", func() -> void: menue(false); sp.beginne(true, Lauf.LAENGE, "", 4), Callable(), Callable(), "Straight to the empty throne. Never strike into a bow."], ["Practice the Ferryman", func() -> void: menue(false); sp.beginne(true, Lauf.LAENGE, "", 5), Callable(), Callable(), "Straight to the crossing. Stand on wood when the bell rings."], ["Learn the Blade", los.call(true, 1, "lehre"), Callable(), Callable(), "The first lesson again: strike, dash, deflect, seal, finish."], zu]
	var art := func(d := 1) -> void: Einst.setze(sp, "knoepfe", posmod(int(Einst.w["knoepfe"]) + d, 3))
	var ein := ["Back", func() -> void: m.zeige("einst", 5), Callable(), Callable(), "Back to the settings."]; L = []
	for a: String in Tasten.NAMEN: L.append([Tasten.NAMEN[a], func() -> void: m.hoert = a, func() -> String: return "..." if m.hoert == a else Tasten.name(a, 0) + "\t{%s}" % pad(Tasten.name(a, 1)), Callable(), "Press the key, mouse button or controller button you want. Esc keeps the old one." if Tasten.STICK.has(a) == false else "Press the key you want. The left stick always works too. Esc keeps the old one."])
	m.seiten["tasten"] = L + [["Reset", func() -> void: Einst.setze(sp, "tasten", {}); Tasten.bau(), Callable(), Callable(), "Everything back to how it was."], ein]
	L = []
	for x: Array in [["Foe", "gegner"], ["Guise", "fassung"], ["How many", "zahl"], ["Only this blow", "hieb"], ["Weapon", "waffe"], ["Stance", "form"], ["Reforging", "umbau"], ["Seal", "siegel"], ["On your strike", "p0"], ["On your deflect", "p1"], ["On your dash", "p2"], ["On your seal", "p3"], ["Speed", "tempo"], ["Wounds", "wund"]]: L.append([x[0], Uebung.dreh.bind(x[1], 1), Uebung.wert.bind(x[1]), func(d: int) -> void: Uebung.dreh(x[1], d), Uebung.satz.bind(x[1])])
	m.seiten["ring"] = [["Begin", func() -> void: menue(false); sp.beginne(true, 99, "ring"), Callable(), Callable(), "Step out. Pause to change your mind or go home."]] + L + [zu]
	_profil_bau()
	var kfarbe := func(d := 1) -> void: var F := Werk.SCHALE.keys(); Einst.setze(sp, "koop_schal", F[posmod(F.find(Einst.w["koop_schal"]) + d, F.size())]); if sp.koop.an: sp.koop.b.farbe()
	var kwaffe := func(d := 1) -> void: var W: Array = [""] + Werk.WAFFEN.keys().filter(func(x: String) -> bool: return Werk.darf(x)); Einst.setze(sp, "koop_waffe", W[posmod(W.find(Einst.w["koop_waffe"]) + d, W.size())]); if sp.koop.an and not sp.koop.b.zustand in [Ninja.FINAL, Ninja.SZENE]: var war := sp.koop.als(sp.koop.b); sp.ninja.ruestung(""); sp.koop.als(war)
	m.seiten["koop"] = [["Second player", sp.koop.schalte, func() -> String: return "press a button on their controller" if sp.koop.wartet else "playing" if sp.koop.an else "nobody" if sp.koop.erlaubt() else "not here", Callable(), "One plays the ninja, one plays the shadow. Both need their own controller, or one takes the keyboard."],
		["Online", sp.koop.lade_ein, sp.koop.netz_wort, Callable(), "You play here, your friend in their own browser. They download nothing: you send a link, they send a code back."],
		["Their scarf", kfarbe, func() -> String: return Werk.SCHALE[Einst.w["koop_schal"]][0], kfarbe, "So nobody asks which one is theirs."],
		["Their weapon", kwaffe, func() -> String: return "the same as yours" if Einst.w["koop_waffe"] == "" else str(Werk.WAFFEN[Einst.w["koop_waffe"]]["name"]), kwaffe, "Any weapon from your rack."],
		["Back", func() -> void: sp.koop.wartet = false; _zurueck(3), Callable(), Callable(), "Fall, and the other can pick you up. Strike a broken foe together for a shared finisher."]]
	m.seiten["hilfen"] = [["Game speed", stufe.call("hilf_tempo", 4), func() -> String: return ["100%", "90%", "80%", "70%"][int(Einst.w["hilf_tempo"])], stufe.call("hilf_tempo", 4), "How fast fights run, for you and for them."],
		["Deflect window", stufe.call("hilf_fenster", 3), func() -> String: return ["normal", "wide", "very wide"][int(Einst.w["hilf_fenster"])], stufe.call("hilf_fenster", 3), "How early you may guard and still deflect."],
		["Guard", schalter.call("halten"), wort.call("halten", "press once", "hold"), schalter.call("halten"), "Hold the button, or press once to raise and once to lower."],
		["Steady hand", schalter.call("hilf_haut"), func() -> String: return "%d%% of hits" % roundi(sp.ruhige_hand() * 100.) if Einst.w["hilf_haut"] else "off", schalter.call("hilf_haut"), "Some hits cost nothing. Every defeat makes it a little more, up to 60%."],
		["Back", func() -> void: m.zeige("einst", 6), Callable(), Callable(), "Back to the settings."]]
	(m.seiten["tasten"] as Array).insert(12, ["Button symbols", art, func() -> String: return ["automatic", "PlayStation", "Xbox"][int(Einst.w["knoepfe"])], art, "Steam can pass a PS5 controller off as an Xbox one. Pick yours here."])
	if OS.has_feature("web"):      # Quit gibt es im Browser nicht, dafuer die Freigabe fuer PS5-Controller, siehe web/quelle/ps5.js
		(m.seiten["pause"] as Array).pop_back(); (m.seiten["tasten"] as Array).insert(13, ["PS5 controller", func() -> void: JavaScriptBridge.eval("window.PS5()"), func() -> String: return "connect", Callable(), "If yours does not respond over Bluetooth. Chrome and Edge only."])
	var cf := CanvasLayer.new(); cf.layer = 6; cf.process_mode = Node.PROCESS_MODE_ALWAYS; add_child(cf); finger.sp = sp; cf.add_child(finger)
	var c := CanvasLayer.new(); c.layer = 5; add_child(c); c.add_child(m)
func _schleife(w: String) -> void:
	sp.klang.spiel("bruch" if Werk.kaufe(w) else "leer", Vector3.ZERO, -5.); if sp.lauf.modus == "werk": sp.ninja.ruestung(Werk.waffe); sp.lauf._werkorte()
func _schwoere(_d: int, w: String) -> void:
	if not Werk.schwoerbar(w): sp.klang.spiel("leer", Vector3.ZERO, -5.); return
	if Werk.schwur.has(w): Werk.schwur.erase(w)
	else: Werk.schwur[w] = true
	Werk.sichere()
func _haenge(w: String) -> void:
	sp.klang.spiel("muenze" if Netsuke.haenge(w) else "leer", Vector3.ZERO, -5.); if sp.lauf.modus == "werk": sp.lauf._werkorte()
func _rolle() -> void:
	if Werk.hat.has("rolle"): menue(false); sp.beginne(false, 999, "rolle")
	else: sp.klang.spiel("leer", Vector3.ZERO, -5.)
# Kopien des Profils und neue Fassungen
var sicher := ""; var profilWort := ""
func _profil_bau() -> void:
	var L: Array = [["Copy to a file", func() -> void: var p := Sicherung.ausgabe(); profilWort = "nothing to copy yet" if p == "" else ("saved to your downloads" if OS.has_feature("web") else "saved to Documents / Sumi"); _profil_bau(), func() -> String: return profilWort, Callable(), "Everything you own in one file: save it, move it to another computer, or to the browser version."],
		["Load from a file", _lade_kopie, Callable(), Callable(), "Replaces this profile. The one you have now is copied first, so nothing is lost."]]
	var K := Sicherung.liste() if not sp.pruefung or Sicherung.ordner != "user://sicherung" else ([] as Array[String])
	for p in K.slice(0, 5): L.append([Sicherung.wann(p), _spiele_ein.bind(p), func() -> String: return "press again to return to it" if sicher == p else Sicherung.inhalt(p), Callable(), "An automatic copy. One is made at every start and after every run."])
	if K.is_empty(): L.append(["Automatic copies", func() -> void: pass, func() -> String: return "none yet", Callable(), "One is made at every start and after every run. The last twelve are kept."])
	if not OS.has_feature("web"):
		L.append(["Look for updates", func() -> void: Einst.setze(sp, "auffrischen", not Einst.w["auffrischen"]), func() -> String: return "at every start" if Einst.w["auffrischen"] else "only when asked", func(_d: int) -> void: Einst.setze(sp, "auffrischen", not Einst.w["auffrischen"]), "Asks GitHub once whether there is a newer version. Nothing about you is sent."])
		L.append(["Version " + Auffrischung.version(), func() -> void: sp.frisch.druecke(), func() -> String: return sp.frisch.satz(), Callable(), "Press to look, press again to install. The game starts again by itself, your profile stays."])
	L.append(["Back", func() -> void: m.zeige("einst", 7), Callable(), Callable(), "Back to the settings."]); m.seiten["profil"] = L;
	if m.visible and m.seite_ == "profil": m.zeige("profil", 0)
func _spiele_ein(p: String) -> void:
	if sicher != p: sicher = p; return
	sicher = ""; _uebernimm(FileAccess.get_file_as_string(p))
func _uebernimm(t: String) -> void:
	if Sicherung.lies(t): sp.profil_neu(); meldung("Profile loaded", "The one before it was copied first.")
	else: profilWort = "that is not a Sumi profile"; _profil_bau()
var _rueckruf: JavaScriptObject
func _lade_kopie() -> void:
	if OS.has_feature("web"):
		_rueckruf = JavaScriptBridge.create_callback(func(a: Array) -> void: _uebernimm(str(a[0]))); JavaScriptBridge.get_interface("window").SUMI_KOPIE = _rueckruf
		JavaScriptBridge.eval("(() => { const i = document.createElement('input'); i.type = 'file'; i.accept = '.sumi'; i.onchange = async () => { const f = i.files[0]; if (f && f.size < 4194304) window.SUMI_KOPIE(await f.text()); }; i.click(); })()"); return
	if DisplayServer.has_feature(DisplayServer.FEATURE_NATIVE_DIALOG_FILE): DisplayServer.file_dialog_show("Load a Sumi profile", OS.get_system_dir(OS.SYSTEM_DIR_DOCUMENTS) + "/Sumi", "", false, DisplayServer.FILE_DIALOG_MODE_OPEN_FILE, PackedStringArray(["*.sumi;Sumi profile"]), func(ja: bool, P: PackedStringArray, _f: int) -> void: if ja and not P.is_empty(): _uebernimm(FileAccess.get_file_as_string(P[0])))
func _zurueck(fokus := 4) -> void:
	if sp.titelbild: menue(false)
	else: m.zeige("pause", fokus)
# Solange die Menueseite offen ist, verschwindet die uebrige Anzeige, damit das angehaltene Bild sauber ist
func _gedenke(k: String) -> void:
	if not Erinnerung.offen(k): sp.klang.spiel("leer", Vector3.ZERO, -4.); return
	menue(false); sp.lauf.gedenkt = k; sp.beginne(true, 1, "erinnerung")
func menue(auf: bool, blatt_ := "pause") -> void:
	if auf: Einst.abgleich()
	get_tree().paused = auf; visible = not auf and not sp.titelbild; titelseite.visible = not auf and titelseite.offen; m.visible = auf; if auf: m.auf(blatt_); sp.klang.spiel("zieh", Vector3.ZERO, -9.)
func _input(e: InputEvent) -> void:
	if finger.ereignis(e): get_viewport().set_input_as_handled(); return
	if sp.koop.horcht(e): m.zeige("koop"); get_viewport().set_input_as_handled(); return
	sp.geraet(e)
	if manga.offen: manga.ereignis(e); get_viewport().set_input_as_handled(); return
	if foto.offen: foto.ereignis(e); get_viewport().set_input_as_handled(); return
	if waffen.offen: waffen.ereignis(e); get_viewport().set_input_as_handled(); return
	if heft.offen: heft.ereignis(e); get_viewport().set_input_as_handled(); return
	if kleider.offen: kleider.ereignis(e); get_viewport().set_input_as_handled(); return
	if chronik.offen: chronik.ereignis(e); get_viewport().set_input_as_handled(); return
	if (rede.offen or gesicht.offen or ausklang.offen) and not m.visible:      # wer redet, bekommt alle Tasten
		if rede.offen: rede.ereignis(e)
		elif gesicht.offen: gesicht.ereignis(e)
		else: ausklang.ereignis(e)
		get_viewport().set_input_as_handled(); return
	if rolle.offen and not m.visible: rolle.ereignis(e); get_viewport().set_input_as_handled(); return
	if not m.visible and not redet() and not wisch.visible and e.is_action_pressed("rolle") and sp.lauf.lehre != null: sp.lauf.lehre.ueberspringe(); get_viewport().set_input_as_handled(); return
	if not m.visible and not redet() and not wisch.visible and e.is_action_pressed("rolle") and sp.lauf.gedenken != null and not sp.lauf.gedenken.schluss: sp.lauf.gedenken.heim(); get_viewport().set_input_as_handled(); return
	if not m.visible and e.is_action_pressed("rolle") and rolle.darf(): rolle.auf(); get_viewport().set_input_as_handled(); return
	if not m.visible: return
	if m.hoert != "": m.hoere(e); get_viewport().set_input_as_handled(); return
	if e is InputEventJoypadButton and e.is_pressed() and (e as InputEventJoypadButton).button_index in [JOY_BUTTON_A, JOY_BUTTON_X]:      # Godots Bestaetigen kennt von sich aus keine Controllertaste
		get_viewport().set_input_as_handled(); m.bestaetige(); return
	var weg: bool = e.is_action_pressed("pause") or (e is InputEventJoypadButton and e.is_pressed() and (e as InputEventJoypadButton).button_index == JOY_BUTTON_B)
	if weg:
		get_viewport().set_input_as_handled()
		if m.seite_ == "einst": _zurueck()
		elif m.seite_ in ["tasten", "hilfen", "profil"]: m.zeige("einst", {"tasten": 5, "hilfen": 6, "profil": 7}[m.seite_])
		else: menue(false)
	if not weg and (e.is_action_pressed("ui_left") or e.is_action_pressed("ui_right")): if m.schiebe(-1 if e.is_action_pressed("ui_left") else 1): get_viewport().set_input_as_handled()
