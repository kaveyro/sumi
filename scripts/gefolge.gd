class_name Gefolge extends Node3D
# Spirit: kleine Begleiter aus der Kleidertruhe. Schweben um den Ninja, legen sich in den Wind, wenn er laeuft, und aendern nichts am Kampf. Modelle: werkzeug/funde.py
var art := ""; var farbe := ""; var T: Array[Node3D] = []; var P: Array[Vector3] = []; var zeit := 0.; var weg := 0.; var yaw_ := 0.; var o_ := Vector3.INF
func _init() -> void: top_level = true
func _teil(n: String, zu: Node3D, f: Vector3) -> MeshInstance3D:
	var m := MeshInstance3D.new(); m.mesh = Modell.netz(n, Modell.lade(n)); m.material_override = Koerper.material(); m.set_instance_shader_parameter("akzent", f); m.set_instance_shader_parameter("glut", f.lerp(Vector3.ONE, .25) * 1.1); zu.add_child(m); return m
func zeige(a: String, f: String) -> void:
	if a == art and f == farbe: return
	art = a; farbe = f; for k in T: k.queue_free()
	T.clear(); P.clear(); o_ = Vector3.INF; var c: Vector3 = Werk.SCHALE[f][1]; var n: int = {"blaetter": 12, "falter": 3, "irrlicht": 2, "zettel": 5, "spatz": 1, "koi": 1, "kranich": 3, "glueh": 9, "klingen": 3}.get(a, 0)
	for i in n:
		var k := Node3D.new(); add_child(k); T.append(k); P.append(Vector3.ZERO)
		match a:
			"blaetter": _teil("ge_blatt", k, c if i % 3 else c.lerp(Vector3.ONE, .5)); k.scale = Vector3.ONE * (.8 + .1 * (i % 5))
			"falter": for s in 2: _teil("ge_falter", k, c.lerp(Vector3.ONE, .2 * i))
			"irrlicht": _teil("ge_licht", k, c); k.scale = Vector3.ONE * (1.5 if i == 0 else 1.05)
			"zettel": _teil("ge_zettel", k, c)
			"glueh": _teil("ge_licht", k, c.lerp(Vector3.ONE, .15 * (i % 3)) * 1.5); k.scale = Vector3.ONE * .6
			"klingen": var kl := _teil("katana", k, c); kl.set_instance_shader_parameter("tarn", .35); k.scale = Vector3.ONE * .72
			"kranich": _teil("ge_kranich", k, c); for s in 2: _teil("ge_schwinge", k, c)
			"spatz":
				for m: String in ["vg_leib", "vg_fluegel", "vg_fluegel"]: _teil(m, k, c)
				(k.get_child(1) as Node3D).position = Vector3(.045, .125, -.02); (k.get_child(2) as Node3D).position = Vector3(-.045, .125, -.02); k.scale = Vector3.ONE * .95
			"koi": _teil("st_koi", k, c * 1.6); var sw := _teil("st_koi_schwanz", k, c * 1.6); sw.position = Vector3(0, 0, -.16); k.scale = Vector3.ONE * .55
func folge(o: Vector3, yaw: float, v: Vector3, dt: float, kopf := Vector3.INF) -> void:
	if T.is_empty(): return
	zeit += dt; var neu_ := o_ == Vector3.INF or o_.distance_to(o) > 5.; o_ = o; var tempo := Vector2(v.x, v.z).length(); var hinter := Vector3(-v.x, 0, -v.z) * .07; yaw_ = lerp_angle(yaw_, yaw, 1. - exp(-dt * 6.))
	for i in T.size():
		var k := T[i]; var w := i * TAU / T.size(); var z := o; var e := 1. - exp(-dt * 5.)
		match art:
			"zettel": var a := w + zeit * .9; z += Vector3(cos(a) * .72, 1.05 + .12 * sin(zeit * 1.6 + w * 2.), sin(a) * .72) + hinter * .5; e = 1. - exp(-dt * 14.)
			"falter": var a := zeit * (.9 + .2 * i) + w; z += Vector3(cos(a) * (.5 + .15 * sin(zeit * 1.3 + i)), 1.55 + .28 * sin(zeit * 1.9 + w), sin(a * 1.2) * .5) + hinter; e = 1. - exp(-dt * (5. + i))
			"irrlicht": var a := zeit * 1.1 + w; z += Vector3(cos(a) * .62, 1.2 + .3 * sin(zeit * .9 + w), sin(a) * .62) + hinter * 1.4; e = 1. - exp(-dt * (6. - 2. * i))
			"kranich": var a := zeit * .8 + w; z += Vector3(cos(a) * (.8 + .1 * i), 1.5 + .22 * sin(zeit * 1.1 + w * 2.) + .12 * i, sin(a) * (.8 + .1 * i)) + hinter * 1.2; e = 1. - exp(-dt * (7. - i))
			"glueh": var a := w * 1.7 + zeit * (.35 + .07 * (i % 4)) * (1 if i % 2 else -1); z += Vector3(cos(a) * (.45 + .1 * (i % 4)), .5 + .28 * (i % 5) + .2 * sin(zeit * (.7 + .1 * i) + w * 3.), sin(a) * (.45 + .1 * (i % 4))) + hinter * (.6 + .2 * (i % 3)); e = 1. - exp(-dt * (2.5 + i % 4))
			"klingen": var a := w + zeit * .7; z += Vector3(cos(a) * .78, 1.25 + .1 * sin(zeit * 1.4 + w), sin(a) * .78) + hinter * .8; e = 1. - exp(-dt * 11.)
			"koi": var a := zeit * 1.25; z += Vector3(cos(a) * .82, .95 + .28 * sin(zeit * .8), sin(a) * .82) + hinter; e = 1. - exp(-dt * 7.)
			"blaetter": var a := w * 2.4 + zeit * (.5 + .05 * (i % 4)) * (1. + tempo * .2); var h := .1 + fposmod(i * .37 + zeit * .12, 1.) * .35 + minf(tempo, 6.) * .16 * (.5 + .5 * sin(zeit * 2. + i)); z += Vector3(cos(a) * (.4 + .05 * (i % 5)), h, sin(a) * (.4 + .05 * (i % 5))) + hinter * (1. + .25 * (i % 4)); e = 1. - exp(-dt * (3.5 + i % 4))
			"spatz":
				if tempo > 8.5: weg = 2.4
				weg -= dt; if weg > 0.: z += Vector3(cos(zeit * 2.6) * 1.1, 2.3 + .2 * sin(zeit * 3.), sin(zeit * 2.6) * 1.1); e = 1. - exp(-dt * 4.)
				else: z = (kopf if kopf != Vector3.INF else o + Vector3(0, 1.62, 0)) + Vector3(0, .27, 0); e = 1. - exp(-dt * (40. if P[i].distance_to(z) < .3 else 5.))
		var vor := P[i]; P[i] = z if neu_ else P[i].lerp(z, e); var d := P[i] - vor; k.global_position = P[i]
		match art:
			"zettel": k.rotation = Vector3(.15 * sin(zeit * 2. + w), -(w + zeit * .9) + PI / 2., .2 * sin(zeit * 1.7 + w) + .05 * tempo)
			"falter":
				if d.length() > .0005: k.rotation.y = lerp_angle(k.rotation.y, Ninja.winkel(d), 1. - exp(-dt * 6.))
				var f := .25 + .95 * absf(sin(zeit * 11. + i * 2.)); k.rotation.x = .35; (k.get_child(0) as Node3D).rotation.z = f; (k.get_child(1) as Node3D).rotation.z = PI - f
			"kranich":
				if d.length() > .0005: k.rotation.y = lerp_angle(k.rotation.y, Ninja.winkel(d), 1. - exp(-dt * 6.))
				var f := .25 + .5 * sin(zeit * 6. + i * 2.); k.rotation.z = .15 * sin(zeit * 1.4 + w); (k.get_child(1) as Node3D).rotation.z = f; (k.get_child(2) as Node3D).rotation.z = PI - f
			"glueh": k.scale = Vector3.ONE * (.2 + .6 * pow(maxf(0., sin(zeit * 1.3 + i * 2.1)), 1.5))
			"klingen": k.rotation = Vector3(PI * .5 + .1 * sin(zeit * 1.9 + w) + .03 * tempo, -(w + zeit * .7), 0)
			"irrlicht": k.rotation = Vector3(clampf(-v.z * .1, -.9, .9), 0, clampf(v.x * .1, -.9, .9)); k.scale = Vector3(1., 1. + .18 * sin(zeit * 9. + i * 2.), 1.) * (1.5 if i == 0 else 1.05)
			"koi":
				if d.length() > .0005: k.rotation.y = lerp_angle(k.rotation.y, Ninja.winkel(-d), 1. - exp(-dt * 7.))
				(k.get_child(1) as Node3D).rotation.y = .5 * sin(zeit * 7.); k.rotation.z = .12 * sin(zeit * 3.5)
			"blaetter": k.rotation = Vector3(sin(zeit * 1.3 + i) * .9, zeit * (.4 + .1 * (i % 3)) + i, cos(zeit * 1.1 + i * 2.) * .9)
			"spatz":
				var fl := weg > 0. or P[i].distance_to(z) > .12; var s := sin(zeit * 42.); if fl and d.length() > .001: k.rotation.y = lerp_angle(k.rotation.y, Ninja.winkel(d), 1. - exp(-dt * 9.))
				elif not fl: k.rotation.y = yaw_ + .5 * signf(sin(zeit * .9)) * smoothstep(.6, .8, absf(sin(zeit * .9)))
				(k.get_child(1) as Node3D).rotation = Vector3(0, 0, s * 1.1 + .15) if fl else Vector3(0, -1.35, -.9); (k.get_child(2) as Node3D).rotation = Vector3(0, 0, PI - s * 1.1 - .15) if fl else Vector3(0, PI + 1.35, .9)
