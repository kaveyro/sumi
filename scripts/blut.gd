class_name Blut extends Node3D
# Blutkarte (bleibt liegen), fliegende Tropfen, Blutstoesse und Fontaenen.
const MASS := 36.; const PX := 4096; const MAX := 2200
var karte := SubViewport.new(); var maler := Node2D.new(); var _auftrag: Array = []; var _malte := false
var _pos := PackedVector3Array(); var _v := PackedVector3Array(); var _g := PackedFloat32Array(); var _rot := PackedByteArray(); var _n := 0
var mm := MultiMesh.new(); var _buf := PackedFloat32Array(); var _stoss: Array[MeshInstance3D] = []; var _stossT := PackedFloat32Array(); var _stossD := PackedFloat32Array(); var _si := 0
var quellen: Array[Dictionary] = []; var lachen: Array[Dictionary] = []; var grob := {}; var tropfen_gesamt := 0

func _ready() -> void:
	karte.size = Vector2i(PX, PX); karte.disable_3d = true; karte.render_target_clear_mode = SubViewport.CLEAR_MODE_ONCE; karte.render_target_update_mode = SubViewport.UPDATE_ONCE; karte.transparent_bg = false
	karte.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_LINEAR; add_child(karte)
	var h := ColorRect.new(); h.color = Color.BLACK; h.size = Vector2(PX, PX); karte.add_child(h);
	_grund = h; karte.add_child(maler); maler.material = Bilder.stoff("karte", 0, {"rausch": Bilder.hol("rausch")}); maler.draw.connect(_male)
	var k := SphereMesh.new(); k.radius = .5; k.height = 1.; k.radial_segments = 7; k.rings = 4; k.material = Bilder.stoff("tropfen", 5)
	mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.mesh = k; mm.instance_count = MAX; mm.visible_instance_count = 0; mm.custom_aabb = AABB(Vector3(-30, -5, -30), Vector3(60, 40, 60)); var mi := MultiMeshInstance3D.new(); mi.multimesh = mm; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(mi)
	_buf.resize(MAX * 16); _pos.resize(MAX); _v.resize(MAX); _g.resize(MAX); _rot.resize(MAX)
	var q := QuadMesh.new(); q.size = Vector2.ONE; q.material = Bilder.stoff("spritz", 6, {"bild": Bilder.hol("spritzer"), "rausch": Bilder.hol("rausch")})
	for i in 40: var m := MeshInstance3D.new(); m.mesh = q; m.visible = false; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(m); _stoss.append(m); _stossT.append(9.); _stossD.append(1.)
var _grund: ColorRect; var _bilder := 0

func _male() -> void:
	var tex := Bilder.hol("spritzer")
	for a: Array in _auftrag:
		var g: Vector2 = a[2]; maler.draw_set_transform(((Vector2(a[0].x, a[0].z) - ort) / MASS + Vector2(.5, .5)) * PX, a[1], g * PX / MASS); var i: int = a[3]
		maler.draw_texture_rect_region(tex, Rect2(-.5, -.5, 1, 1), Rect2((i % 4) * 512, (i / 4) * 512, 512, 512), a[4])
	_auftrag.clear()

var ort := Vector2.ZERO      # Mitte der Karte. Das Studio ist groesser als sie, dort liegt sie unter dem Uebungsplatz
# art 0..3 rund, 4..7 gerichtet (nach +x), -1 Tropfen
var boden := 1.      # Anteil des Blutes, der am Boden bleibt. Beim Boss wenig, damit die Ansagen lesbar sind
func fleck(o: Vector3, groesse: Vector2, art := -1, winkel := 0., schwelle := .3, dick := .3, rot := true) -> void:
	if rot and boden < 1. and randf() > boden: return
	_auftrag.append([o, winkel, groesse, maxi(art, 0), Color(1. if rot else 0., schwelle, dick, 1. if art >= 0 else 0.)])
	if rot and groesse.x * groesse.y > .02:
		var r := int(minf(groesse.x, 3.) / .5 / 2.); var c := Vector2i(floori(o.x * 2), floori(o.z * 2))
		for x in range(-r, r + 1):
			for y in range(-r, r + 1): grob[c + Vector2i(x, y)] = true
func nass(o: Vector3) -> bool: return grob.has(Vector2i(floori(o.x * 2), floori(o.z * 2)))

func tropfen(o: Vector3, v: Vector3, g: float, rot := true) -> void:
	var i := _n
	if _n >= MAX: i = randi() % MAX
	else: _n += 1
	_pos[i] = o; _v[i] = v; _g[i] = g; _rot[i] = 1 if rot else 0; tropfen_gesamt += 1

static func zufall() -> Vector3: return Vector3(randfn(0, 1), randfn(0, 1), randfn(0, 1)).limit_length(2.2)

# Blut spritzt in Hiebrichtung
func spritz(o: Vector3, richtung: Vector3, menge: float) -> void:
	for i in int(110 * menge): var s := randf() ** 2; tropfen(o + zufall() * .06, richtung * randf_range(1.5, 11.) * (.45 + .55 * menge) + zufall() * randf_range(.4, 2.1) + Vector3.UP * randf_range(.3, 3.6), .02 + .075 * s)
	for i in int(16 * menge): tropfen(o, richtung * randf_range(2, 9.) + zufall() * 2.2 + Vector3.UP * randf_range(0, 3.), randf_range(.02, .05), false)
	stoss(o + richtung * .45, richtung, 1.15 + .85 * menge, true, .26 + .08 * menge); stoss(o + richtung * .3, richtung, .9 + .7 * menge, false, .22)
	var w := atan2(richtung.z, richtung.x); fleck(Vector3(o.x, 0, o.z) + richtung * .7 * menge, Vector2(1.9, 1.5) * (.7 + .5 * menge), 4 + randi() % 4, w + randf_range(-.2, .2), .3, .25)
	if menge > .8: fleck(Vector3(o.x, 0, o.z) + richtung * 1.7 * menge, Vector2(2.7, 1.5) * randf_range(.8, 1.2), 4 + randi() % 4, w + randf_range(-.25, .25), .36, .2)

func stoss(o: Vector3, richtung: Vector3, groesse: float, rot: bool, dauer: float, echt := false) -> void:
	var m := _stoss[_si]; m.set_meta("echt", echt); _stossT[_si] = 0.; _stossD[_si] = dauer; _si = (_si + 1) % _stoss.size(); var kam := get_viewport().get_camera_3d(); var b := kam.global_basis; var r := Vector2(richtung.dot(b.x), richtung.dot(b.y)); var ger := r.length() > .15
	var dreh := r.angle() if ger else randf() * TAU; m.global_transform = Transform3D(b * Basis(Vector3.BACK, dreh + randf_range(-.2, .2)) * Basis.from_scale(Vector3(groesse, groesse * (1. if randf() < .5 else -1.), 1)), o + b.z * .6); m.visible = true
	m.set_instance_shader_parameter("nr", float(randi() % 4 + (4 if ger else 0))); m.set_instance_shader_parameter("rot", 1. if rot else 0.); m.set_instance_shader_parameter("t", 0.); m.sorting_offset = 1. if rot else 0.

# Aufgewirbelter Schnee
func schnee(o: Vector3, richtung: Vector3, groesse: float, dauer: float) -> void: var i := _si; stoss(o, richtung, groesse, false, dauer); _stoss[i].set_instance_shader_parameter("rot", -1.)
func quelle(knoten: Node3D, ort: Vector3, richtung: Vector3, dauer: float, kraft: float) -> void: quellen.append({"k": knoten, "o": ort, "r": richtung, "t": 0., "d": dauer, "s": kraft, "rest": 0.})
var auf_lache := Callable(); var steht := 0.
# Zwei Lachen laufen zusammen: eine Zunge aus Blut dazwischen
func bruecke(a: Vector3, b: Vector3, breit: float) -> void:
	var d := b - a; var l := d.length(); var w := atan2(d.z, d.x); for i in 3: var p := a.lerp(b, .25 + .25 * i); fleck(Vector3(p.x, 0, p.z), Vector2(l * .7 + breit * .5, breit * randf_range(.7, 1.)), -1, w, .1, .85)
# Loescht das Blut im Umkreis wieder vom Papier, innen bleibt bis rest stehen. Ein Rand aus Spritzern bleibt immer zurueck
func sauge(o: Vector3, r: float, rest: float) -> void:
	for i in 3: _auftrag.append([Vector3(o.x, 0, o.z), randf() * TAU, Vector2(r, r) * (1.9 + .15 * i), 0, Color(0., .02, 1., 0.)])
	var k := Vector2i(floori(o.x * 2), floori(o.z * 2)); var n := ceili(r * 1.6); for x in range(-n, n + 1): for y in range(-n, n + 1): if Vector2(x, y).length() < r * 1.9: grob.erase(k + Vector2i(x, y))
	if rest > 0.: lachen.append({"o": Vector3(o.x, 0, o.z), "g": rest * 1.5, "t": 0., "n": 12, "w": randf() * TAU, "a": randi() % 4})
	else: fleck(Vector3(o.x, 0, o.z), Vector2(r, r * .8), 4 + randi() % 4, randf() * TAU, .5, .3)
func lache(o: Vector3, groesse: float) -> void:
	if auf_lache.is_valid(): auf_lache.call(o, groesse)
	lachen.append({"o": Vector3(o.x, 0, o.z), "g": groesse, "t": 0., "n": 0, "w": randf() * TAU, "a": randi() % 4})

func leere() -> void:
	_n = 0; steht = 0.; quellen.clear(); lachen.clear(); grob.clear(); _auftrag.clear(); _grund.color = Color.BLACK; _grund.visible = true; _bilder = 0; _blass = 0

func _process(dt: float) -> void:
	# Blutkarte: der schwarze Grund wird nur im allerersten Bild gemalt
	_bilder += 1
	if _bilder == 4: _grund.visible = false; _grund.color = Color(0, 0, 0, .028)
	if _bilder > 4: _grund.visible = _blass > 0; _malte = _malte or _blass > 0; _blass = maxi(0, _blass - 1)
	for i in range(quellen.size() - 1, -1, -1):
		var q := quellen[i]; q["t"] += dt
		if q["t"] > q["d"] or not is_instance_valid(q["k"]): quellen.remove_at(i); continue
		var a: float = 1. - q["t"] / q["d"]; var puls := .35 + .65 * maxf(0., sin(q["t"] * 15.)) ** 2; q["rest"] += dt * 330. * q["s"] * a * puls; var k: Node3D = q["k"]; var o := k.global_transform * (q["o"] as Vector3); var r := (k.global_basis * (q["r"] as Vector3)).normalized()
		while q["rest"] > 1.: q["rest"] -= 1.; tropfen(o + zufall() * .035, r * randf_range(1.6, 5.2) * (.4 + .6 * a * puls) * sqrt(q["s"]) + zufall() * .45, randf_range(.022, .075))
	for i in range(lachen.size() - 1, -1, -1):
		var l := lachen[i]; l["t"] += dt
		if l["t"] > l["n"] * .11:
			l["n"] += 1; var u: float = l["n"] / 22.; var g: float = l["g"] * (.25 + .75 * (1. - (1. - u) ** 2)); fleck(l["o"], Vector2(g, g * .82), l["a"], l["w"], .5 - .1 * u, .75); fleck(l["o"], Vector2(g * .95, g * .78), -1, l["w"] + .4, .16 + .22 * (1. - u), .85); fleck((l["o"] as Vector3) + Vector3(cos(l["w"]), 0, sin(l["w"])) * g * .28, Vector2(g * .6, g * .5), -1, l["w"], .16 + .2 * (1. - u), .85)
			if l["n"] >= 22: lachen.remove_at(i)
	steht -= dt / maxf(Engine.time_scale, .001); if steht > 0.: dt *= .03      # nach einem grossen Finisher haengt das Blut kurz in der Luft
	var i := 0; var gr := Vector3(0, -17. * dt, 0); var kf := 1. - .9 * dt
	while i < _n:
		var v := (_v[i] + gr) * kf; var o := _pos[i] + v * dt
		if o.y < .05:
			var h := Vector2(v.x, v.z); var l := h.length(); var g := _g[i]; if g > .05 and randf() < .6: g *= randf_range(5., 9.); fleck(o, Vector2(g * (1. + minf(l * .08, .7)), g), randi() % 4 if l < 2.5 else 4 + randi() % 4, h.angle(), .3, .3, _rot[i] == 1)
			else: g *= randf_range(1.1, 2.1); fleck(o, Vector2(g * (1. + minf(l * .22, 1.9)), g), -1, h.angle(), .1, .3, _rot[i] == 1)
			_n -= 1; _pos[i] = _pos[_n]; _v[i] = _v[_n]; _g[i] = _g[_n]; _rot[i] = _rot[_n]; continue
		_pos[i] = o; _v[i] = v; var t := v.length(); var y := v / maxf(t, .001); var x := y.cross(Vector3.BACK).normalized(); var z := x.cross(y); var g := _g[i]; var s := g * (1. + minf(t * .3, 3.)); var b := i * 16
		_buf[b] = x.x * g; _buf[b + 1] = y.x * s; _buf[b + 2] = z.x * g; _buf[b + 3] = o.x; _buf[b + 4] = x.y * g; _buf[b + 5] = y.y * s; _buf[b + 6] = z.y * g; _buf[b + 7] = o.y; _buf[b + 8] = x.z * g; _buf[b + 9] = y.z * s; _buf[b + 10] = z.z * g; _buf[b + 11] = o.z
		if _rot[i] == 1: _buf[b + 12] = .56; _buf[b + 13] = .004; _buf[b + 14] = .01
		else: _buf[b + 12] = .01; _buf[b + 13] = .01; _buf[b + 14] = .01
		_buf[b + 15] = 1.; i += 1
	mm.visible_instance_count = _n
	if _n > 0: RenderingServer.multimesh_set_buffer(mm.get_rid(), _buf)
	for k in _stoss.size():
		if _stoss[k].visible:
			_stossT[k] += dt / maxf(Engine.time_scale, .001) if _stoss[k].get_meta("echt") else dt; var u := _stossT[k] / _stossD[k]; _stoss[k].set_instance_shader_parameter("t", u)
			if u >= 1.: _stoss[k].visible = false
	if _bilder < 5 or not _auftrag.is_empty() or _malte: _malte = not _auftrag.is_empty(); maler.queue_redraw(); karte.render_target_clear_mode = SubViewport.CLEAR_MODE_NEVER; karte.render_target_update_mode = SubViewport.UPDATE_ONCE

# Nach jeder Welle saugt das Papier das alte Blut ein Stueck weit auf. Nach drei Wellen ist es verschwunden.
var _blass := 0
func verblasse(wie := 12) -> void: _blass = wie
