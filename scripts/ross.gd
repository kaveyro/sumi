class_name Ross extends Node3D
# Das Pferd des Gatekeepers, gebaut in werkzeug/ross.py. Folgt ihm, traegt ihn, laeuft im Galopp allein ueber den Hof
var sp: Spiel; var yaw := 0.; var tempo := 0.; var ph := randf(); var steigt := 0.; var steigtZiel := 0.; var beine: Array[Array] = []; var leib := MeshInstance3D.new(); var alt := Vector3.INF; var huf := 0; var da := 1.; var teile: Array[MeshInstance3D] = []; var kipp := Node3D.new()
func _ready() -> void:
	top_level = true; add_child(kipp); kipp.position = Vector3(0, 0, .6); _teil(leib, "ross", kipp); leib.position = Vector3(0, 0, -.6)
	for x: Array in [["ross_vorn", -.2, -.56, .0], ["ross_vorn", .2, -.56, .12], ["ross_hinten", -.22, .66, .5], ["ross_hinten", .22, .66, .62]]: var o := MeshInstance3D.new(); var u := MeshInstance3D.new(); _teil(o, x[0], leib); o.position = Vector3(x[1], 1.34, x[2]); _teil(u, "ross_unten", o); u.position = Vector3(0, -.62, -.03 if x[0] == "ross_vorn" else .03); beine.append([o, u, x[3], x[0] == "ross_vorn"])
	setze("akzent", Waechter.ZIER); setze("glut", Waechter.AUGEN)
func _teil(m: MeshInstance3D, n: String, an: Node) -> void: m.mesh = Modell.netz(n, Modell.lade(n)); m.material_override = Koerper.material(); an.add_child(m); teile.append(m)
func setze(n: String, w: Variant) -> void: for m in teile: m.set_instance_shader_parameter(n, w)
func _process(dt: float) -> void:
	var o := global_position; if alt == Vector3.INF: alt = o
	tempo = lerpf(tempo, Vector2(o.x - alt.x, o.z - alt.z).length() / maxf(dt, .001), 1. - exp(-dt * 10.)); alt = o; rotation.y = yaw; var g := smoothstep(.5, 3., tempo); var ga := smoothstep(5., 9., tempo); ph = fposmod(ph + dt * lerpf(1.1, clampf(tempo / 5.4, 1.2, 3.), g), 1.); steigt = lerpf(steigt, steigtZiel, 1. - exp(-dt * 9.))
	kipp.rotation.x = .62 * steigt + .09 * ga * sin(ph * TAU); kipp.position.y = .12 * ga * absf(sin(ph * PI)) + .012 * sin(sp.zeit * 2.)
	for b: Array in beine:
		var vorn: bool = b[3]; var w := (ph + float(b[2]) * lerpf(1.6, 1., ga)) * TAU; var ho := sin(w) * lerpf(.34, .78, ga) * g; var be := maxf(0., cos(w)) * lerpf(.7, 1.35, ga) * g; if vorn: ho += steigt * (1.05 + .3 * sin(sp.zeit * 13. + w)); be += steigt * 1.25
		else: ho -= steigt * .5
		(b[0] as Node3D).rotation.x = ho + (0. if vorn else .06); (b[1] as Node3D).rotation.x = -be if vorn else be * -.9 + .1
	if g > .3 and int(ph * 2.) != huf: huf = int(ph * 2.); sp.klang.spiel("schritt%d" % (randi() % 2), o, -2. + 3. * ga, .6); sp.blut.stoss(o + Vector3(0, .1, 0), Vector3.ZERO, .7 + .8 * ga, false, .3); if ga > .5: sp.ruettel = maxf(sp.ruettel, .22)
