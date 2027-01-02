class_name Wahl extends Control
# Drei Karten zur Auswahl. Maus, Tasten 1-3, A/D und Schlag, oder Stick und X/A.
# Jede Karte wird doppelt so gross in ein eigenes Bild gemalt, damit sie als Ganzes kippen und zerschnitten werden kann.
const B := 420.; const H := 590.; const L := 56.; const RAND := 120.
const SZENE := {Lauf.KLINGE: ["gabe_klinge", 0], Lauf.WIND: ["gabe_wind", 1], Lauf.LICHT: ["gabe_licht", 2], Lauf.BLUT: ["gabe_blut", 3], Lauf.HERZ: ["gabe_herz", 4], Lauf.SIEGELART: ["gabe_licht", 2], Lauf.NADEL: ["gabe_klinge", 0], Lauf.FLUCH: ["gabe_blut", 3], Lauf.HAENDLER: ["gabe_herz", 4], Lauf.UMBAU: ["gabe_klinge", 0]}
const SCHWARZ := Color(.03, .03, .03); const HELL := Color(.96, .955, .945)
var sp: Spiel; var karten: Array[String] = []; var blatt: Array[ColorRect] = []; var feld: Array[SubViewport] = []; var grund: Array[ColorRect] = []; var tinte: Array[Control] = []; var text: Array[Control] = []; var schleier := ColorRect.new(); var kopf := Control.new(); var wahl := 0; var t := 0.; var an: Array[float] = [0., 0., 0.]; var maus := Vector2.ZERO; var offen := false; var genommen := -1; var gT := 0.; var meister := ""; var spruch := ""; var tafel := Tafel.new(); var laut := Bilder.schrift("laut"); var wort := Bilder.schrift("wort")

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_IGNORE; visible = false; schleier.material = Bilder.stoff("schleier"); schleier.set_anchors_and_offsets_preset(PRESET_FULL_RECT); schleier.mouse_filter = MOUSE_FILTER_IGNORE; add_child(schleier); add_child(tafel); tafel.visible = false
	for i in 3:
		var v := SubViewport.new(); v.size = Vector2i(int(B), int(H)) * 2; v.transparent_bg = true; v.disable_3d = true; v.render_target_update_mode = SubViewport.UPDATE_DISABLED; add_child(v); feld.append(v); var w := Control.new(); w.scale = Vector2(2, 2); w.size = Vector2(B, H); v.add_child(w)
		var g := ColorRect.new(); g.size = Vector2(B, H); g.material = Bilder.stoff("karte2d", 0, {"rausch": Bilder.hol("rausch"), "spritzer": Bilder.hol("spritzer"), "saat": i * .37}); w.add_child(g); grund.append(g)
		var z := Control.new(); z.material = Bilder.stoff("tusche2d", 0, {"rausch": Bilder.hol("rausch")}); z.draw.connect(_tinte.bind(i)); w.add_child(z); tinte.append(z); var x := Control.new(); x.draw.connect(_text.bind(i)); w.add_child(x); text.append(x)
		var c := ColorRect.new(); c.size = Vector2(B + RAND * 2., H + RAND * 2.); c.pivot_offset = c.size * .5; c.mouse_filter = MOUSE_FILTER_IGNORE; c.material = Bilder.stoff("kartenschnitt", 0, {"rausch": Bilder.hol("rausch"), "karte": v.get_texture(), "mass": c.size, "gr": Vector2(B, H)}); add_child(c); blatt.append(c)
	for s: Array in SZENE.values(): Bilder.hol(s[0])
	kopf.set_anchors_and_offsets_preset(PRESET_FULL_RECT); kopf.mouse_filter = MOUSE_FILTER_IGNORE; kopf.draw.connect(_kopf); add_child(kopf)

func auf(k: Array[String], wer := "", satz := "") -> void:
	meister = wer; spruch = satz; karten = k; offen = true; visible = true; Statistik.sah(sp.lauf, k); t = 0.; wahl = mini(1, k.size() - 1); genommen = -1; gT = 0.; an = [0., 0., 0.]; maus = get_local_mouse_position(); if satz != "" and wer != "": sp.klang.mund.sprich(wer, satz)
	for i in 3:
		blatt[i].visible = i < k.size(); if i >= k.size(): continue
		var G: Array = Lauf.GABEN[k[i]]; var s: Array = SZENE[int(G[0]) if SZENE.has(G[0]) else (int(G[4]) if G[0] == Lauf.MEISTER else int(G[5][0]))]; var m := grund[i].material as ShaderMaterial; m.set_shader_parameter("szene", Bilder.hol(s[0])); m.set_shader_parameter("art", s[1]); feld[i].render_target_update_mode = SubViewport.UPDATE_ALWAYS; (blatt[i].material as ShaderMaterial).set_shader_parameter("cut", 0.)
func zu() -> void:
	offen = false; visible = false
	for v in feld: v.render_target_update_mode = SubViewport.UPDATE_DISABLED
func nimm(i: int) -> void: if offen and genommen < 0 and i < karten.size(): genommen = i; wahl = i; gT = 0.

func _mitte(i: int) -> Vector2: var n := karten.size(); return Vector2(size.x * .5 + (i - (n - 1) * .5) * (B + L), size.y * .54 - 16. * an[i] + 900. * (1. if i % 2 == 0 else -1.) * exp(-maxf(0., t - i * .07) * 13.))
func _process(dt: float) -> void:
	if not offen: return
	var e := minf(dt / maxf(Engine.time_scale, .001), .05); t += e
	if genommen >= 0:
		gT += e; if gT > .42: var id := karten[genommen]; zu(); sp.lauf.nimm(id); return
	elif t > .35:
		var p := get_local_mouse_position()
		if not sp.stick and p.distance_to(maus) > 2.: maus = p; var u := _unter(p); if u >= 0: wahl = u
	var sm := schleier.material as ShaderMaterial; sm.set_shader_parameter("mass", size); sm.set_shader_parameter("auf", smoothstep(0., .18, t)); sm.set_shader_parameter("t", t)
	for i in karten.size():
		an[i] = move_toward(an[i], 1. if i == wahl else 0., e * 7.); var c := blatt[i]; var s := 1. + .045 * an[i] + (.09 * sin(minf(gT / .42, 1.) * PI) if genommen == i else 0.); c.scale = Vector2(s, s); c.position = _mitte(i) - c.pivot_offset; c.rotation = lerpf([-.022, .012, .024][i], -.012, an[i]) + .25 * (1. if i % 2 == 0 else -1.) * exp(-maxf(0., t - i * .07) * 11.)
		var g := grund[i].material as ShaderMaterial; g.set_shader_parameter("an", an[i]); g.set_shader_parameter("t", t if i == wahl else 0.); var b := c.material as ShaderMaterial; b.set_shader_parameter("cut", clampf(gT / .4, .001, 1.) if genommen >= 0 and genommen != i else 0.); b.set_shader_parameter("schatten", lerpf(8., 15., an[i])); tinte[i].queue_redraw(); text[i].queue_redraw()
	kopf.queue_redraw(); tafel.visible = meister != ""
	if meister != "": tafel.setze(meister, Vector2(maxf(size.x * .5 - (B * 1.5 + L) - 92., 122.), size.y * .6), Vector2(112., 190.), .56, 0., -.1); tafel.zeige(1. - pow(1. - clampf((t - .05) / .2, 0., 1.), 3.), t * .2, Vector2(4., 4. * sin(t * 1.3) - 10.))

func _unter(p: Vector2) -> int:
	for i in karten.size(): if Rect2(_mitte(i) - Vector2(B, H) * .5, Vector2(B, H)).has_point(p): return i
	return -1
var _halt := false      # Stick muss erst zurueck in die Mitte
func ereignis(e: InputEvent) -> void:
	if not offen or genommen >= 0 or t < .35: return
	var n := karten.size()
	if e is InputEventMouseButton:
		if (e as InputEventMouseButton).pressed and (e as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT: var u := _unter((e as InputEventMouseButton).position); if u >= 0: nimm(u)
		return
	if e is InputEventJoypadMotion:
		if (e as InputEventJoypadMotion).axis != JOY_AXIS_LEFT_X: return
		var x := (e as InputEventJoypadMotion).axis_value; if absf(x) < .35: _halt = false
		elif absf(x) > .55 and not _halt: _halt = true; wahl = (wahl + (1 if x > 0 else n - 1)) % n
		return
	var kr := Knopf.seitlich(e); if kr != 0: wahl = posmod(wahl + kr, n); return
	if e is InputEventKey and (e as InputEventKey).pressed:
		var k := (e as InputEventKey).physical_keycode; if k >= KEY_1 and k < KEY_1 + n: nimm(k - KEY_1); return
		if k == KEY_ENTER: nimm(wahl); return
	if e.is_action_pressed("iai") and sp.lauf.darf_neu(): sp.lauf.neu_ziehen(); return
	if e.is_action_pressed("links"): wahl = (wahl + n - 1) % n
	elif e.is_action_pressed("rechts"): wahl = (wahl + 1) % n
	elif Tasten.ja(e): nimm(wahl)

func _tinte(i: int) -> void:
	if i >= karten.size(): return
	var c := tinte[i]; var a := an[i]; var G: Array = Lauf.GABEN[karten[i]]; var nr: int = G[4] if G.size() > 4 else G[0]; var o := Vector2(74, 78); var g := 118. + 10. * a; var r := Rect2((nr % 4) * 256, (nr / 4) * 256, 256, 256); var bild := Bilder.hol("zeichen")
	for d in 12: c.draw_texture_rect_region(bild, Rect2(o + Vector2.from_angle(d * TAU / 12.) * 6.5 - Vector2(g, g) * .5, Vector2(g, g)), r, SCHWARZ)
	c.draw_texture_rect_region(bild, Rect2(o - Vector2(g, g) * .5, Vector2(g, g)), r, HELL)
func _text(i: int) -> void:
	if i >= karten.size(): return
	var c := text[i]; var g: Array = Lauf.GABEN[karten[i]]; var r := sp.lauf.hat(karten[i]); var name_ := (g[1] as String).to_upper(); var schule: String = Lauf.SCHILD.get(g[0], ["HEART"])[0]
	var sb := laut.get_string_size(Deutsch.t(schule), HORIZONTAL_ALIGNMENT_LEFT, -1, 21).x + 34.; Bilder.kasten(c, Rect2(28, 338, sb, 34), SCHWARZ, 4., HELL); c.draw_string(laut, Vector2(45, 363), Deutsch.t(schule), HORIZONTAL_ALIGNMENT_LEFT, -1, 21, HELL)
	if Platz.WO.has(karten[i]): var pn: String = Platz.NAMEN[Platz.WO[karten[i]]]; var px := 28. + sb + 8.; var pb := laut.get_string_size(Deutsch.t(pn), HORIZONTAL_ALIGNMENT_LEFT, -1, 19).x + 26.; Bilder.kasten(c, Rect2(px, 340, pb, 30), HELL, 3., SCHWARZ); c.draw_string(laut, Vector2(px + 13., 362), Deutsch.t(pn), HORIZONTAL_ALIGNMENT_LEFT, -1, 19, SCHWARZ)
	for k in int(g[2]): if int(g[2]) > 1: Bilder.raute(c, Vector2(384 - (int(g[2]) - 1 - k) * 27, 356), 11., k <= r)
	var s := 36; while s > 22 and laut.get_string_size(Deutsch.t(name_), HORIZONTAL_ALIGNMENT_LEFT, -1, s).x > B - 56.: s -= 1
	c.draw_string(laut, Vector2(28, 416), Deutsch.t(name_), HORIZONTAL_ALIGNMENT_LEFT, -1, s, SCHWARZ); var gr := Bilder.g(24.); while gr > 20 and wort.get_multiline_string_size(Deutsch.t(g[3]), HORIZONTAL_ALIGNMENT_LEFT, B - 56., gr).y > H - 454.: gr -= 1
	c.draw_multiline_string(wort, Vector2(28, 430. + gr), Deutsch.t(g[3]), HORIZONTAL_ALIGNMENT_LEFT, B - 56., gr, 4, SCHWARZ)
	if not sp.stick: Bilder.kasten(c, Rect2(B - 62, H - 54, 34, 32), SCHWARZ if i == wahl else HELL, 3., HELL if i == wahl else SCHWARZ); c.draw_string(laut, Vector2(B - 65, H - 30), Deutsch.t(str(i + 1)), HORIZONTAL_ALIGNMENT_CENTER, 38, 21, HELL if i == wahl else SCHWARZ)
func _kopf() -> void:
	var a := 1. - pow(1. - clampf(t / .22, 0., 1.), 3.); var s := "CHOOSE YOUR SEAL" if not karten.is_empty() and Lauf.GABEN[karten[0]][0] == Lauf.SIEGELART and sp.lauf.siegelart() == "" else ("A SECOND SEAL" if sp.lauf.zweitwahl else "CHOOSE YOUR CURSE" if not karten.is_empty() and Lauf.GABEN[karten[0]][0] == Lauf.FLUCH else ("TAKE THE MASTER'S ART" if not karten.is_empty() and Lauf.GABEN[karten[0]][0] == Lauf.MEISTER else "CHOOSE A GIFT"))
	if not karten.is_empty() and Lauf.GABEN[karten[0]][0] == Lauf.UMBAU: s = "REFORGE YOUR BLADE"
	elif meister != "": s = (Stimmen.LEUTE[meister][0] as String).to_upper()
	var hoch := 52. if spruch != "" else 0.; var b := laut.get_string_size(Deutsch.t(s), HORIZONTAL_ALIGNMENT_LEFT, -1, 50).x; var o := Vector2(size.x * .5 - b * .5 - 1400. * (1. - a), size.y * .54 - H * .5 - 88. - hoch); Bilder.kasten(kopf, Rect2(o + Vector2(-34, -52), Vector2(b + 68, 68)), SCHWARZ, 6., HELL); kopf.draw_string(laut, o, Deutsch.t(s), HORIZONTAL_ALIGNMENT_LEFT, -1, 50, HELL if meister == "" else (Stimmen.LEUTE[meister][2] as Color).lightened(.25))
	if spruch != "": var g := 27; var zb := wort.get_string_size(Deutsch.t(spruch), HORIZONTAL_ALIGNMENT_LEFT, -1, g).x; var q := Vector2(size.x * .5 - zb * .5 + 1400. * (1. - a), o.y + 58.); Bilder.kasten(kopf, Rect2(q + Vector2(-26, -32), Vector2(zb + 52, 46)), HELL, 4., SCHWARZ); kopf.draw_string(wort, q, Deutsch.t(spruch), HORIZONTAL_ALIGNMENT_LEFT, -1, g, SCHWARZ)
	# Unter den Karten: was das Wort bedeutet und was dafuer weichen muss
	if wahl < karten.size():
		var G: Array = Lauf.GABEN[karten[wahl]]; var w := Platz.wort(G[3]); var alt := sp.lauf.ersetzt(karten[wahl]); var Z: Array = []
		if alt != "": Z.append(["TAKES THE PLACE OF", "%s, and keeps its rank" % Lauf.GABEN[alt][1]])
		if w != "": Z.append([{"Mark": "MARKED", "Pin": "PINNED"}.get(w, w.to_upper()), Platz.WORTE[w][1]])
		if G[0] == Lauf.PAAR: Z.append(["PAIRED ART", "%s and %s together" % [(Lauf.SCHILD[G[5][0]][0] as String).capitalize(), (Lauf.SCHILD[G[5][1]][0] as String).capitalize()]])
		var ganz := 0.; for z: Array in Z: ganz += laut.get_string_size(Deutsch.t(z[0]), HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x + wort.get_string_size(Deutsch.t(z[1]), HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x + 84.
		var x := size.x * .5 - ganz * .5; var y := size.y * .54 + H * .5 + 50.
		for z: Array in Z:
			var b1 := laut.get_string_size(Deutsch.t(z[0]), HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x + 26.; var b2 := wort.get_string_size(Deutsch.t(z[1]), HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x + 30.; Bilder.kasten(kopf, Rect2(x + b1 - 8., y - 26., b2 + 8., 38), HELL, 3., SCHWARZ); Bilder.kasten(kopf, Rect2(x, y - 26., b1, 38), SCHWARZ, 3., HELL)
			kopf.draw_string(laut, Vector2(x + 13., y + 1.), Deutsch.t(z[0]), HORIZONTAL_ALIGNMENT_LEFT, -1, 22, HELL); kopf.draw_string(wort, Vector2(x + b1 + 14., y + 2.), Deutsch.t(z[1]), HORIZONTAL_ALIGNMENT_LEFT, -1, 24, SCHWARZ); x += b1 + b2 + 28.
	var h := "{Stick} {D-pad side}  choose     {%s}  take" % sp.anzeige._t("hieb", "")[0] if sp.stick else "Click a card, or press 1, 2 or 3"; if sp.lauf.darf_neu(): h += "     %s  second glance" % (("{%s}" if sp.stick else "%s") % sp.anzeige._t("iai", "")[0])
	var hb := Knopf.satzbreite(wort, h, 24); var u := Vector2(size.x * .5 - hb * .5, size.y - 40.); Bilder.kasten(kopf, Rect2(u + Vector2(-22, -28), Vector2(hb + 44, 40)), HELL, 3., SCHWARZ); Knopf.satz(kopf, wort, u, h, 24, SCHWARZ)
