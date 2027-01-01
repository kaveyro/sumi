class_name Tafel extends ColorRect
# Ein schraeges Manga-Feld mit dem Gesicht einer Figur, fuer Gespraeche und Karten
func _init() -> void: mouse_filter = MOUSE_FILTER_IGNORE; material = Bilder.stoff("einblendung", 0, {"rausch": Bilder.hol("rausch"), "spritzer": Bilder.hol("spritzer"), "dunkel": 0., "spiegel": 1.})
func setze(wer: String, mitte: Vector2, halb: Vector2, mass: float, neig := 0., schraeg := .18) -> void:
	var m := material as ShaderMaterial; var L: Array = Stimmen.LEUTE[wer]; var ton: Color = L[2]; size = (halb + Vector2(40. + absf(schraeg) * halb.y, 40. + absf(neig) * halb.x)) * 2.; position = mitte - size * .5
	for p: Array in [["gesicht", Bilder.hol("gesicht_" + L[1])], ["mass", size], ["halb", halb], ["neig", neig], ["schraeg", schraeg], ["bild", Vector2(1800, 720) * mass], ["rahmen", Vector3(ton.r, ton.g, ton.b)]]: m.set_shader_parameter(p[0], p[1])
func zeige(auf: float, t: float, ort: Vector2) -> void: var m := material as ShaderMaterial; m.set_shader_parameter("auf", auf); m.set_shader_parameter("t", t); m.set_shader_parameter("ort", ort); visible = auf > .01
