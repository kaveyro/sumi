class_name Bilder
static var _b := {}
static func hol(n: String) -> Texture2D:
	if not _b.has(n):
		var i: Image = (load("res://texturen/%s.png" % n) as Texture2D).get_image()
		if i.is_compressed(): i.decompress()
		i.generate_mipmaps(); _b[n] = ImageTexture.create_from_image(i)
	return _b[n]
static func stoff(shader: String, prio := 0, par := {}) -> ShaderMaterial:
	if not _shader.has(shader): _shader[shader] = load("res://shader/%s.gdshader" % shader)      # festhalten, sonst wird er nach dem letzten Benutzer weggeworfen und beim naechsten Mal neu uebersetzt
	var m := ShaderMaterial.new(); m.shader = _shader[shader]; m.render_priority = prio
	for k: String in par: m.set_shader_parameter(k, par[k])
	return m
static var _s := {}; static var _shader := {}
# Schriften der Manga-Seiten: "laut" fuer Titel und Namen (Archivo Black, schmal gestellt mit werkzeug/schrift.py), "wort" fuer Saetze (Inter)
static func schrift(n: String) -> Font:
	if not _s.has(n):
		var v := FontVariation.new(); v.base_font = load("res://schrift/sumi-schmal.ttf" if n == "laut" else "res://schrift/inter.woff2"); if n != "laut": v.variation_opentype = {TextServerManager.get_primary_interface().name_to_tag("wght"): 600}
		_s[n] = v
	return _s[n]
# Schraeger Kasten, wie die Textkaesten im Manga
# Schriftgroesse der Saetze, einstellbar
static var gross := 1.
static func g(n: float) -> int: return roundi(n * gross)
static func kasten(c: CanvasItem, r: Rect2, farbe: Color, saum := 0., saumfarbe := Color.WHITE, neig := .22) -> void:
	var v := func(d: float) -> PackedVector2Array: var x := r.grow(d); var k := x.size.y * neig * .5; return PackedVector2Array([Vector2(x.position.x + k, x.position.y), Vector2(x.end.x + k, x.position.y), Vector2(x.end.x - k, x.end.y), Vector2(x.position.x - k, x.end.y)])
	if r.size.x < 1. or r.size.y < 1.: return
	if saum > 0.: c.draw_colored_polygon(v.call(saum), saumfarbe)
	c.draw_colored_polygon(v.call(0.), farbe)
# Rangzeichen: gefuellt = besessen
static func raute(c: CanvasItem, o: Vector2, g: float, voll: bool, farbe := Color(.03, .03, .03), grund := Color(.955, .95, .94)) -> void:
	for x: Array in [[g, farbe], [g - 3.5, grund]]: if x[0] == g or not voll: var k: float = x[0]; c.draw_colored_polygon(PackedVector2Array([o + Vector2(0, -k), o + Vector2(k, 0), o + Vector2(0, k), o + Vector2(-k, 0)]), x[1])
