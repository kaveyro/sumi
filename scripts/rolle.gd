class_name Rolle extends Control
# Die Rolle: oben der Weg durch den Lauf, darunter jede genommene Gabe mit Rang und Wirkung. Tab, M oder die Ansichtstaste, das Spiel steht so lange
const SCHWARZ := Color(.03, .03, .03); const HELL := Color(.96, .955, .945); const ROT := Color(.8, .02, .04); const SPALTEN := 3; const REIHEN := 6; const HOCH := 80.
# Farbe je Schule, dieselbe wie der Rahmen ihres Meisters
const REIHE := [Lauf.UMBAU, Lauf.SIEGELART, Lauf.KLINGE, Lauf.WIND, Lauf.LICHT, Lauf.BLUT, Lauf.HERZ, Lauf.NADEL, Lauf.PAAR, Lauf.MEISTER, Lauf.HAENDLER, Lauf.FUND, Lauf.FLUCH]
const VON := {Lauf.SIEGELART: "stamp", Lauf.LICHT: "stamp", Lauf.KLINGE: "knife", Lauf.WIND: "brush", Lauf.BLUT: "cinnabar", Lauf.HERZ: "paper", Lauf.NADEL: "needle", Lauf.HAENDLER: "seller", Lauf.UMBAU: "inkstone"}
const KURZ := {Lauf.KLINGE: "Blade", Lauf.WIND: "Wind", Lauf.LICHT: "Seal", Lauf.BLUT: "Blood", Lauf.HERZ: "Heart", Lauf.NADEL: "Thread", Lauf.ONI: "Oni", Lauf.RAST: "Rest", Lauf.KOENIG: "The Gate", Lauf.KRANICH: "The Heron", Lauf.HAENDLER: "Ink Seller", Lauf.DUELL: "Duel", Lauf.FLUCH: "Shrine", Lauf.GLOCKE: "The Bell", Lauf.DORF: "Village", Lauf.SCHNEE: "White Pass", Lauf.WEISS: "The Twin", Lauf.THEATER: "Theatre", Lauf.SPIELER: "Puppeteer", Lauf.BRAND: "Library", Lauf.ARCHIV: "Archivist", Lauf.HOF: "Court", Lauf.THRON: "The Regent", Lauf.MEER: "Sea", Lauf.FAEHRE: "Ferryman", Lauf.UNGEMALT: "Unpainted", Lauf.SHOGUN: "The Shogun", Lauf.MALER: "The Painter", Lauf.FREMDER: "Someone"}
var sp: Spiel; var offen := false; var t := 0.; var seite := 0; var laut := Bilder.schrift("laut"); var wort := Bilder.schrift("wort"); var _halt := false; var _stand := false
func _ready() -> void: set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_IGNORE; visible = false; z_index = 6
func darf() -> bool: return not sp.titelbild and not sp.vorbei and not sp.anzeige.redet() and sp.lauf.modus not in ["werk", "lehre", "erinnerung"] and sp.lauf.phase not in [Lauf.WECHSEL, Lauf.ENDE, Lauf.TITEL, Lauf.REDE]
func auf() -> void: offen = true; visible = true; t = 0.; seite = 0; _stand = get_tree().paused; get_tree().paused = true; sp.klang.spiel("zieh", Vector3.ZERO, -9., .8)
func zu() -> void: if offen: offen = false; visible = false; get_tree().paused = _stand; sp.klang.spiel("blink", Vector3.ZERO, -14.)
func ereignis(e: InputEvent) -> void:
	if Tasten.ja(e): zu(); return
	for a: String in ["rolle", "pause"]: if e.is_action_pressed(a): zu(); return
	if Knopf.seitlich(e) != 0: _blaettere(Knopf.seitlich(e))
	elif e.is_action_pressed("links"): _blaettere(-1)
	elif e.is_action_pressed("rechts"): _blaettere(1)
# Erst die fuenf Plaetze, auch die leeren ("_0" bis "_4"), dann alles andere nach Schule
func _ids() -> Array:
	var r := []; if sp.lauf.gaben.is_empty(): return r
	for i in 4: var k := sp.platz.auf(i); r.append(k if k != "" else "_%d" % i)
	var R: Array = sp.lauf.gaben.keys().filter(func(k: String) -> bool: return not Platz.WO.has(k)); R.sort_custom(func(x: String, y: String) -> bool: return REIHE.find(Lauf.GABEN[x][0]) < REIHE.find(Lauf.GABEN[y][0])); return r + R
func _seiten() -> int: return maxi(1, ceili(float(_ids().size()) / (SPALTEN * REIHEN)))
func _blaettere(d: int) -> void: if _seiten() > 1: seite = posmod(seite + d, _seiten()); sp.klang.spiel("blink", Vector3.ZERO, -12.)
func _process(dt: float) -> void: if offen: t += minf(dt / maxf(Engine.time_scale, .001), .05); queue_redraw()
static func ton(schule: int) -> Color: return Stimmen.LEUTE[VON[schule]][2] if VON.has(schule) else (Color(.95, .7, .2) if schule in [Lauf.PAAR, Lauf.MEISTER, Lauf.FUND] else ROT)
func _zeichen(nr: int, o: Vector2, g: float, f: Color) -> void: draw_texture_rect_region(Bilder.hol("zeichen"), Rect2(o - Vector2(g, g) * .5, Vector2(g, g)), Rect2((nr % 4) * 256, (nr / 4) * 256, 256, 256), f)
func _mitte(s: String, o: Vector2, g: int, f: Color, schrift: Font) -> void: draw_string(schrift, Vector2(o.x - 120., o.y), Deutsch.t(s), HORIZONTAL_ALIGNMENT_CENTER, 240., g, f)
# Welche Stationen die Karte zeigt: [Raum, Art], Art 0 = noch offen
func stationen() -> Array:
	var L := sp.lauf; var aus := []; var von := 1; var bis := L.ziel()
	if L.modus == "rolle": von = maxi(1, L.stufe - 9); bis = von + 13
	if L.tief: von = Lauf.TOR1 + 1
	for r in range(von, bis + 1):
		var a := 0
		if r <= L.route.size(): a = L.route[r - 1]
		elif L.modus == "bosse": a = [Lauf.KRANICH, Lauf.KOENIG, Lauf.GLOCKE][r - 1]
		elif L.modus == "rolle": a = Lauf.MEISTERARTEN[(r / 6 - 1) % 5] if r % 6 == 0 else 0
		else: a = {Lauf.MITTE: Lauf.KRANICH, Lauf.TOR1: Lauf.KOENIG, Lauf.MITTE2: Lauf.DUELL, Lauf.LAENGE: L.ende() if L.stufe > Lauf.TOR1 else 0, Lauf.TIEF - 1: Lauf.SHOGUN, Lauf.TIEF: Lauf.MALER}.get(r, 0)
		aus.append([r, a])
	return aus
func _draw() -> void:
	if not offen: return
	var L := sp.lauf; var a := 1. - pow(1. - clampf(t / .22, 0., 1.), 3.); var W := size.x; draw_rect(Rect2(Vector2.ZERO, size), Color(SCHWARZ, .9 * a))
	# Weg: ein abgerolltes Blatt
	var b := (W - 150.) * a; var x0 := W * .5 - b * .5; var y0 := 84.; var h := 330.; draw_rect(Rect2(x0, y0, b, h), HELL); for s: float in [x0, x0 + b]: draw_rect(Rect2(s - 17., y0 - 20., 34., h + 40.), SCHWARZ); draw_rect(Rect2(s - 9., y0 - 34., 18., h + 68.), ROT)
	if a > .96:
		var S := stationen(); var n := S.size(); var ort := func(i: int) -> Vector2: return Vector2(x0 + 100. + (b - 200.) * (i + .0) / maxf(n - 1, 1), y0 + 178. + 26. * sin(i * 1.15 + .4))
		if L.modus in ["", "tag", "woche"]:
			for G: Array in ([Lauf.GEBIETE[Lauf.WEGGEBIET[clampi(L.weg, 0, 5)]], Lauf.GEBIETE[4]] if L.tief else [Lauf.GEBIETE[0], Lauf.GEBIETE[Lauf.WEGGEBIET[clampi(L.weg, 0, 5)]] if L.stufe > Lauf.TOR1 else ["Six Roads", 9, 14]]): var p: Vector2 = ort.call(int(G[1]) - int(S[0][0])); draw_string(laut, Vector2(p.x - 40., y0 + 44.), Deutsch.t((G[0] as String).to_upper()), HORIZONTAL_ALIGNMENT_LEFT, -1, 30, SCHWARZ)
			var gr_ := Lauf.LAENGE - Lauf.TOR1 if L.tief else Lauf.TOR1; var tr: float = ((ort.call(gr_ - 1) as Vector2).x + (ort.call(gr_) as Vector2).x) * .5 + 8.; draw_dashed_line(Vector2(tr, y0 + 22.), Vector2(tr, y0 + h - 22.), Color(SCHWARZ, .35), 3., 10.)
		else: draw_string(laut, Vector2(x0 + 60., y0 + 44.), Deutsch.t("TRIAL OF MASTERS" if L.modus == "bosse" else "THE LONG SCROLL"), HORIZONTAL_ALIGNMENT_LEFT, -1, 30, SCHWARZ)
		for i in n - 1:
			var p: Vector2 = ort.call(i); var q: Vector2 = ort.call(i + 1); if int(S[i + 1][0]) <= L.stufe: Gesicht.zug(self, [p, (p + q) * .5 + Vector2(0, 7. * sin(i * 2.)), q], 13., Vector2.ZERO, 1., 1., 1., SCHWARZ)
			else: draw_dashed_line(p, q, Color(SCHWARZ, .4), 4., 9.)
		for i in n:
			var r: int = S[i][0]; var art: int = S[i][1]; var p: Vector2 = ort.call(i); var jetzt := r == L.stufe; var war := r < L.stufe; var meister := art in Lauf.MEISTERARTEN + [Lauf.SHOGUN, Lauf.MALER] or r == Lauf.MITTE2 and L.modus in ["", "tag", "woche"]; var g := 40. if jetzt or meister else 31.
			if jetzt: draw_circle(p, g + 9. + 2.5 * sin(t * 5.), ROT)
			if art == 0 and not war and not jetzt:
				if r == L.stufe + 1 and L.phase == Lauf.TORE and L.tore.size() > 0:      # offene Tore: das hier steht zur Wahl
					for k in L.tore.size(): var u := p + Vector2(0, (k - (L.tore.size() - 1) * .5) * 62.); draw_circle(u, 28., SCHWARZ); draw_circle(u, 25., HELL); draw_circle(u, 23., SCHWARZ); _zeichen(int(L.tore[k]["art"]), u, 31., HELL)
					_mitte("next", p + Vector2(0, 31. * L.tore.size() + 27.), 21, SCHWARZ, wort)
				else: draw_circle(p, 12., SCHWARZ); draw_circle(p, 8., HELL)
				continue
			draw_circle(p, g, SCHWARZ); if not war and not jetzt: draw_circle(p, g - 3., HELL); draw_circle(p, g - 6., SCHWARZ)
			_zeichen(art if art > 0 else 0, p, g * (1.35 if war or jetzt else 1.1), HELL if war or jetzt else Color(.62, .61, .6)); var nam: String = ("Duel" if L.stufe <= Lauf.TOR1 else L.duell()) if r == Lauf.MITTE2 and L.modus in ["", "tag", "woche"] else ("Start" if r == 1 and art == 0 else str(KURZ.get(art, ""))); _mitte(nam, p + Vector2(0, g + 30. + (26. if meister and r != Lauf.MITTE2 and wort.get_string_size(Deutsch.t(nam), HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x > 96. else 0.)), 22, SCHWARZ, wort)
			if jetzt: Bilder.kasten(self, Rect2(p.x - 74., p.y - g - 56., 148., 34.), ROT, 0.); _mitte("YOU ARE HERE", p + Vector2(0, -g - 31.), 20, HELL, laut)
	# Gaben
	var ids := _ids(); var oy := 492.; var ab := (1. - a) * 500.
	var s := "YOUR GIFTS"; var sb := laut.get_string_size(Deutsch.t(s), HORIZONTAL_ALIGNMENT_LEFT, -1, 40).x; Bilder.kasten(self, Rect2(92., oy - 36. + ab, sb + 60., 54.), HELL, 0.); draw_string(laut, Vector2(122., oy + 6. + ab), Deutsch.t(s), HORIZONTAL_ALIGNMENT_LEFT, -1, 40, SCHWARZ)
	var W_: Dictionary = Werk.WAFFEN[sp.ninja.waffe]; draw_string(wort, Vector2(sb + 190., oy + 4. + ab), Deutsch.t("%s%s     health %d of %d     %d mon%s" % [W_["name"], "     %s %s" % [Netsuke.WERT[Netsuke.haengt][0], Lauf.roem(Netsuke.stufe(Netsuke.haengt))] if Netsuke.gilt(L) else "", sp.ninja.leben, sp.ninja.maxLeben, L.mon, "     page %d of %d" % [seite + 1, _seiten()] if _seiten() > 1 else ""]), HORIZONTAL_ALIGNMENT_LEFT, -1, 26, HELL)
	if ids.is_empty(): draw_string(wort, Vector2(122., oy + 78. + ab), Deutsch.t("None yet. Clear the room to earn one."), HORIZONTAL_ALIGNMENT_LEFT, -1, 27, HELL)
	var br := (W - 200.) / SPALTEN; ids = ids.slice(seite * SPALTEN * REIHEN, (seite + 1) * SPALTEN * REIHEN); var re := maxi(ceili(float(ids.size()) / SPALTEN), 1)
	for i in ids.size():
		var o := Vector2(100. + (i / re) * br, oy + 36. + (i % re) * HOCH + ab); var id: String = ids[i]
		if id.begins_with("_"): draw_rect(Rect2(o, Vector2(br - 18., HOCH - 10.)), Color(.24, .24, .24), false, 2.); draw_string(laut, o + Vector2(84., 30.), Deutsch.t(Platz.NAMEN[int(id.substr(1))]), HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color(.5, .5, .5)); draw_string(wort, o + Vector2(84., 55.), Deutsch.t("Empty. Each master has one gift for it."), HORIZONTAL_ALIGNMENT_LEFT, -1, 19, Color(.5, .5, .5)); continue
		var G: Array = Lauf.GABEN[id]; var f := ton(G[0]); draw_rect(Rect2(o, Vector2(br - 18., HOCH - 10.)), Color(.11, .11, .11)); draw_rect(Rect2(o, Vector2(7., HOCH - 10.)), f); _zeichen(int(G[4]) if G.size() > 4 else int(G[0]), o + Vector2(46., 37.), 52., f.lightened(.25))
		draw_string(laut, o + Vector2(84., 25.), Deutsch.t((G[1] as String).to_upper()), HORIZONTAL_ALIGNMENT_LEFT, -1, 24, HELL); var nb := laut.get_string_size(Deutsch.t((G[1] as String).to_upper()), HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x
		if int(G[2]) > 1: for k in int(G[2]): Bilder.raute(self, o + Vector2(104. + nb + k * 21., 17.), 8.5, k < L.hat(ids[i]), f.lightened(.25), Color(.11, .11, .11))
		if Platz.WO.has(id): var pn: String = Platz.NAMEN[Platz.WO[id]]; var pb := laut.get_string_size(Deutsch.t(pn), HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x + 18.; draw_rect(Rect2(o + Vector2(br - 26. - pb, 6.), Vector2(pb, 22.)), HELL); draw_string(laut, o + Vector2(br - 17. - pb, 23.), Deutsch.t(pn), HORIZONTAL_ALIGNMENT_LEFT, -1, 16, SCHWARZ)
		var gr := Bilder.g(19.); var z: String = G[3]; while gr > 15 and wort.get_multiline_string_size(Deutsch.t(z), HORIZONTAL_ALIGNMENT_LEFT, br - 118., gr).y > 48.: gr -= 1
		draw_multiline_string(wort, o + Vector2(84., 45.), Deutsch.t(z), HORIZONTAL_ALIGNMENT_LEFT, br - 118., gr, 2, Color(.8, .79, .77))
	var T := [[sp.anzeige.pad("B") if sp.stick else Tasten.name("rolle", 0), "close"]]; if _seiten() > 1: T.append(["Stick" if sp.stick else "A  D", "turn the page"])
	sp.anzeige.tasten(self, T, Vector2(W * .5, size.y - 34.), a)
