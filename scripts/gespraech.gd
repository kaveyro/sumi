class_name Gespraech extends Control
# Ein Gespraech: Bild links, Sprechkasten unten, der Text laeuft ein. Schlag oder Sprung blaettert weiter, Esc oder Start ueberspringt.
# halt = das Spiel steht still, fuer Worte mitten im Kampf
const SCHWARZ := Color(.03, .03, .03); const HELL := Color(.96, .955, .945); const TEMPO := 52.
signal fertig
var sp: Spiel; var offen := false; var zeilen := PackedStringArray(); var i := 0; var t := 0.; var zT := 0.; var wer := ""; var danach := Callable(); var haelt_ := false; var tafel := Tafel.new(); var text := Control.new(); var laut := Bilder.schrift("laut"); var wort := Bilder.schrift("wort"); var toene := 0
func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_IGNORE; visible = false; z_index = 4; text.set_anchors_and_offsets_preset(PRESET_FULL_RECT); text.mouse_filter = MOUSE_FILTER_IGNORE; text.draw.connect(_male); add_child(tafel); add_child(text)
func auf(wer_: String, z: PackedStringArray, danach_ := Callable(), halt := false) -> void:
	wer = wer_; zeilen = z; i = 0; t = 0.; zT = 0.; toene = 0; danach = danach_; offen = true; visible = true; haelt_ = halt; if halt: get_tree().paused = true
	sp.klang.spiel("zieh", Vector3.ZERO, -12., 1.2); _setze()
func _setze() -> void: tafel.setze(wer, Vector2(410., size.y - 452.), Vector2(330., 235.), .76, -.035, .2)
func zu() -> void:
	if not offen: return
	offen = false; visible = false; if haelt_: get_tree().paused = false
	var d := danach; danach = Callable(); if d.is_valid(): d.call()
	fertig.emit()
func leere() -> void: danach = Callable(); if offen: zu()
func _ganz() -> bool: return zT * TEMPO >= Deutsch.t(zeilen[i]).length()
func weiter() -> void:
	if t < .2: return
	if not _ganz(): zT = 99.; return
	i += 1; zT = 0.; toene = 0
	if i >= zeilen.size(): i = zeilen.size() - 1; zu()
	else: sp.klang.spiel("blink", Vector3.ZERO, -18.)
func ereignis(e: InputEvent) -> void:
	if e.is_action_pressed("pause"): zu()
	elif e is InputEventKey and (e as InputEventKey).pressed and not e.is_echo() and (e as InputEventKey).physical_keycode in [KEY_ENTER, KEY_KP_ENTER]: weiter()
	elif Tasten.ja(e) or e.is_action_pressed("iai"): weiter()
func _process(dt: float) -> void:
	if not offen: return
	var e := minf(dt / maxf(Engine.time_scale, .001), .05); t += e; zT += e; var L := Stimmen.mensch(wer)
	var n := int(zT * TEMPO / 4.)
	if n > toene and zT < 90. and not _ganz():      # jede Figur hat ihre eigene Stimme ohne Worte, und wer keine hat, einen Laut
		toene = n; var zl := Deutsch.t(zeilen[i]); var b := zl.unicode_at(mini(n * 4, zl.length() - 1)); var spricht := Stimme.LEUTE.has(wer) and int(Einst.w["stimmen"]) > 0
		if spricht: if n % 3 == 1: Stimme.silbe(sp, wer, b, .16 if zl.ends_with("?") and n * 4 > zl.length() - 14 else 0.)
		if b > 64 and not spricht: sp.klang.spiel(L[3], Vector3.ZERO, -13., float(L[4]) * (.9 + .03 * (b % 8)))
	_setze(); var a := 1. - pow(1. - clampf(t / .18, 0., 1.), 3.); tafel.zeige(a, t * .25, Vector2(-260. * (1. - a) - 6. * minf(t, 4.), -26. + 4. * sin(t * 1.3))); text.queue_redraw()
func _male() -> void:
	if not offen: return
	var a := 1. - pow(1. - clampf((t - .04) / .2, 0., 1.), 3.); var b := size.x - 250.; var hoch := 176. + 130. * (Bilder.gross - 1.); var o := Vector2(125. + (1. - a) * size.x, size.y - 92. - hoch); var L := Stimmen.mensch(wer); var ton: Color = L[2]
	Bilder.kasten(text, Rect2(o + Vector2(12, 12), Vector2(b, hoch)), ton, 0., ton, .2); Bilder.kasten(text, Rect2(o, Vector2(b, hoch)), HELL, 6., SCHWARZ, .2)
	var s := (L[0] as String).to_upper(); var nb := laut.get_string_size(Deutsch.t(s), HORIZONTAL_ALIGNMENT_LEFT, -1, 38).x; Bilder.kasten(text, Rect2(o + Vector2(640., -38.), Vector2(nb + 56., 58.)), SCHWARZ, 5., HELL, .25); text.draw_string(laut, o + Vector2(668., 5.), Deutsch.t(s), HORIZONTAL_ALIGNMENT_LEFT, -1, 38, ton.lightened(.25))
	var z := Deutsch.t(zeilen[i]); var g := Bilder.g(35.); while g > 26 and wort.get_multiline_string_size(Deutsch.t(z), HORIZONTAL_ALIGNMENT_LEFT, b - 150., g).y > hoch - 32.: g -= 1
	var absatz := TextParagraph.new(); absatz.add_string(z, wort, g); absatz.width = b - 150.; var rest := int(zT * TEMPO); var y := o.y + 62.
	for k in absatz.get_line_count():      # erst umbrechen, dann einlaufen lassen, sonst springen Woerter in die naechste Zeile
		var r := absatz.get_line_range(k); var stueck := z.substr(r.x, r.y - r.x); text.draw_string(wort, Vector2(o.x + 62. - k * 8., y), stueck.substr(0, clampi(rest - r.x, 0, stueck.length())), HORIZONTAL_ALIGNMENT_LEFT, -1, g, SCHWARZ); y += g * 1.3
	if _ganz(): var q := o + Vector2(b - 54., hoch - 34. + 5. * sin(t * 6.)); text.draw_colored_polygon(PackedVector2Array([q + Vector2(-13, -8), q + Vector2(13, -8), q + Vector2(0, 11)]), SCHWARZ)
	for k in zeilen.size(): if zeilen.size() > 1: Bilder.raute(text, o + Vector2(b - 60. - (zeilen.size() - 1 - k) * 24., 18.), 8., k <= i)
	sp.anzeige.tasten(text, [sp.anzeige._t("hieb", "next"), [sp.anzeige.pad("Start") if sp.stick else "Esc", "skip"]], Vector2(size.x - 300., size.y - 42.), a)
