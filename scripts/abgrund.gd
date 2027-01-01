class_name Abgrund extends Node3D
# Der Torwaechter schneidet Torhaus und Hof mit einem Hieb durch. Die rechte Haelfte rutscht ab, darunter liegt unbemaltes Papier.
# Die Ebene steht senkrecht: N ist ihre Richtung (x, z) zur fallenden Seite, D der Abstand vom Mittelpunkt. Der Shader tusche verwirft je Seite, was nicht dazugehoert
const N := Vector2(.9955, -.0948); const D := 1.939; const DAUER := 2.9
var sp: Spiel; var aktiv := false; var offen := false; var grenze := 99.; var glut := 0.; var t := -1.; var fall: Node3D; var klippe: MeshInstance3D; var wand := ShaderMaterial.new()

static func punkt(z: float) -> Vector3: return Vector3((D - N.y * z) / N.x, 0, z)
static func laengs() -> Vector3: return Vector3(-N.y, 0, N.x)
func halte(o: Vector3, r: float) -> Vector3:
	if not aktiv: return o
	var s := N.x * o.x + N.y * o.z - (grenze - r - .15); return o - Vector3(N.x, 0, N.y) * s if s > 0. else o

# Der Schnitt: alles steht noch, nur die Naht glueht. Wer auf der falschen Seite steht, wird herueber gedraengt
func schneide() -> void:
	zurueck(); aktiv = true; grenze = D + 9.; glut = 1.; fall = Node3D.new(); add_child(fall)
	for v: ShaderMaterial in sp.verdeck: v.set_shader_parameter("riss", Vector3(N.x, N.y, D))
	for m: MeshInstance3D in [sp.arenaM, sp.laubM]: var z := MeshInstance3D.new(); z.mesh = m.mesh; z.material_override = m.material_override; z.set_instance_shader_parameter("bruch", -1.); fall.add_child(z); m.set_instance_shader_parameter("bruch", 1.)
	if wand.shader == null: wand = Bilder.stoff("klippe", 0, {"rausch": Bilder.hol("rausch")})
	klippe = _wand(self); _wand(fall); _glut()
func _wand(eltern: Node3D) -> MeshInstance3D:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var a := punkt(-13.); var b := punkt(13.); var L := a.distance_to(b)
	for x: Array in [[a, 0., 0.], [b, L, 0.], [b, L, 5.], [a, 0., 0.], [b, L, 5.], [a, 0., 5.]]: st.set_uv(Vector2(x[1], x[2])); st.set_normal(Vector3(N.x, 0, N.y)); st.add_vertex((x[0] as Vector3) - Vector3(0, float(x[2]) + .02, 0))
	var m := MeshInstance3D.new(); m.mesh = st.commit(); m.material_override = wand; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; eltern.add_child(m); return m
func falle() -> void:
	t = 0.; offen = true; grenze = D; sp.kreise = sp.kreise.filter(func(k: Array) -> bool: return N.x * float(k[0]) + N.y * float(k[1]) < D + float(k[2])); sp._hindernisse(); sp.welt.jenseits(func(o: Vector3) -> bool: return N.x * o.x + N.y * o.z > D - .1)
	for b in sp.schnitt.stuecke: if N.x * b.position.x + N.y * b.position.z > D - .1: b.set_meta("t", 0.); b.freeze = false; b.sleeping = false; b.linear_velocity = Vector3(1.5, .5, 0)
	# Talismane auf der Seite fallen mit
	var mm := sp.zettel.multimesh; var L: Array[Transform3D] = []
	for i in mm.instance_count: var x := mm.get_instance_transform(i); if N.x * x.origin.x + N.y * x.origin.z > D: L.append(x); mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * .0001), Vector3(0, -40, 0)))
	var z := MultiMeshInstance3D.new(); z.multimesh = MultiMesh.new(); z.multimesh.transform_format = MultiMesh.TRANSFORM_3D; z.multimesh.mesh = mm.mesh; z.multimesh.instance_count = L.size(); z.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; fall.add_child(z); for i in L.size(): z.multimesh.set_instance_transform(i, L[i])
func zurueck() -> void:
	if not aktiv: return
	aktiv = false; offen = false; t = -1.; glut = 0.; grenze = 99.; if is_instance_valid(fall): fall.queue_free()
	if is_instance_valid(klippe): klippe.queue_free()
	fall = null; klippe = null; _glut(); for m: MeshInstance3D in [sp.arenaM, sp.laubM]: m.set_instance_shader_parameter("bruch", 0.)
# Einmal unter der Abdeckung zeichnen, damit im Kampf nichts nachgeladen wird
func probe() -> void: schneide(); grenze = 99.; if fall != null: fall.position = Vector3(3, -.5, 0)
func _glut() -> void:
	for v: ShaderMaterial in sp.verdeck: v.set_shader_parameter("riss_glut", glut)
	wand.set_shader_parameter("glut", glut)
func _process(dt: float) -> void:
	if not aktiv: return
	if grenze > D and grenze < 90.: grenze = maxf(D, grenze - dt * 24.)
	if glut > .12: glut = maxf(.12, glut - dt * (.0 if t < 0. else .22)); _glut()
	if t < 0. or not is_instance_valid(fall): return
	t += dt; var u := t / DAUER; var s := u * u; var ax := laengs(); var m := punkt(0.); var ab := Vector3(N.x, 0, N.y) * (.35 * smoothstep(0., .12, u) + 3.2 * s) + Vector3(0, -.3 * smoothstep(0., .1, u) - 15. * u ** 2.6, 0)
	fall.transform = Transform3D(Basis(), m + ab) * Transform3D(Basis(ax, -.62 * s), -m)
	if u < .55 and randf() < dt * 26.: var o := punkt(randf_range(-9., 9.)); sp.blut.stoss(o + Vector3(.5, .1, 0), Vector3.ZERO, randf_range(1.2, 2.6), false, .7); for i in 5: sp.blut.tropfen(o, Vector3(randf_range(.5, 3.), randf_range(1., 4.), randf_range(-1., 1.)), randf_range(.03, .09), false)
	if u > 1.: fall.queue_free(); fall = null
