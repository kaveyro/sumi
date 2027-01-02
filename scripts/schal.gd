class_name Schal extends MeshInstance3D
# Zwei Schalenden als Seile, mit haar = true die langen Straehnen unter dem Hut. Je laenger die Combo, desto mehr Blut zieht von der Spitze herauf.
const M := 15
var o: Array[PackedVector3Array] = []; var a: Array[PackedVector3Array] = []; var im := ImmediateMesh.new(); var rot := 0.; var zeit := 0.; var laenge := [1.95, 1.5]; var fuss := Vector3.INF; var haar := false; var kahl := false; var art := "lang"
# Schnitte: Laengen der Enden
const FORM := {"lang": [1.95, 1.5], "kurz": [.85, .62], "kein": [], "zopf": [1.5, 1.25], "breit": [1.3], "papier": [.95, .7, 1.1, .8], "koi": [1.55], "flamme": [1.7, 1.25, 1.45], "banner": [2.9], "baender": [1.15, 1.45, 1.7, 1.35, 1.05], "perlen": [1.35, 1.1], "schwinge": [1.25, 1.25]}
func schneide(n: String) -> void:
	if n == art: return
	art = n; laenge = FORM[n].duplicate(); fuss = Vector3.INF; im.clear_surfaces()
	while o.size() < laenge.size(): var p := PackedVector3Array(); p.resize(M); o.append(p); a.append(p.duplicate())
func _ready() -> void:
	mesh = im; top_level = true; material_override = Koerper.material().duplicate(); (material_override as ShaderMaterial).set_shader_parameter("schal", 1.); custom_aabb = AABB(Vector3(-40, -5, -40), Vector3(80, 20, 80))
	for s in 2: var p := PackedVector3Array(); p.resize(M); o.append(p); a.append(p.duplicate())
func folge(anker: Transform3D, ziel: float, dt: float) -> void:
	zeit += dt; rot = move_toward(rot, ziel, dt * (.9 if ziel > rot else .35)); global_transform = Transform3D.IDENTITY; var hk := anker * Vector3(0, .02, .1)
	if fuss == Vector3.INF or fuss.distance_to(hk) > 4.:
		for s in laenge.size(): for i in M: o[s][i] = hk + Vector3(.02 * i, -.05 * i, .03 * i); a[s][i] = o[s][i]
	fuss = hk; var n := clampi(ceili(dt / .008), 1, 6); var d := dt / n; im.clear_surfaces()
	var weht := .3 if art == "breit" else 1.; var hinten := anker.basis.z.normalized()
	for s in laenge.size():
		var p := o[s]; var q := a[s]; var l: float = laenge[s] / (M - 1); var fu := anker * (Vector3((-.03 + .06 * s) if art != "baender" else .045 * (s - 2), .0, .12) if art != "breit" else Vector3(0, -.05, .15))
		for k in n:
			var w := Vector3(3.2 + sin(zeit * 1.7 + s) * 2.2, .9 + sin(zeit * 2.9 + s * 2.) * 1.9, -.8 + sin(zeit * 2.3 + s * 1.3) * 2.6)
			for i in range(1, M):
				var v := (p[i] - q[i]) * (1. - 1.9 * d); q[i] = p[i]; var wl := Vector3(sin(zeit * 9. - i * .75 + s * 2.), cos(zeit * 7.5 - i * .9 + s), sin(zeit * 8. - i * .6)) * 3.4; p[i] += v.limit_length(.35) + (Vector3(0, -5.2, 0) + (w + wl) * weht) * d * d
				if p[i].y < .1: p[i].y = .1
				if art == "breit": var tief := (p[i] - fu).dot(hinten) - .05 - .012 * i; if tief < 0.: p[i] -= hinten * tief
			p[0] = fu; q[0] = fu
			for z in 5:
				for i in range(1, M): var e := p[i] - p[i - 1]; var f := e * (1. - l / maxf(e.length(), .0001)); p[i - 1] += f * (0. if i == 1 else .5); p[i] -= f * (1. if i == 1 else .5)
				p[0] = fu
		o[s] = p; a[s] = q; im.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP); var seite := anker.basis.x
		if art == "breit": _umhang(p, seite); continue
		for i in M:
			var u := float(i) / (M - 1); var t := (p[mini(i + 1, M - 1)] - p[maxi(i - 1, 0)]).normalized(); var x := (Vector3.UP * .8 + seite * .35 + Vector3(0, 0, -.5)); x = (x - t * t.dot(x)).normalized(); var nn := x.cross(t).normalized(); var tw := sin(u * 6. - zeit * 5. + s) * .5; x = x * cos(tw) + nn * sin(tw); nn = x.cross(t); var br := (.05 + .065 * sin(minf(u * 1.5, 1.) * PI * .5)) * (1. if i < M - 1 else .72) if not haar else .012 + .062 * pow(1. - u, .7) * minf(1., .55 + u * 3.)
			var mitte := Vector3.ZERO; var ende := .07
			if not haar and art != "lang": br = _breite(i, u, s); ende = .16 if art == "banner" else 0.; mitte = x * .035 * (1 if (i / 3) % 2 == 0 else -1) if art == "papier" else Vector3.ZERO
			for e in 2: im.surface_set_normal(nn if nn.y > 0 else -nn); im.surface_set_color(Color(.97, .25, .77, u) if not haar else Color(.05, .7, .7, u)); im.surface_set_uv(Vector2(e, u * laenge[s])); im.surface_add_vertex(p[i] + mitte + x * br * (e * 2 - 1) + (t * ende * (e if s == 0 else 1 - e) if i == M - 1 and not haar else Vector3.ZERO))
		im.surface_end()
	set_instance_shader_parameter("blut", rot)
func _breite(i: int, u: float, s: int) -> float:
	match art:
		"kurz": return .1 * (.75 + .25 * minf(u * 4., 1.)) * (1. if (i + s) % 2 == 0 or u < .35 else .62) * (1. if i < M - 1 else .3)
		"zopf": return [.026, .034][i % 2] if i < M - 3 else [.022, .05, .062][i - M + 3]
		"papier": return .045
		"koi": return (.075 + .055 * sin(PI * u / .74)) if u < .74 else .05 + .1 * smoothstep(.78, 1., u)
		"flamme": return .012 + .1 * pow(1. - u, .6) * (.72 + .28 * sin(u * 19. - zeit * 8. + s * 2.)) * minf(1., .3 + u * 5.)
		"baender": return .032 * (1. if i < M - 1 else .4)
		"perlen": return [.014, .05][i % 2] if i < M - 2 else [.07, .02][i - M + 2]
		"schwinge": return (.05 + .15 * sin(PI * pow(u, .7))) * (1. if i < M - 1 else .1)
		"banner": return .06 + .09 * minf(u * 3., 1.)
	return .1
# Ein breites Tuch aus sechs Spalten: oben an den Schultern gerafft, unten weit, die Falten laufen nach unten durch
func _umhang(p: PackedVector3Array, seite: Vector3) -> void:
	const N := 8; var Q: Array[PackedVector3Array] = []
	for i in M:
		var u := float(i) / (M - 1); var t := (p[mini(i + 1, M - 1)] - p[maxi(i - 1, 0)]).normalized(); var x := (seite - t * t.dot(seite)).normalized(); var n := x.cross(t).normalized(); var b := .17 + .27 * sqrt(u); var r := PackedVector3Array()
		for j in N + 1: var v := float(j) / N * 2. - 1.; r.append(p[i] + x * b * v + n * (.035 * u * cos(v * 11. + .4) + .05 * u * sin(zeit * 4.5 - u * 5. + v * 2.) + .1 * v * v * (1. - .6 * u)) - t * (.07 * u * v * v))
		Q.append(r)
	for j in N:
		if j > 0: im.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
		for i in M:
			for e in 2: var l := j + e; var w := Q[mini(i + 1, M - 1)][l] - Q[maxi(i - 1, 0)][l]; var nn := w.cross(Q[i][mini(l + 1, N)] - Q[i][maxi(l - 1, 0)]).normalized(); im.surface_set_normal(nn if nn.y > 0. else -nn); im.surface_set_color(Color(.97, .25, .77, float(i) / (M - 1))); im.surface_set_uv(Vector2(l * .6, float(i) / (M - 1) * 1.3)); im.surface_add_vertex(Q[i][l])
		im.surface_end()
