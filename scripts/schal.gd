class_name Schal extends MeshInstance3D
# Zwei Schalenden als Seile, mit haar = true die langen Straehnen unter dem Hut. Je laenger die Combo, desto mehr Blut zieht von der Spitze herauf.
const M := 15
var o: Array[PackedVector3Array] = []; var a: Array[PackedVector3Array] = []; var im := ImmediateMesh.new(); var rot := 0.; var zeit := 0.; var laenge := [1.95, 1.5]; var fuss := Vector3.INF; var haar := false
func _ready() -> void:
	mesh = im; top_level = true; material_override = Koerper.material().duplicate(); (material_override as ShaderMaterial).set_shader_parameter("schal", 1.); custom_aabb = AABB(Vector3(-40, -5, -40), Vector3(80, 20, 80))
	for s in 2: var p := PackedVector3Array(); p.resize(M); o.append(p); a.append(p.duplicate())
func folge(anker: Transform3D, ziel: float, dt: float) -> void:
	zeit += dt; rot = move_toward(rot, ziel, dt * (.9 if ziel > rot else .35)); global_transform = Transform3D.IDENTITY; var hk := anker * Vector3(0, .02, .1)
	if fuss == Vector3.INF or fuss.distance_to(hk) > 4.:
		for s in 2: for i in M: o[s][i] = hk + Vector3(.02 * i, -.05 * i, .03 * i); a[s][i] = o[s][i]
	fuss = hk; var n := clampi(ceili(dt / .008), 1, 6); var d := dt / n; im.clear_surfaces()
	for s in 2:
		var p := o[s]; var q := a[s]; var l: float = laenge[s] / (M - 1); var fu := anker * Vector3(-.03 + .06 * s, .0, .12)
		for k in n:
			var w := Vector3(3.2 + sin(zeit * 1.7 + s) * 2.2, .9 + sin(zeit * 2.9 + s * 2.) * 1.9, -.8 + sin(zeit * 2.3 + s * 1.3) * 2.6)
			for i in range(1, M):
				var v := (p[i] - q[i]) * (1. - 1.9 * d); q[i] = p[i]; var wl := Vector3(sin(zeit * 9. - i * .75 + s * 2.), cos(zeit * 7.5 - i * .9 + s), sin(zeit * 8. - i * .6)) * 3.4; p[i] += v.limit_length(.35) + (Vector3(0, -5.2, 0) + w + wl) * d * d
				if p[i].y < .1: p[i].y = .1
			p[0] = fu; q[0] = fu
			for z in 5:
				for i in range(1, M): var e := p[i] - p[i - 1]; var f := e * (1. - l / maxf(e.length(), .0001)); p[i - 1] += f * (0. if i == 1 else .5); p[i] -= f * (1. if i == 1 else .5)
				p[0] = fu
		o[s] = p; a[s] = q; im.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP); var seite := anker.basis.x
		for i in M:
			var u := float(i) / (M - 1); var t := (p[mini(i + 1, M - 1)] - p[maxi(i - 1, 0)]).normalized(); var x := (Vector3.UP * .8 + seite * .35 + Vector3(0, 0, -.5)); x = (x - t * t.dot(x)).normalized(); var nn := x.cross(t).normalized(); var tw := sin(u * 6. - zeit * 5. + s) * .5; x = x * cos(tw) + nn * sin(tw); nn = x.cross(t); var br := (.05 + .065 * sin(minf(u * 1.5, 1.) * PI * .5)) * (1. if i < M - 1 else .72) if not haar else .012 + .062 * pow(1. - u, .7) * minf(1., .55 + u * 3.)
			for e in 2: im.surface_set_normal(nn if nn.y > 0 else -nn); im.surface_set_color(Color(.97, .25, .77, u) if not haar else Color(.05, .7, .7, u)); im.surface_set_uv(Vector2(e, u * laenge[s])); im.surface_add_vertex(p[i] + x * br * (e * 2 - 1) + (t * .07 * (e if s == 0 else 1 - e) if i == M - 1 and not haar else Vector3.ZERO))
		im.surface_end()
	set_instance_shader_parameter("blut", rot)
