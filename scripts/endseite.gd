class_name Endseite extends Control
# Letzte Seite eines Laufs: links das Schriftzeichen im Blut, rechts was geschah. Zahlen laufen hoch, danach Tasten.
const SCHWARZ := Color(.03, .03, .03); const HELL := Color(.96, .955, .945); const ROT := Color(.8, .02, .04); const AB := 1.
var sp: Spiel; var t := -1.; var tinte := Control.new(); var text := Control.new(); var laut := Bilder.schrift("laut"); var wort := Bilder.schrift("wort"); var gezaehlt := 0
func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_IGNORE; tinte.material = Bilder.stoff("tusche2d", 0, {"rausch": Bilder.hol("rausch")})
	for c: Control in [self, tinte, text]: c.set_anchors_and_offsets_preset(PRESET_FULL_RECT); c.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(tinte); add_child(text); draw.connect(_grund); tinte.draw.connect(_tinte); text.draw.connect(_male); visible = false
func lauf(x: float) -> void:
	t = x - AB; visible = t > 0.; if not visible: gezaehlt = 0; return
	queue_redraw(); tinte.queue_redraw(); text.queue_redraw()
	if gezaehlt < _zeilen().size() and t > .55 + gezaehlt * .13: gezaehlt += 1; sp.klang.spiel("parade" if gezaehlt == _zeilen().size() else "ting", Vector3.ZERO, -16., 1. + gezaehlt * .05)
func _raus(ab: float, d := .22) -> float: return 1. - pow(1. - clampf((t - ab) / d, 0., 1.), 3.)
func _kante(y: float) -> float: return size.x * .46 - .22 * (y - size.y * .5)
# Schwarze Haelfte faehrt von links herein, die rechte wird blass
func _grund() -> void:
	var H := size.y; var x := (1. - _raus(0.)) * -size.x * .3; var sieg := sp.lauf.sieg; draw_rect(Rect2(Vector2.ZERO, size), Color(HELL, .86 * _raus(.1, .5)))
	for z: Array in [[26., ROT if not sieg else Color(.98, .66, .16)], [12., HELL], [0., SCHWARZ]]: draw_colored_polygon(PackedVector2Array([Vector2(-10, -10), Vector2(_kante(-10.) + x + z[0], -10), Vector2(_kante(H + 10.) + x + z[0], H + 10.), Vector2(-10, H + 10.)]), z[1])
func _tinte() -> void:
	var a := _raus(.12, .15); if a <= 0.: return
	var o := Vector2(size.x * .235, size.y * .45); var s := 1. + .9 * exp(-maxf(t - .12, 0.) * 14.); var b := Bilder.hol("spritzer"); tinte.draw_set_transform(o, .3); tinte.draw_texture_rect_region(b, Rect2(-Vector2(600, 540), Vector2(1200, 1080)), Rect2(512, 0, 512, 512), Color(ROT, a)); tinte.draw_set_transform(o, 1.4); tinte.draw_texture_rect_region(b, Rect2(-Vector2(420, 420), Vector2(840, 840)), Rect2(1024, 0, 512, 512), Color(.55, .01, .03, a))
	tinte.draw_set_transform(o, -.06, Vector2(s, s)); var nr := 24 if sp.lauf.sieg else 11; var r := Rect2((nr % 4) * 256, (nr / 4) * 256, 256, 256); var z := Bilder.hol("zeichen")
	for d in 16: tinte.draw_texture_rect_region(z, Rect2(Vector2.from_angle(d * TAU / 16.) * 13. - Vector2(260, 260), Vector2(520, 520)), r, Color(SCHWARZ, a))
	tinte.draw_texture_rect_region(z, Rect2(-260, -260, 520, 520), r, Color(HELL, a)); tinte.draw_set_transform(Vector2.ZERO)
func _titel() -> Array:
	if sp.lauf.modus == "bosse": return ["THREE DOORS, ONE BLADE", "All masters down in %s." % uhr(sp.lauf.zeit)] if sp.lauf.sieg else ["THE MASTERS STAND", "Fell at master %d of 3." % sp.lauf.stufe]
	if sp.lauf.modus == "duo": return ["NOBODY LEFT TO TAKE TURNS", "Both of them down in %s." % uhr(sp.lauf.zeit)] if sp.lauf.sieg else ["TWO AGAINST ONE", "They take turns. Watch for the sign above both."]
	if sp.lauf.modus == "ring": return ["AGAIN", "Nothing was lost. Nothing here counts."]
	if sp.lauf.modus == "rolle": return ["THE PAPER ENDS HERE", "You reached room %d of the Long Scroll." % sp.lauf.stufe]
	if sp.uebung and sp.uebungRaum == Lauf.LAENGE and sp.uebungWeg == 2: return ["THE STRINGS ARE CUT", "Now do it with the road behind you."] if sp.lauf.sieg else ["THE SHOW GOES ON", "Finish his puppets while they hang. He stands alone only then."]
	if sp.uebung and sp.uebungRaum == Lauf.LAENGE and sp.uebungWeg == 1: return ["THE PAGE IS YOURS", "Now do it with the road behind you."] if sp.lauf.sieg else ["STILL WHITE", "Watch the shadow when it hides. It answers with your own gifts."]
	if sp.uebung and sp.uebungRaum == Lauf.LAENGE: return ["THE BELL IS SILENT", "Now do it with the road behind you."] if sp.lauf.sieg else ["IT STILL TOLLS", "Watch the rings on the water. Dash through, not away."]
	if sp.uebung and sp.uebungRaum < Lauf.TOR1: return ["THE HERON HAS FALLEN", "The garden is quiet again."] if sp.lauf.sieg else ["SHE STANDS ALONE", "Watch her feet. Deflect the feathers."]
	if sp.uebung: return ["THE GATE IS OPEN", "You are ready for the road."] if sp.lauf.sieg else ["THE GATE HOLDS", "Watch the gold. Deflect the rest."]
	if sp.lauf.sieg and sp.lauf.tief: return {"Finished the scroll": ["IT IS FINISHED", "Signed in the corner. It took forty years and one stranger."], "Took the brush": ["A NEW SHEET", "You left the face for last. You know how that goes."]}.get(sp.lauf.ausgang, ["IT IS NOT FINISHED", "That is how you can tell that it is alive."])
	if sp.lauf.sieg and sp.lauf.weg == 5: return ["THE FARE IS PAID", "The lantern went out. Somewhere a boat is turning around, and nobody is steering it."]
	if sp.lauf.sieg and sp.lauf.weg == 4: return ["NOBODY BOWS", "The court has taken off its faces. Underneath, everyone is waiting to be painted."]
	if sp.lauf.sieg and sp.lauf.weg == 3: return ["RETURNED, LATE", "The fire goes out by itself once nobody feeds it. One page is still warm. It has your name on it."]
	if sp.lauf.sieg and sp.lauf.weg == 2: return ["THE STRINGS ARE CUT", "The house is dark. Somewhere in the back row, one pair of hands is clapping."]
	if sp.lauf.sieg and sp.lauf.weg == 1: return ["THE PAGE IS YOURS", "Nothing was ever painted past this point. Your footprints are the first."]
	return ["THE BELL IS SILENT", "Past the last room there is only white. You walked into it."] if sp.lauf.sieg else ["YOUR INK RAN DRY", "%s walks off with your gifts. Room %d of %d." % [sp.lauf.folgen["namen"], sp.lauf.stufe, sp.lauf.ziel()] if sp.lauf.folgen.has("namen") and not Beiname.rache.is_empty() else "Fell in %s, room %d of %d." % [Lauf.RAEUME[sp.lauf.raum][1], sp.lauf.stufe, sp.lauf.ziel()]]
static func uhr(x: float) -> String: return "%d:%02d" % [int(x) / 60, int(x) % 60]
func _zeilen() -> Array: return ([["Pigment", "+%d" % sp.lauf.lohn, ""]] if not sp.uebung else []) + ([["In the till" if Ausbau.kassenstufe() >= Ausbau.KASSE.size() else "In the till, %d to go" % (int(Ausbau.KASSE[Ausbau.kassenstufe()][0]) - Ausbau.kasse), "+%d" % Ausbau.einlage, ""]] if Ausbau.gilt(sp.lauf) else []) + [["Slain", str(sp.getoetet_n), "tote"], ["Best chain", str(sp.besteKombo), ""], ["Deflections", str(sp.ninja.paraden), ""], ["Finishers", str(sp.ninja.finisher), ""], ["Hits taken", str(sp.ninja.erlitten), ""], ["Time in battle", uhr(sp.lauf.zeit), ""]]
func G_n() -> int: return sp.lauf.gaben.size()
func _male() -> void:
	var x := _kante(size.y * .19) + 74.; var y := size.y * .185; var T := _titel(); var f := size.x * (1. - _raus(.2)); var b := laut.get_string_size(Deutsch.t(T[0]), HORIZONTAL_ALIGNMENT_LEFT, -1, 84).x
	Bilder.kasten(text, Rect2(x + f - 20., y - 84., b + 64., 104.), SCHWARZ, 6., HELL, .22); text.draw_string(laut, Vector2(x + f + 8., y), Deutsch.t(T[0]), HORIZONTAL_ALIGNMENT_LEFT, -1, 84, HELL); text.draw_string(wort, Vector2(x + f - 8., y + 68.), Deutsch.t(T[1]), HORIZONTAL_ALIGNMENT_LEFT, -1, 30, Color(.15, .15, .15))
	var Z := _zeilen(); var ho := 68. if Z.size() < 8 else 60.; var y0 := y + 126.; var kl := G_n() > 8; var ab := 88. if not kl else 62.; var sp_n := 8 if not kl else 13; var ma := 1. if not kl else .68
	for i in Z.size():
		var u := _raus(.4 + i * .13); if u <= 0.: continue
		var xx := _kante(y0 + i * ho) + 90. + (1. - u) * 500.; var c := Color(SCHWARZ, u); var br := size.x - 170. - xx; text.draw_rect(Rect2(xx, y0 + i * ho + 16., br, 2.), Color(SCHWARZ, .25 * u)); text.draw_string(wort, Vector2(xx, y0 + i * ho), Deutsch.t(Z[i][0]), HORIZONTAL_ALIGNMENT_LEFT, -1, 31, c); text.draw_string(laut, Vector2(xx, y0 + i * ho + 3.), Deutsch.t(Z[i][1]), HORIZONTAL_ALIGNMENT_RIGHT, br, 44, c)
		if sp.lauf.neu_rekord and Z[i][2] == "tote": var q := Vector2(xx + 140., y0 + i * ho - 24.); Bilder.kasten(text, Rect2(q, Vector2(168, 32)), ROT, 0.); text.draw_string(laut, q + Vector2(14, 25), Deutsch.t("NEW BEST"), HORIZONTAL_ALIGNMENT_LEFT, -1, 24, HELL)
	var G := sp.lauf.gaben; var yg := y0 + Z.size() * ho + 26.; var ug := _raus(1.25)
	if ug > 0. and not G.is_empty():
		var i := 0
		for id: String in G:
			var ort := Vector2(_kante(yg) + 96. + (i % sp_n) * ab, yg + (i / sp_n) * ab * .82 + 14.); text.draw_colored_polygon(PackedVector2Array([ort + Vector2(0, -36) * ma, ort + Vector2(36, 0) * ma, ort + Vector2(0, 36) * ma, ort + Vector2(-36, 0) * ma]), Color(SCHWARZ, ug)); var nr: int = Lauf.bild(id); text.draw_texture_rect_region(Bilder.hol("zeichen"), Rect2(ort - Vector2(20, 20) * ma, Vector2(40, 40) * ma), Rect2((nr % 4) * 256, (nr / 4) * 256, 256, 256), Color(HELL, ug)); i += 1
	if t > .6: sp.anzeige.tasten(text, [[sp.anzeige._t("hieb", "")[0], "the studio" if sp.lauf.heim() else ("try again" if not sp.lauf.sieg else "once more")], [sp.anzeige.pad("Start") if sp.stick else "Esc", "menu"]] + ([[sp.anzeige._t("iai", "")[0], "straight back in" if sp.lauf.heim() else "the studio"]] if not sp.uebung else []), Vector2(size.x * .74, size.y - 70.), _raus(.6, .4))
