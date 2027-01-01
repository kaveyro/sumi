class_name Modell
# Liest die .bin-Modelle aus Blender und baut Netze daraus.
static var _roh := {}
static var _netze := {}

static func gibt(name: String) -> bool: return _roh.has(name) or FileAccess.file_exists("res://modelle/%s.bin" % name)
static func lade(name: String) -> Dictionary:
	if _roh.has(name): return _roh[name]
	var f := FileAccess.open("res://modelle/%s.bin" % name, FileAccess.READ)
	var kopf: Dictionary = JSON.parse_string(f.get_buffer(f.get_32()).get_string_from_utf8())
	var b := f.get_buffer(f.get_length() - f.get_position()); var d := {"gruppen": PackedInt32Array(kopf["gruppen"]), "kopf": kopf}
	for k: String in kopf["felder"]:
		var e: Array = kopf["felder"][k]; var s := b.slice(int(e[0]), int(e[0]) + int(e[1]) * 4)
		if k in ["pos", "nrm"]: d[k] = s.to_vector3_array()
		elif k == "col": d[k] = s.to_color_array()
		elif k in ["bone", "idx"]: d[k] = s.to_int32_array()
		else: d[k] = s.to_float32_array()
	_roh[name] = d; return d

static func misch(a: String, b: String) -> Dictionary:
	var n := a + "+" + b
	if _roh.has(n): return _roh[n]
	var x := lade(a); var y := lade(b); var d := {"kopf": x["kopf"]}
	for k: String in ["pos", "nrm", "col", "bone", "gew", "gruppen"]: d[k] = x[k] + y[k]
	var off: int = x["pos"].size(); var tn: int = x["gruppen"].size(); var i2: PackedInt32Array = y["idx"].duplicate(); var t2: PackedFloat32Array = y["teil"].duplicate()
	for i in i2.size(): i2[i] += off
	for i in t2.size(): t2[i] += tn
	d["idx"] = x["idx"] + i2; d["teil"] = x["teil"] + t2; _roh[n] = d; return d

static func netz(name: String, d: Dictionary, haut := false) -> ArrayMesh:
	if _netze.has(name): return _netze[name]
	var m := bau(d["pos"], d["nrm"], d["col"], d["pos"], d["idx"], d["bone"] if haut else PackedInt32Array(), d["gew"] if haut else PackedFloat32Array())
	if haut: m.custom_aabb = AABB(Vector3(-2, -1, -2), Vector3(4, 4, 4))
	_netze[name] = m; return m

static func bau(p: PackedVector3Array, n: PackedVector3Array, c: PackedColorArray, ruhe: PackedVector3Array, idx: PackedInt32Array, bn := PackedInt32Array(), gw := PackedFloat32Array(), m: ArrayMesh = null) -> ArrayMesh:
	var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = p; a[Mesh.ARRAY_NORMAL] = n; a[Mesh.ARRAY_COLOR] = c; a[Mesh.ARRAY_CUSTOM0] = ruhe.to_byte_array().to_float32_array(); a[Mesh.ARRAY_INDEX] = idx
	if bn.size() > 0: a[Mesh.ARRAY_BONES] = bn; a[Mesh.ARRAY_WEIGHTS] = gw
	if m == null: m = ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, Mesh.ARRAY_CUSTOM_RGB_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT); return m
