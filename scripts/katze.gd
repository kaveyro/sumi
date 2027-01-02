class_name Katze extends Node3D
# Die ganze Katze. Liegt, sitzt, putzt sich, geht umher und kommt eine Weile mit, wenn man sie gestreichelt hat. Modelle: werkzeug/funde.py
enum {LIEGT, SITZT, GEHT}
const ZIELE := [Vector3(4.6, 0, 9.3), Vector3(-3., 0, 15.6), Vector3(-1.2, 0, -3.4), Vector3(4.6, 0, 1.2), Vector3(6.6, 0, 21.8), Vector3(-4.6, 0, 9.9), Vector3(1.4, 0, 12.8), Vector3(13.2, 0, 2.), Vector3(-14., 0, 2.4), Vector3(0, 0, 4.4)]
var sp: Spiel; var zustand := LIEGT; var t := 0.; var dauer := 9.; var ziel := Vector3.ZERO; var yaw := -.7; var v := 0.; var phase := 0.; var treu := 0.; var fest := 0.; var hin := Vector3.ZERO
var leib: MeshInstance3D; var kopf: MeshInstance3D; var beine: Array[MeshInstance3D] = []; var schwanz: Array[Node3D] = []; var hoch := .12; var neig := 0.; var vorn := 1.35; var hinten := 1.35; var kw := 0.; var kn := 0.
var an: Ninja; var pfote := 0.      # an: gespielt von diesem Ninja (erinnerung.gd)
func setze_da(x: float) -> void: for m: MeshInstance3D in find_children("*", "MeshInstance3D", true, false): m.set_instance_shader_parameter("da", x)
func _init(s: Spiel) -> void: sp = s
func _teil(n: String, zu: Node3D, o: Vector3) -> MeshInstance3D:
	var m := MeshInstance3D.new(); m.mesh = Modell.netz(n, Modell.lade(n)); m.material_override = Koerper.material(); m.set_instance_shader_parameter("akzent", Vector3(.95, .42, .3)); m.set_instance_shader_parameter("glut", Vector3(1., .8, .25)); zu.add_child(m); m.position = o; return m
func _ready() -> void:
	scale = Vector3.ONE * 1.3; leib = _teil("kz_leib", self, Vector3(0, hoch, 0)); kopf = _teil("kz_kopf", leib, Vector3(0, .05, -.25))
	for o: Vector3 in [Vector3(-.06, -.03, -.19), Vector3(.06, -.03, -.19), Vector3(-.065, -.03, .19), Vector3(.065, -.03, .19)]: beine.append(_teil("kz_bein", leib, o))
	var p: Node3D = leib; for i in 4: var s := _teil("kz_spitze" if i == 3 else "kz_schwanz", p, Vector3(0, .05, .27) if i == 0 else Vector3(0, 0, .15)); schwanz.append(s); p = s
func gestreichelt() -> void: zustand = SITZT if zustand == GEHT else zustand; t = 0.; dauer = 4.5; treu = 26.; v = 0.
func _process(dt: float) -> void:
	t += dt; treu -= dt; var n := sp.ninja.global_position; var ab := n - global_position; ab.y = 0.; var nah := ab.length()
	if an != null:
		v = an.v.length(); var neu_ := GEHT if v > .3 else SITZT; if neu_ != zustand: zustand = neu_; t = 0.
		global_position = an.global_position; yaw = lerp_angle(yaw, Ninja.winkel(an.v), 1. - exp(-dt * 9.)) if v > .3 else yaw; treu = 0.; nah = 99.
	elif zustand == GEHT:
		var w := ziel if treu <= 0. else n + Ninja.richt(sp.ninja.yaw + 2.4) * 1.1; var d := w - global_position; d.y = 0.
		if d.length() < .35 or (treu > 0. and d.length() < .9 and sp.ninja.v.length() < .2): zustand = SITZT if treu > 0. or randf() < .55 else LIEGT; t = 0.; dauer = randf_range(1.5, 3.) if treu > 0. else randf_range(7., 16.)
		else:
			yaw = lerp_angle(yaw, Ninja.winkel(d), 1. - exp(-dt * 5.)); v = lerpf(v, clampf(d.length() * 1.3, .9, 4.2) if treu > 0. else 1.1, 1. - exp(-dt * 4.)); var o := sp.halte(global_position + Ninja.richt(yaw) * v * dt, .2); fest = fest + dt if o.distance_to(global_position) < v * dt * .4 else 0.; global_position = Vector3(o.x, 0, o.z)
			if fest > .7: fest = 0.; treu = 0.; ziel = ZIELE.pick_random()
	else:
		v = lerpf(v, 0., 1. - exp(-dt * 8.))
		if t > dauer and (treu <= 0. or nah > 1.9): zustand = GEHT; t = 0.; ziel = ZIELE.pick_random()
	# Haltung: Zielwerte je Zustand, dazwischen gleitet alles
	var A: Array = {LIEGT: [.125, .0, 1.38, 1.3], SITZT: [.19, .78, 0., 1.25], GEHT: [.272, 0., 0., 0.]}[zustand]; var e := 1. - exp(-dt * 6.); hoch = lerpf(hoch, A[0], e); neig = lerpf(neig, A[1], e); vorn = lerpf(vorn, A[2], e); hinten = lerpf(hinten, A[3], e)
	phase += dt * (v * 5.4); var gang := clampf(v / 1., 0., 1.); var atem := sin(sp.zeit * 1.9) * .006; rotation.y = yaw; leib.position.y = hoch + atem + .012 * gang * absf(sin(phase)); leib.rotation = Vector3(neig, .05 * gang * sin(phase), 0)
	var putzt := zustand == SITZT and treu <= 0. and fmod(t, 7.) > 3.; var p := smoothstep(0., .4, fmod(t, 7.) - 3.) if putzt else 0.
	for i in 4: var s := sin(phase + [0., PI, PI, 0.][i]) * .55 * gang; beine[i].rotation.x = (vorn if i < 2 else hinten) - neig + s + (1.75 * p + .12 * sin(t * 9.) * p if i == 1 else 0.); beine[i].rotation.z = -.35 * p if i == 1 else 0.
	if pfote > 0.: pfote -= dt; beine[1].rotation = Vector3(1.9 * sin(minf(pfote / .32, 1.) * PI), 0, -.5)
	var schaut := clampf(angle_difference(yaw, Ninja.winkel(ab)), -1.1, 1.1) if nah < 4. and zustand != GEHT and not putzt and nah > .3 else 0.; kw = lerpf(kw, schaut, 1. - exp(-dt * 4.)); kn = lerpf(kn, (-.55 + .2 * sin(t * 9.)) if putzt else (-.25 if zustand == LIEGT and nah > 4. else .12), 1. - exp(-dt * 7.)); kopf.rotation = Vector3(kn - neig * .8, kw - .4 * p, 0)
	for i in 4:
		var w := sin(sp.zeit * (1.1 if zustand != GEHT else 2.6) - i * .8); schwanz[i].rotation = Vector3((-.95 if i == 0 else -.12) if zustand == GEHT else (-neig + .1 if i == 0 else .0), (.16 * w) if zustand == GEHT else .55 + .12 * w, 0)
