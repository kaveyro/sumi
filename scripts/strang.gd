class_name Strang extends Node3D
# Die Kette der Kusarigama: Glieder und Gewicht an der linken Hand. Kreist in Ruhe neben dem Ninja und folgt im Hieb dem Bogen des Schlags
const N := 52; const GLIED := .082
var m := MultiMeshInstance3D.new(); var g := MeshInstance3D.new(); var spitze := Vector3.ZERO; var dreh := 0.; var neu_ := true
func _ready() -> void:
	top_level = true; var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = Modell.netz("glied", Modell.lade("glied")); mm.instance_count = N; mm.visible_instance_count = 0; m.multimesh = mm; m.material_override = Koerper.material(); m.custom_aabb = AABB(Vector3(-40, -5, -40), Vector3(80, 20, 80)); m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(m)
	g.mesh = Modell.netz("gewicht", Modell.lade("gewicht")); g.material_override = Koerper.material(); add_child(g); visible = false
func folge(n: Ninja, dt: float, mond: bool) -> void:
	visible = n.waffe == "kusarigama" and n.schwert.visible and n.visible; if not visible: neu_ = true; return
	global_transform = Transform3D(); var h := n.global_transform * n.D[Koerper.HANDL].origin; var vor := Ninja.richt(n.yaw); var seit := Vector3(-vor.z, 0, vor.x); dreh += dt * (7. if mond else 11.); var ziel: Vector3; var bauch := Vector3(0, -.12, 0); var hart := 22.
	if n.zustand == Ninja.HIEB and not n.schlag.is_empty():
		var s := n.schlag; var tr: float = s["treffer"]; var u := clampf((n.t - tr + .1) / .2, 0., 1.); var aus := smoothstep(tr - .14, tr - .02, n.t) * (1. - smoothstep(tr + .16, tr + .4, n.t)); var w := deg_to_rad(lerpf(s["w0"], s["w1"], u)); var R := float(s["radius"]) * n.sp.reichweite()
		var B := Basis(Vector3.UP, Ninja.winkel(n.ziel)) * Basis(Vector3.BACK, deg_to_rad(float(s["kipp"]))); ziel = (n.global_position + Vector3(0, float(s["hoehe"]), 0) + B * Vector3(-sin(w), 0, -cos(w)) * R).lerp(h + vor * .5, 1. - aus); ziel.y = maxf(ziel.y, .12); hart = 60.
		bauch = B * Vector3(cos(w), 0, -sin(w)) * (signf(float(s["w1"]) - float(s["w0"])) * .5 * aus * (1. - u)) + Vector3(0, -.08, 0)
	elif n.zustand == Ninja.FINAL and n.fin.has("strang") and is_instance_valid(n.opfer) and n.t > float(n.fin["strang"][0]) and n.t < float(n.fin["strang"][1]): ziel = n.opfer.teil_ort(n.fin["strang"][2]); hart = 55.; bauch = Vector3(0, -.3 * (1. - smoothstep(.4, .55, n.t)), 0)
	elif mond: ziel = n.global_position + Vector3(sin(dreh) * 2.2, 1. + .12 * sin(dreh * 2.), cos(dreh) * 2.2); bauch = Vector3(cos(dreh), 0, -sin(dreh)) * -.3; hart = 40.
	elif n.zustand in [Ninja.WACHE, Ninja.PARADE]: ziel = n.global_transform * n.griff + n.klinge * .1; bauch = Vector3(0, -.3, 0)      # straff zwischen den Haenden
	else: ziel = h - seit * .12 + (vor * cos(dreh) + Vector3.UP * sin(dreh)) * .4; hart = 45.; bauch = Vector3.ZERO
	spitze = ziel if neu_ or spitze.distance_to(ziel) > 9. else spitze.lerp(ziel, 1. - exp(-dt * hart)); neu_ = false
	var l := h.distance_to(spitze); var z := clampi(ceili((l + bauch.length() * .6) / GLIED), 2, N); m.multimesh.visible_instance_count = z; var vorher := h; var d := (spitze - h).normalized() if l > .01 else vor
	for i in z:
		var f := (i + 1.) / z; var o := h.lerp(spitze, f) + bauch * sin(f * PI); var e := o - vorher; if e.length() > .001: d = e.normalized()
		var q := d.cross(Vector3.UP if absf(d.y) < .9 else Vector3.RIGHT).normalized(); var r := q.cross(d); m.multimesh.set_instance_transform(i, Transform3D(Basis(q, r, -d) if i % 2 == 0 else Basis(r, -q, -d), (o + vorher) * .5)); vorher = o
	var qg := d.cross(Vector3.UP if absf(d.y) < .9 else Vector3.RIGHT).normalized(); g.global_transform = Transform3D(Basis(qg, qg.cross(-d) * -1., d).orthonormalized(), spitze + d * .07)
