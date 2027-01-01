class_name Hieb extends MeshInstance3D
static var _netz: ArrayMesh
var t := 0.; var dauer := .3; var wer: Node3D; var m: ShaderMaterial; var ab := Vector3.ZERO; var flug := Vector3.ZERO; var halt := 0.
static func netz_() -> ArrayMesh:
	if _netz == null:
		var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var N_ := 96
		for i in N_ + 1: for j in 5: st.set_uv(Vector2(float(i) / N_, j / 4.)); st.add_vertex(Vector3(i, j, 0) * .01)
		for i in N_: for j in 4: var a := i * 5 + j; for k: int in [a, a + 1, a + 5, a + 1, a + 6, a + 5]: st.add_index(k)
		_netz = st.commit(); _netz.custom_aabb = AABB(Vector3(-12, -4, -12), Vector3(24, 8, 24))
	return _netz
static func neu(eltern: Node, w: Node3D, basis_: Basis, hoehe: float, von: float, bis: float, radius: float, breite: float, d := .3, gerade := 0.) -> Hieb:
	var h := Hieb.new(); h.mesh = netz_(); h.wer = w; h.dauer = d; h.ab = Vector3(0, hoehe, 0); h.cast_shadow = SHADOW_CASTING_SETTING_OFF
	h.m = Bilder.stoff("hieb", 4, {"pinsel": Bilder.hol("pinsel"), "von": deg_to_rad(von), "bis": deg_to_rad(bis), "radius": radius, "breite": breite, "saat": randf(), "gerade": gerade}); h.material_override = h.m; eltern.add_child(h); h.global_transform = Transform3D(basis_, w.global_position + h.ab); return h
func faerbe(c: Vector3) -> void: m.set_shader_parameter("ton", c); m.set_shader_parameter("gefaerbt", 1.)
func blutig() -> void: m.set_shader_parameter("rot", 1.)
func _process(dt: float) -> void:
	t += dt / dauer; if halt > 0. and t > .28: halt -= dt; t = .28      # bleibt stehen, bis ihn jemand loslaesst
	global_position += flug * dt; m.set_shader_parameter("t", t)
	if t < .35 and is_instance_valid(wer) and float(m.get_shader_parameter("gerade")) <= 0.: global_position = wer.global_position + ab
	if t >= 1.: queue_free()
